#!/usr/bin/env bash

deploy_kernel_headers_6_6 () {
	topdir=$(pwd)
	pdir=$1
	version=$2
	srctree=$3
	rm -rf $pdir/usr/src/linux-headers-$version
	rm -rf $pdir/lib/modules/$version/build
	cd ${srctree}
	srctree=${srctree} SRCARCH=arm64 KCONFIG_CONFIG=.config \
	${srctree}/scripts/package/install-extmod-build $pdir/usr/src/linux-headers-$version
	# used to build dma
	cp drivers/dma/dmaengine.h $1/usr/include
	cp drivers/dma/virt-dma.h $1/usr/include
	find $pdir/usr/src/linux-headers-$version -name "*.o" -type f -exec rm -rf {} \;
	cd $topdir
	cp -r board/phytium/common/linux-6.6/scripts $pdir/usr/src/linux-headers-$version
	mkdir -p $pdir/lib/modules/$version/
	ln -s /usr/src/linux-headers-$version $pdir/lib/modules/$version/build
}

# $1: $(TARGET_DIR)
# $2: $(LINUX_VERSION_PROBED)
# $3: $(LINUX_DIR)
if [[ $2 = 6.6* ]];then
	deploy_kernel_headers_6_6 $1 $2 $3
fi
