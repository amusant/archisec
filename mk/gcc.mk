
GCC_LOCAL_VERSION=$(shell expr `gcc -dumpversion | cut -f1 -d.`)


GCC_FTP_URL=ftp.fu-berlin.de/unix/languages/gcc/releases/
GCC_CONFIGURE_CMD= --prefix=$(PREFIX)  \
	--with-system-lzma --with-system-zlib \
	--enable-languages=c,c++,lto \
    --enable-bootstrap --disable-werror \
    --host=$(HOST) --target=$(TARGET) --build=$(BUILD) \
    --program-prefix= --enable-shared --enable-linker-build-id --without-included-gettext \
    --enable-clocale=gnu --enable-libstdcxx-debug --enable-libstdcxx-time=yes --enable-threads=posix \
    --enable-plugin --enable-default-pie --with-system-zlib --with-target-system-zlib=auto --enable-objc-gc=auto --enable-multiarch \
    --with-default-libstdcxx-abi=new --enable-gnu-unique-object --disable-vtable-verify \
	--with-target-system-zlib=auto --enable-objc-gc=auto \
	--enable-multiarch  \
	--with-arch-32=i686 --with-abi=m64 --with-multilib-list=m32,m64,mx32 \
	--enable-multilib --with-tune=generic \
	C_INCLUDE_PATH=$(PREFIX)/include LD_LIBRARY_PATH=$(PREFIX)/lib:$(PREFIX)/lib64  LIBRARY_PATH=$(PREFIX)/lib:$(PREFIX)/lib64

GLIBC_GIT=https://sourceware.org/git/glibc.git
GLIBC_VERSION=release/2.34/master
GDB_FTP_URL=ftp.lip6.fr/pub/gnu/gdb/
GDB_CONFIGURE_CMD=--prefix=$(PREFIX) --host=$(HOST) --target=$(TARGET) \
             --with-expat \
             --without-libunwind-ia64 \
             --with-lzma \
             --without-babeltrace \
             --without-intel-pt \
             --disable-libmcheck \
             --with-mpfr \
             --without-guile \
             --enable-tui --enable-64-bit-bfd --with-curses --with-system-readline \
             --disable-source-highligh  \
             --with-python=/usr

GLIBC_CONFIGURE_CMD=--prefix=$(PREFIX)  --host=$(HOST) --target=$(TARGET) --build=$(BUILD)  --without-selinux

GDB_VERSION?=11.2
GDB_SRC=deps/src/gdb-$(GDB_VERSION)
GCC_INSTALL_VERSION?=10
#COPY GCC SOURCE
deps/src/gcc-%:deps
	make deps/dl/gcc-$*.tar.gz URL=$(GCC_FTP_URL)gcc-$*/gcc-$*.tar.gz
	tar -xf deps/dl/gcc-$*.tar.gz -C $(SRC)
	rm -rf deps/dl/gcc-$*.tar.gz 

#COPY GDB SOURCE
deps/src/gdb-%:deps
	make deps/dl/gdb-$*.tar.xz URL=$(GDB_FTP_URL)/gdb-$*.tar.xz
	tar -xf deps/dl/gdb-$*.tar.xz -C $(SRC)
	rm -rf deps/dl/gdb-$*.tar.xz 
#COPY GLIBC SOURCE
deps/src/glibc:deps
	git clone $(GLIBC_GIT) -b $(GLIBC_VERSION) $@

install-gcc-%:deps/src/gcc-%
	cd $< && ./configure  $(GCC_CONFIGURE_CMD) --program-suffix=-$(word 1,$(subst ., ,$*))  CC=gcc CXX=g++
	make -C $< -j$(JOBS) all
	make -C $< -j$(JOBS) install
	rm -f $(PWD)/deps/local/bin/gcc
	rm -f $(PWD)/deps/local/bin/g++
	ln -s gcc-$(word 1,$(subst ., ,$*)) $(PWD)/deps/local/bin/gcc
	ln -s g++-$(word 1,$(subst ., ,$*)) $(PWD)/deps/local/bin/g++ 

clean-gcc-%:deps/src/gcc-% 
	rm -rf $<

#INSTALL and CLEAN GDB
install-gdb-%:deps/src/gdb-% $(GCC_LOCAL_DEPS)
	cd $< && $(TOOLCHAIN_SET) ./configure $(GDB_CONFIGURE_CMD)
	$(TOOLCHAIN_SET) make -C $< -j$(JOBS)
	$(TOOLCHAIN_SET) make -C $< install -j$(JOBS)
clean-gdb-%:deps/src/gdb-% 
	rm -rf $<
#INSTALL AND CLEAN GLIBC
install-glibc:deps/src/glibc
	mkdir -p $<-build
	cd $<-build && ../glibc/configure $(GLIBC_CONFIGURE_CMD)
	LD_LIBRARY_PATH= make -C $<-build -j$(JOBS)
	LD_LIBRARY_PATH= make -C $<-build install -j$(JOBS)
clean-glibc:deps/src/glibc 
	rm -rf $<
	rm -rf $<-build

#PRECISE DEPENDENCY
deps/local/bin/gdb:
	make install-gdb-$(GDB_VERSION)
	make clean-gdb-$(GDB_VERSION)
deps/local/bin/x86_64-pc-linux-gnu-gcc-%:
	make install-gcc-$*
	make clean-gcc-$*
