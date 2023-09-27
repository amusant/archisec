
-include mk/common.mk

PREFIX=$(PWD)/deps/local
HOST=x86_64-pc-linux-gnu 
TARGET=x86_64-pc-linux-gnu
BUILD=x86_64-pc-linux-gnu
BINUTILS_URL=git://sourceware.org/git/binutils-gdb.git
BINUTILS_VERSION=binutils-2_40
BINUTILS_CONFIGURE=--prefix=$(PREFIX) --host=$(HOST) --target=$(TARGET)

$(SRC)/binutils:
	git clone $(BINUTILS_URL) $@ -b $(BINUTILS_VERSION)
	

build-binutils:$(SRC)/binutils
	cd $< && ./configure $(BINUTILS_CONFIGURE)
	make -C $<

install-binutils:build-binutils
	make -C $(SRC)/binutils install