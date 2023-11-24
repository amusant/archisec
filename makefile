DEFAULT_PATH:=$(PATH)
DEFAULT_LD_LIBRARY_PATH:=$(LD_LIBRARY_PATH)
default: build-gem5
-include mk/main.mk

BIN=$(LOCAL)/bin
SRC=$(PWD)/deps/src
DL=$(PWD)/deps/dl
ENV_SH=$(PWD)/env.sh
JOBS?=$(shell echo $$(( $(shell nproc) > 10 ?  10 : $(shell nproc))))

#export PATH:=$(LOCAL)/bin:$(PATH)
TOOLCHAIN_SET= PATH=$(NEW_PATH)  LD_LIBRARY_PATH=$(NEW_LD_LIBRARY_PATH) C_INCLUDE_PATH=$(NEW_C_INCLUDE_PATH)
#export LD_LIBRARY_PATH:=$(LOCAL)/lib:$(LOCAL)/lib64
#export C_INCLUDE_PATH:=$(LOCAL)/include
#only build GCC if it's version is too low for building gem5
ifeq ($(shell expr $(GCC_LOCAL_VERSION) \>= 8), 0)
GCC_LOCAL_DEPS=deps/local/bin/x86_64-pc-linux-gnu-gcc-10.1.0 
GDB_LOCAL_DEPS=deps/local/bin/gdb 
NEW_GCC=gcc-$(GCC_INSTALL_VERSION)
NEW_GXX=g++-$(GCC_INSTALL_VERSION)
export CC=$(NEW_GCC)
export CXX=$(NEW_GXX)
endif
DEPENDENCIES=$(GCC_LOCAL_DEPS) deps/local/bin/python3.9 $(GDB_LOCAL_DEPS) deps/local/bin/scons

build-deps:$(DEPENDENCIES)

#BUILD gem5
build-gem5.opt-flag=LINKFLAGS="-rdynamic" --gprof
build-gem5.debug-flag=LINKFLAGS="-rdynamic" --gprof
#improving fast computation
build-gem5.fast-flag=LINKFLAGS=-"rdynamic" --gprof

build-gem5:build-gem5.opt
build-python:deps/local/bin/scons

#BUILD gem5
build-gem5-all: build-gem5.opt build-gem5.debug build-gem5.fast
clean-gem5-all: clean-gem5.opt clean-gem5.debug clean-gem5.fast
build-gem5.%:
	$(TOOLCHAIN_SET) scons -C gem5 gem5/build/ARM/gem5.$* -j$(JOBS) $(build-gem5.$*-flag) 
clean-gem5.%:
	$(TOOLCHAIN_SET) scons -C gem5 -c gem5/build/ARM/gem5.$* -j$(JOBS) 

gem5-ubuntu-deps:
	sudo apt install -y build-essential git m4 scons zlib1g zlib1g-dev \
    libprotobuf-dev protobuf-compiler libprotoc-dev libgoogle-perftools-dev \
    python3-dev libboost-all-dev pkg-config

#OPTEE-Auto-setup
build-optee-ubuntu-apt:
	make -C gem5/archisec-platform/application/lib/optee_tf-a dependencies-ubuntu
build-optee:
	CC=gcc CXX=g++ make -C gem5/archisec/plat/optee_tf-a 
build-optee-python:
	make -C gem5/archisec/plat/arm-toolchain python

build-optee-ubuntu:build-optee-ubuntu-apt build-optee-python build-optee