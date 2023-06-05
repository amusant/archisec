GCC_LOCAL_VERSION=$(shell expr `gcc -dumpversion | cut -f1 -d.`)

GDB_FTP_URL=ftp.lip6.fr/pub/gnu/gdb/
GDB_CONFIGURE_CMD=--prefix=$(PWD)/deps/local --host=x86_64-pc-linux-gnu --target=x86_64-pc-linux-gnu \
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

GCC_FTP_URL=ftp.fu-berlin.de/unix/languages/gcc/releases/
GCC_CONFIGURE_CMD= --prefix=$(PWD)/deps/local \
	--with-system-lzma --with-system-zlib \
	--enable-languages=c,c++,lto \
    --enable-bootstrap --disable-werror \
    --target=x86_64-pc-linux-gnu --host=x86_64-pc-linux-gnu --build=x86_64-pc-linux-gnu \
    --program-prefix= --enable-shared --enable-linker-build-id --without-included-gettext \
    --enable-clocale=gnu --enable-libstdcxx-debug --enable-libstdcxx-time=yes --enable-threads=posix \
    --enable-plugin --enable-default-pie --with-system-zlib --with-target-system-zlib=auto --enable-objc-gc=auto --enable-multiarch \
    --with-default-libstdcxx-abi=new --enable-gnu-unique-object --disable-vtable-verify \
	--with-target-system-zlib=auto --enable-objc-gc=auto \
	--enable-multiarch  \
	--with-arch-32=i686 --with-abi=m64 --with-multilib-list=m32,m64,mx32 \
	--enable-multilib --with-tune=generic \


PYTHON_WGET_URL=https://www.python.org/ftp/python/
PYTHON_CONFIGURE_CMD=--prefix=$(PWD)/deps/local --enable-optimizations  --enable-shared 

OPENSSL_GIT_URL=https://github.com/openssl/openssl.git
OPENSSL_CONFIGURE_CMD=--prefix=$(PWD)/deps/local 

PWD=$(realpath $(shell pwd))
LOCAL=$(PWD)/deps/local
BIN=$(LOCAL)/bin
SRC=$(PWD)/deps/src
DL=$(PWD)/deps/dl
ENV_SH=$(PWD)/env.sh
JOBS=10

export PATH:=$(LOCAL)/bin:$(PATH)
export LD_LIBRARY_PATH=$(LOCAL)/lib:$(LOCAL)/lib32/:$(LOCAL)/lib64
#DEPS folder
default: gem5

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
	git clone $(OPENSSL_GIT_URL) deps/src/openssl
#INSTALL AND CLEAN GCC
install-gcc-%:deps/src/gcc-%
	cd $< && ./configure $(GCC_CONFIGURE_CMD)
	make -C $< -j$(JOBS)
	make -C $< install -j$(JOBS)
clean-gcc-%:deps/src/gcc-% 
	rm -rf $<
#INSTALL and CLEAN Python
install-python-%:deps/src/Python-%
	cd $< && ./configure $(PYTHON_CONFIGURE_CMD)
	make -C $< -j$(JOBS)
	make -C $< install -j$(JOBS)
clean-python-%:deps/src/Python-% 
	rm -rf $<
#INSTALL and CLEAN GDB
install-gdb-%:deps/src/gdb-%
	cd $< && ./configure $(GDB_CONFIGURE_CMD)
	make -C $< -j$(JOBS)
	make -C $< install -j$(JOBS)
clean-gdb-%:deps/src/gdb-% 
	rm -rf $<
install-openssl:deps/src/openssl
	cd $< && ./Configure $(OPENSSL_CONFIGURE_CMD)
	make -C $< -j$(JOBS)
	make -C $< install -j$(JOBS)
clean-openssl:deps/src/openssl
	rm -rf $<
#DEPENDENCIES
#BUILDING DEPENCIES
#only build GCC if it's version is too low for building gem5
ifeq ($(shell expr $(GCC_LOCAL_VERSION) \>= 8), 0)
GCC_LOCAL_DEPS=deps/local/bin/x86_64-pc-linux-gnu-gcc-10.1.0 
GDB_LOCAL_DEPS=deps/local/bin/gdb 
endif
$(info $(GCC_LOCAL_DEPS))
PIP36_PACKAGE=ipython telnetlib3
PIP39_PACKAGE=ipython pyelftools pycryptodome pre-commit pydot
deps/local/bin/gdb:deps $(GCC_LOCAL_DEPS)
	make install-gdb-11.2
	make clean-gdb-11.2
deps/local/bin/x86_64-pc-linux-gnu-gcc-%:deps
	make install-gcc-$*
	make clean-gcc-$*
deps/local/bin/python3.6:deps $(GCC_LOCAL_DEPS)
	make install-python-3.6.15
	pip3.6 install $(PIP36_PACKAGE)
	make clean-python-3.6.15
deps/local/bin/python3.9:deps $(GCC_LOCAL_DEPS)
	make install-python-3.9.16
	ln deps/local/bin/python3.9 deps/local/bin/python
	pip3.9 install $(PIP39_PACKAGE)
	make clean-python-3.9.16
#scons 4.5.0 breaks gem5 sconstruct
deps/local/bin/scons:deps/local/bin/python3.9
	deps/local/bin/pip3.9 install scons==4.3.0 
DEPENDENCIES=$(GCC_LOCAL_DEPS) deps/local/bin/python3.9 $(GDB_LOCAL_DEPS) deps/local/bin/scons

clean-deps:
	rm -rf deps
build-deps:$(DEPENDENCIES)

#BUILD gem5
build-gem5-debug-opt=
build-gem5-debug-flag=--gprof
build-gem5:build-gem5-opt
build-gem5-%:
	scons -C gem5 gem5/build/ARM/gem5.$* -j$(JOBS) $(build-gem5-$*-flag)

#FAST Set up
build-optee-ubuntu-apt:
	make -C gem5/archisec-platform/application/lib/optee_tf-a dependencies-ubuntu
build-optee:
	make -C gem5/archisec-platform/application/lib/optee_tf-a -j2
build-optee-python:
	make -C gem5/archisec-platform/application/lib/optee_tf-a toolchain_python

build-optee-ubuntu:build-optee-ubuntu-apt build-optee build-optee-python
