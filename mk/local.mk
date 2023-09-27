
PWD=$(realpath $(shell pwd))
LOCAL=$(PWD)/deps/local
BIN=$(LOCAL)/bin

NEW_PATH:=$(LOCAL)/bin:$(PATH)
NEW_LD_LIBRARY_PATH:=$(LOCAL)/lib:$(LOCAL)/lib64
NEW_C_INCLUDE_PATH:=$(LOCAL)/include
NEW_GCC=gcc
NEW_GXX=g++
TOOLCHAIN_SET= PATH=$(NEW_PATH)  LD_LIBRARY_PATH=$(NEW_LD_LIBRARY_PATH) C_INCLUDE_PATH=$(NEW_C_INCLUDE_PATH)


GCC_LOCAL_VERSION=$(shell expr `gcc -dumpversion | cut -f1 -d.`)

PREFIX=$(PWD)/deps/local
HOST=x86_64-pc-linux-gnu 
TARGET=x86_64-pc-linux-gnu
BUILD=x86_64-pc-linux-gnu

GCC_INSTALL_VERSION=10

GDB_VERSION=11.2
GDB_SRC=deps/src/gdb-$(GDB_VERSION)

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


PYTHON_WGET_URL=https://www.python.org/ftp/python/
PYTHON_CONFIGURE_CMD=--prefix=$(PREFIX) --enable-optimizations  

OPENSSL_GIT_URL=https://github.com/openssl/openssl.git
OPENSSL_CONFIGURE_CMD=--prefix=$(PREFIX)  
GLIBC_GIT=https://sourceware.org/git/glibc.git
GLIBC_VERSION=release/2.34/master
deps:
	mkdir -p deps
	mkdir -p deps/local
	mkdir -p deps/src
deps/dl/%:deps
	mkdir -p deps/dl
	cd deps/dl && wget $(URL)
deps-clean:deps
	rm -rf deps
deps/src/gcc-%:deps
	make deps/dl/gcc-$*.tar.gz URL=$(GCC_FTP_URL)gcc-$*/gcc-$*.tar.gz
	tar -xf deps/dl/gcc-$*.tar.gz -C $(SRC)
	rm -rf deps/dl/gcc-$*.tar.gz 
deps/src/Python-%:deps
	make deps/dl/Python-$*.tgz URL=$(PYTHON_WGET_URL)$*/Python-$*.tgz
	tar -xf deps/dl/Python-$*.tgz -C $(SRC)
	rm -rf deps/dl/Python-$*.tgz
deps/src/gdb-%:deps
	make deps/dl/gdb-$*.tar.xz URL=$(GDB_FTP_URL)/gdb-$*.tar.xz
	tar -xf deps/dl/gdb-$*.tar.xz -C $(SRC)
	rm -rf deps/dl/gdb-$*.tar.xz 
deps/src/openssl:deps
	git clone $(OPENSSL_GIT_URL) $@
deps/src/glibc:deps
	git clone $(GLIBC_GIT) -b $(GLIBC_VERSION) $@
#INSTALL AND CLEAN GCC
install-gcc-%:deps/src/gcc-%
	cd $< && ./configure  $(GCC_CONFIGURE_CMD) --program-suffix=-$(word 1,$(subst ., ,$*))  CC=gcc CXX=g++
	make -C $< -j$(JOBS) all
	make -C $< -j$(JOBS) install
	rm -f $(PWD)/deps/local/bin/gcc
	rm -f $(PWD)/deps/local/bin/g++
	ln -s gcc-$(word 1,$(subst ., ,$*)) $(PWD)/deps/local/bin/gcc
	ln -s g++-$(word 1,$(subst ., ,$*)) $(PWD)/deps/local/bin/g++ 

install-glibc-gcc-%:deps/src/gcc-% deps/src/glibc deps/src/gdb-$(GDB_VERSION)
	make -C $< distclean || true
	cd $< && ./configure --host=$(HOST) --target=$(TARGET) --build=$(BUILD) --program-suffix= --prefix=/tmp/gcc-first-stage --without-headers --with-newlib -v CC=gcc CXX=g++
	make -C $< -j$(JOBS) all-gcc  
	make -C $< -j$(JOBS) all-target-libgcc
	make -C $< -j$(JOBS) install-gcc install-target-libgcc
	mkdir -p deps/src/glibc-build
	cd deps/src/glibc-build && CC=/tmp/gcc-first-stage/bin/gcc ../glibc/configure $(GLIBC_CONFIGURE_CMD) --without-selinux
	make -C deps/src/glibc-build -j$(JOBS) all 
	make -C deps/src/glibc-build -j$(JOBS) install
	make -C $< distclean
	cd $< && ./configure $(GCC_CONFIGURE_CMD) --program-suffix=-$(word 1,$(subst ., ,$*))  CC=/tmp/gcc-first-stage/bin/gcc
	make -C $< -j$(JOBS) all 
	make -C $< -j$(JOBS) install
	$(GDB_SRC) && ./configure $(GDB_CONFIGURE_CMD) CC=gcc-$(word 1,$(subst ., ,$*))
	make -C $(GDB_SRC) -j$(JOBS)
	make -C $(GDB_SRC) install -j$(JOBS)
