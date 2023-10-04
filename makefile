DEFAULT_PATH:=$(PATH)
DEFAULT_LD_LIBRARY_PATH:=$(LD_LIBRARY_PATH)
default: build-gem5
-include mk/local.mk

JOBS?=$(shell echo $$(( $(shell nproc) > 10 ?  10 : $(shell nproc))))


DEPENDENCIES=$(GCC_LOCAL_DEPS) deps/local/bin/python3.9 $(GDB_LOCAL_DEPS) deps/local/bin/scons

build-deps:$(DEPENDENCIES)

#BUILD gem5
build-gem5-opt-flag=LINKFLAGS="-rdynamic"
build-gem5-debug-flag=LINKFLAGS="-rdynamic"
#improving fast computation
build-gem5-fast-flag=LINKFLAGS=-"rdynamic"
build-gem5:build-gem5-opt
build-python:deps/local/bin/scons
build-gem5-%:
	$(TOOLCHAIN_SET) scons -C gem5 gem5/build/ARM/gem5.$* -j$(JOBS) $(build-gem5-$*-flag)

build-gem5-%-prof:
	$(TOOLCHAIN_SET) scons -C gem5 gem5/build/ARM/gem5.$* -j$(JOBS) --gprof $(build-gem5-$*-flag) 
clean-gem5-%:
	$(TOOLCHAIN_SET) scons -C gem5 -c gem5/build/ARM/gem5.$* -j$(JOBS) 
build-all-gprof:build-gem5-fast-prof build-gem5-debug-prof build-gem5-opt-prof
clean-all:clean-gem5-fast clean-gem5-debug clean-gem5-opt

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