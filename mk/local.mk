

NEW_GCC=gcc
NEW_GXX=g++

OLD_GCC=gcc
OLD_GXX=g++
#export LD_LIBRARY_PATH:=$(LOCAL)/lib:$(LOCAL)/lib64
#export C_INCLUDE_PATH:=$(LOCAL)/include
#only build GCC if it's version is too low for building gem5
GCC_LOCAL_VERSION=$(shell expr `gcc -dumpversion | cut -f1 -d.`)
GCC_INSTALL_FULL_VERSION=11.3.0#10.1.0
GCC_INSTALL_VERSION=11

ifeq ($(shell expr $(GCC_LOCAL_VERSION) \>= 8), 0)
GCC_LOCAL_DEPS=deps/local/bin/x86_64-pc-linux-gnu-gcc-$(GCC_INSTALL_FULL_VERSION)
GDB_LOCAL_DEPS=deps/local/bin/gdb 
NEW_GCC=gcc-$(GCC_INSTALL_VERSION)
NEW_GXX=g++-$(GCC_INSTALL_VERSION)
export CC=$(NEW_GCC)
export CXX=$(NEW_GXX)
endif


HOST=x86_64-pc-linux-gnu 
TARGET=x86_64-pc-linux-gnu
BUILD=x86_64-pc-linux-gnu



-include mk/gcc.mk
-include mk/glibc.mk
-include mk/binutils.mk
-include mk/gdb.mk
-include mk/openssl.mk
-include mk/python.mk



gcc-specs:
	gcc-10 -dumpspecs 
deps:
	mkdir -p deps
	mkdir -p deps/local
	mkdir -p deps/src
clean-deps:
	rm -rf deps