clean-gcc-%:deps/src/gcc-% 
	rm -rf $<
install-glibc:deps/src/glibc
	mkdir -p $<-build
	cd $<-build && ../glibc/configure $(GLIBC_CONFIGURE_CMD)
	LD_LIBRARY_PATH= make -C $<-build -j$(JOBS)
	LD_LIBRARY_PATH= make -C $<-build install -j$(JOBS)
clean-glibc:deps/src/glibc 
	rm -rf $<
	rm -rf $<-build
#INSTALL and CLEAN Python
install-python-%:deps/src/Python-% $(GCC_LOCAL_DEPS)
	$(TOOLCHAIN_SET) cd $< && $(TOOLCHAIN_SET) ./configure $(PYTHON_CONFIGURE_CMD) --enable-shared --with-suffix=d  CC=$(NEW_GCC) CXX=$(NEW_GXX)
	$(TOOLCHAIN_SET) make -C $< clean
	$(TOOLCHAIN_SET) make -C $< -j$(JOBS)
	$(TOOLCHAIN_SET) make -C $< install -j$(JOBS)
install-python-static-%:deps/src/Python-% $(GCC_LOCAL_DEPS)
	$(TOOLCHAIN_SET) cd $< && $(TOOLCHAIN_SET) ./configure $(PYTHON_CONFIGURE_CMD) --disable-shared CC=$(NEW_GCC) CXX=$(NEW_GXX)
	$(TOOLCHAIN_SET) make -C $< clean
	$(TOOLCHAIN_SET) make -C $< -j$(JOBS)
	$(TOOLCHAIN_SET) make -C $< install -j$(JOBS)
clean-python-%:deps/src/Python-% 
	rm -rf $<
#INSTALL and CLEAN GDB
install-gdb-%:deps/src/gdb-% $(GCC_LOCAL_DEPS)
	cd $< && $(TOOLCHAIN_SET) ./configure $(GDB_CONFIGURE_CMD)
	$(TOOLCHAIN_SET) make -C $< -j$(JOBS)
	$(TOOLCHAIN_SET) make -C $< install -j$(JOBS)
clean-gdb-%:deps/src/gdb-% 
	rm -rf $<
install-openssl:deps/src/openssl $(GCC_LOCAL_DEPS)
	cd $< && ./Configure $(OPENSSL_CONFIGURE_CMD)
	make -C $< -j$(JOBS)
	make -C $< install -j$(JOBS)
clean-openssl:deps/src/openssl
	rm -rf $<
#DEPENDENCIES
#BUILDING DEPENCIES

$(info $(GCC_LOCAL_DEPS))
PIP36_PACKAGE=ipython telnetlib3
PIP39_PACKAGE=ipython pyelftools pycryptodome pre-commit pydot cryptography
#precise dependencies
deps/local/bin/gdb:
	make install-gdb-$(GDB_VERSION)
	make clean-gdb-$(GDB_VERSION)
deps/local/bin/x86_64-pc-linux-gnu-gcc-%:
	make install-gcc-$*
	make clean-gcc-$*
deps/local/bin/python3.6:
	make install-python-3.6.15
	pip3.6 install $(PIP36_PACKAGE)
	make clean-python-3.6.15
deps/local/bin/python3.9: 
	make install-python-static-3.9.16
	make install-python-3.9.16
	rm -f deps/local/bin/python
	ln deps/local/bin/python3.9 deps/local/bin/python
	$(TOOLCHAIN_SET) pip3.9 install $(PIP39_PACKAGE)
	make clean-python-3.9.16
deps/local/lib/libssl.so:
	make install-openssl
	make clean-openssl
#scons 4.5.0 breaks gem5 sconstruct
deps/local/bin/scons:deps/local/bin/python3.9
	$(BIN)/pip3.9 install scons==4.3.0 

gcc-specs:
	gcc-10 -dumpspecs 

clean-deps:
	rm -rf deps