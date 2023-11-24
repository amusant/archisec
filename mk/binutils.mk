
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
	$(TOOLCHAIN_SET) cd $< && $(TOOLCHAIN_SET) ./configure $(BINUTILS_CONFIGURE)
	$(TOOLCHAIN_SET) make -C $< -j$(JOBS)

install-binutils:build-binutils
	$(TOOLCHAIN_SET) make -C $(SRC)/binutils install -j$(JOBS)