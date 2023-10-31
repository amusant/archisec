
PWD=$(realpath $(shell pwd))
LOCAL=deps/local
PREFIX=$(PWD)/deps/local
BIN=$(PREFIX)/bin

NEW_PATH:=$(PREFIX)/bin:$(PATH)
NEW_LD_LIBRARY_PATH:=$(PREFIX)/lib:$(PREFIX)/lib64
NEW_C_INCLUDE_PATH:=$(PREFIX)/include
NEW_GCC=gcc
NEW_GXX=g++
TOOLCHAIN_SET= PATH=$(NEW_PATH)  LD_LIBRARY_PATH=$(NEW_LD_LIBRARY_PATH) C_INCLUDE_PATH=$(NEW_C_INCLUDE_PATH)
GCC_LOCAL_VERSION=$(shell expr `gcc -dumpversion | cut -f1 -d.`)


HOST=x86_64-pc-linux-gnu 
TARGET=x86_64-pc-linux-gnu
BUILD=x86_64-pc-linux-gnu

$(info local=$(LOCAL))


deps:
	mkdir -p deps
	mkdir -p deps/local
	mkdir -p deps/src
deps/dl/%:deps
	mkdir -p deps/dl
	cd deps/dl && wget $(URL)
deps-clean:deps
	rm -rf deps


