#!/usr/bin/env bash

trap recover_from_ctrl_c INT

recover_from_ctrl_c()
{
	do_recover_from_error "Interrupt caught ... exiting"
	exit 1
}

do_recover_from_error()
{
	sudo chroot $RFSDIR /bin/umount /proc > /dev/null 2>&1;
	sudo chroot $RFSDIR /bin/umount /sys > /dev/null 2>&1;
	USER=$(id -u); GROUPS=${GROUPS}; \
	sudo chroot $RFSDIR  /bin/chown -R ${USER}:${GROUPS} / > /dev/null 2>&1;
	echo -e "\n************"
    echo $1
	echo -e "  Please running the below commands before re-compiling:"
	echo -e "    rm -rf $RFSDIR"
	echo -e "    make skeleton-custom-dirclean"
	echo -e "  Or\n    make skeleton-custom-dirclean O=<output dir>"
}

do_distrorfs_first_stage() {
# $1: platform architecture, arm64
# $2: rootfs directory, output/build/skeleton-custom
# $3: board/common/additional_packages_list
# $4: kali-last-snapshot
# $5: kali-linux

    DISTROTYPE=$5
    [ -z "$RFSDIR" ] && RFSDIR=$2
    [ -z $RFSDIR ] && echo No RootFS exist! && return
    [ -f $RFSDIR/etc/.firststagedone ] && echo $RFSDIR firststage exist! && return
    [ -f /etc/.firststagedone -a ! -f /proc/uptime ] && return

    if [ $1 = arm64 ]; then
	tgtarch=aarch64
    elif [ $1 = armhf ]; then
	tgtarch=arm
    fi

    qemu-${tgtarch}-static -version > /dev/null 2>&1
    if [ "x$?" != "x0" ]; then
        echo qemu-${tgtarch}-static not found
        exit 1
    fi

    debootstrap --version > /dev/null 2>&1
    if [ "x$?" != "x0" ]; then
        echo debootstrap not found
        exit 1
    fi

    sudo chown 0:0  $RFSDIR
    sudo mkdir -p $2/usr/local/bin
    sudo cp -f board/phytium/common/kali-linux-package-installer $RFSDIR/usr/local/bin/
    packages_list=board/phytium/common/$3
    [ ! -f $packages_list ] && echo $packages_list not found! && exit 1

    echo additional packages list: $packages_list
    if [ ! -d $RFSDIR/usr/aptpkg ]; then
	sudo mkdir -p $RFSDIR/usr/aptpkg
	sudo cp -f $packages_list $RFSDIR/usr/aptpkg
    fi

    sudo mkdir -p $RFSDIR/etc
    sudo cp -f /etc/resolv.conf $RFSDIR/etc/resolv.conf

    if [ ! -d $RFSDIR/debootstrap ]; then
        echo "testdeboot"
	export LANG=en_US.UTF-8
	sudo eatmydata debootstrap --foreign --keyring=board/phytium/common/kali-archive-keyring.gpg --include=kali-archive-keyring,eatmydata --components="main,contrib,non-free,non-free-firmware" --arch $1 $4 $RFSDIR https://mirrors.tuna.tsinghua.edu.cn/kali

	# Check systemd-nspawn version
	nspawn_ver=$(systemd-nspawn --version | awk '{if(NR==1) print $2}')

	if [[ $nspawn_ver -ge 245 ]]; then
    		extra_args="--hostname=$hostname -q -P"

	elif [[ $nspawn_ver -ge 241 ]]; then
    		extra_args="--hostname=$hostname -q"

	else
    		extra_args="-q"

	fi

	ENV1="RUNLEVEL=1"
	ENV2="LANG=C"
	ENV3="DEBIAN_FRONTEND=noninteractive"
	ENV4="DEBCONF_NOWARNINGS=yes"
	# Jenkins server doesn't have this??
	#ENV5="QEMU_CPU=max,pauth-impdef=on"
	ENV5="QEMU_CPU=cortex-a72"

 	# Ensure we export QEMU_CPU so its set for systemd-nspawn to use
 	#export QEMU_CPU=max,pauth-impdef=on
 	export QEMU_CPU=cortex-a72
	# Generate a random machine name to be used
	machine=$(dbus-uuidgen)
	qemu_bin="/usr/bin/qemu-aarch64-static"
	lib_arch="aarch64-linux-gnu"
	# systemd-nspawn environment
	systemd_nspawn_exec() {
   		# LANG=C systemd-nspawn -q --bind-ro ${qemu_bin} -M ${machine} -D ${work_dir} "$@"
   		sudo systemd-nspawn --bind-ro "$qemu_bin" $extra_args --capability=cap_setfcap -E $ENV1 -E $ENV2 -E $ENV3 -E $ENV4 -E $ENV5 -M "$machine" -D "$RFSDIR" "$@"
	}
        # We need to manually extract eatmydata to use it for the second stage
        for archive in $RFSDIR/var/cache/apt/archives/*eatmydata*.deb; do
            sudo dpkg-deb --fsys-tarfile "$archive" | sudo tee $RFSDIR/eatmydata > /dev/null
            sudo tar -xkf $RFSDIR/eatmydata -C $RFSDIR
            sudo rm -f $RFSDIR/eatmydata

        done

        # Prepare dpkg to use eatmydata
	systemd_nspawn_exec dpkg-divert --divert /usr/bin/dpkg-eatmydata --rename --add /usr/bin/dpkg

sudo tee $RFSDIR/usr/bin/dpkg <<EOF
#!/bin/sh
if [ -e /usr/lib/${lib_arch}/libeatmydata.so ]; then
    [ -n "\${LD_PRELOAD}" ] && LD_PRELOAD="\$LD_PRELOAD:"
    LD_PRELOAD="\$LD_PRELOAD\$so"
fi

for so in /usr/lib/${lib_arch}/libeatmydata.so; do
    [ -n "\$LD_PRELOAD" ] && LD_PRELOAD="\$LD_PRELOAD:"
    LD_PRELOAD="\$LD_PRELOAD\$so"

done

export LD_PRELOAD
exec "\$0-eatmydata" --force-unsafe-io "\$@"
EOF

        sudo chmod 0755 $RFSDIR/usr/bin/dpkg

        echo "installing for second-stage ..."
        # debootstrap second stage
	systemd_nspawn_exec eatmydata /debootstrap/debootstrap --second-stage

	if [ "x$?" != "x0" ]; then
		do_recover_from_error "debootstrap failed in second-stage"
		exit 1
	fi

	echo "configure ... "
	DEBIAN_FRONTEND=noninteractive DEBCONF_NONINTERACTIVE_SEEN=true LC_ALL=C LANGUAGE=C LANG=C \
	sudo chroot $RFSDIR dpkg --configure -a

    fi
    sudo chroot $RFSDIR kali-linux-package-installer $1 $4 $5 $3 $6 $7
	if [ "x$?" != "x0" ]; then
		 do_recover_from_error "kali-linux-package-installer failed"
		exit 1
	fi
    sudo rm -f $RFSDIR/usr/bin/qemu-${tgtarch}-static

   # sudo chroot $RFSDIR systemctl enable systemd-rootfs-resize
    file_s=$(sudo find $RFSDIR -perm -4000)
    sudo chown -R $USER:$GROUPS $RFSDIR
    for f in $file_s; do
        sudo chmod u+s $f
    done
    sudo chmod u+s $RFSDIR/sbin/unix_chkpwd

    if [ $4 = bullseye ]; then
	echo debian,11 | tee $RFSDIR/etc/.firststagedone 1>/dev/null
    elif [ $4 = bookworm ]; then
	echo debian,12 | tee $RFSDIR/etc/.firststagedone 1>/dev/null
	
    fi
    setup_distribution_info $5 $2 $1 $4

    #rm $RFSDIR/etc/apt/apt.conf
    sudo rm $RFSDIR/dev/* -rf
}

setup_distribution_info () {
    DISTROTYPE=$1
    RFSDIR=$2
    tarch=$3
    distro=$4
    distroname=`head -1 $RFSDIR/etc/.firststagedone | cut -d, -f1`
    distroversion=`head -1 $RFSDIR/etc/.firststagedone | cut -d, -f2`
    releaseversion="$distroname (based on $DISTROTYPE-$distroversion-base) ${tarch}"
    releasestamp="Build: `date +'%Y-%m-%d %H:%M:%S'`"
    echo $releaseversion > $RFSDIR/etc/buildinfo
    sed -i "1 a\\$releasestamp" $RFSDIR/etc/buildinfo
    if grep U-Boot $RFSDIR/etc/.firststagedone 1>$RFSDIR/dev/null 2>&1; then
        tail -1 $RFSDIR/etc/.firststagedone >> $RFSDIR/etc/buildinfo
    fi

    if [ $DISTROTYPE = debian ]; then
        echo Phytium Pi > $RFSDIR/etc/issue
        echo phytium Pi > $RFSDIR/etc/issue.net

        tgtfile=$RFSDIR/etc/lsb-release
        echo DISTRIB_ID=Phytium > $tgtfile
        echo DISTRIB_RELEASE=1.0 >> $tgtfile
        echo DISTRIB_CODENAME=1.0 >> $tgtfile
        echo 'DISTRIB_DESCRIPTION="Phytium Pi OS V2.1"' >> $tgtfile

        tgtfile=$RFSDIR/etc/update-motd.d/00-header
        echo '#!/bin/sh' > $tgtfile
        echo '[ -r /etc/lsb-release ] && . /etc/lsb-release' >> $tgtfile
        echo 'printf "Welcome to %s (%s %s %s)\n" "$DISTRIB_DESCRIPTION" "$(uname -o)" "$(uname -r)" "$(uname -m)"' >> $tgtfile

        tgtfile=$RFSDIR/etc/update-motd.d/10-help-text
        echo '#!/bin/sh' > $tgtfile
        echo 'printf "\n"' >> $tgtfile
        echo 'printf " * Support:        https://gitee.com/phytium_embedded/phytium-pi-os\n"' >> $tgtfile

        tgtfile=$RFSDIR/usr/lib/os-release
        echo NAME=\"$distroname\" > $tgtfile
        echo VERSION=${DISTROTYPE}-$distroversion >> $tgtfile
        echo ID=debian >> $tgtfile
        echo VERSION_ID=$distroversion >> $tgtfile
	echo PRETTY_NAME=\" Phytium Pi\" >> $tgtfile
	echo VERSION_CODENAME=$distro >> $tgtfile

	chmod +x $RFSDIR/etc/update-motd.d/00-header
	chmod +x $RFSDIR/etc/update-motd.d/10-help-text
	#rm -f $RFSDIR/etc/default/motd-news
	#rm -f $RFSDIR/etc/update-motd.d/50-motd-news
	chmod -x $RFSDIR/etc/update-motd.d/10-uname
	echo -n > $RFSDIR/etc/motd
    fi
}

plat_name()
{
	if grep -Eq "^BR2_TARGET_GENERIC_HOSTNAME=\"phytiumpi\"$" ${BR2_CONFIG}; then
		echo "phytiumpi"
	fi
}

arch_type()
{
	if grep -Eq "^BR2_aarch64=y$" ${BR2_CONFIG}; then
		echo "arm64"
	elif grep -Eq "^BR2_arm=y$" ${BR2_CONFIG}; then
		echo "armhf"
	fi
}

full_rtf()
{
	if grep -Eq "^BR2_PACKAGE_ROOTFS_DESKTOP=y$" ${BR2_CONFIG}; then
		echo "desktop"
	else
		echo "base"
	fi
}

main()
{
	# $1 - the current rootfs directory, skeleton-custom or target
	sudo rm -rf $1/*

	# run first stage do_distrorfs_first_stage arm64 ${1} kali-linux-additional_packages_list kali-last-snapshot kali-linux
	do_distrorfs_first_stage $(arch_type) ${1} kali-linux-additional_packages_list kali-last-snapshot kali-linux $(plat_name) $(full_rtf)

	# change the hostname to "platforms-name"
	echo $(plat_name)  > ${1}/etc/hostname

	if ! grep -q  "$(plat_name)"  ${1}/etc/hosts; then
        	echo 127.0.0.1   $(plat_name) | sudo tee -a ${1}/etc/hosts 1>/dev/null
        fi

	exit $?
}

main $@
