PWD=$(realpath $(shell pwd))
LOCAL=$(PWD)/deps/local
BIN=$(LOCAL)/bin
SRC=$(PWD)/deps/src/
DL=$(PWD)/deps/dl
MAX_JOBS=20
JOBS?=$(shell echo $$(( $(shell nproc) > $(MAX_JOBS) ?  $(MAX_JOBS) : $(shell nproc))))

NEW_PATH:=$(LOCAL)/bin:$(PATH)
NEW_LD_LIBRARY_PATH:=$(LOCAL)/lib:$(LOCAL)/lib64
NEW_C_INCLUDE_PATH:=$(LOCAL)/include

#NEW_GCC=gcc
#NEW_GXX=g++
TOOLCHAIN_SET= PATH="$(NEW_PATH)" LD_LIBRARY_PATH="$(NEW_LD_LIBRARY_PATH)" C_INCLUDE_PATH="$(NEW_C_INCLUDE_PATH)"
TOOL_MAKE=$(TOOLCHAIN_SET) make

HOST=x86_64-pc-linux-gnu 
TARGET=x86_64-pc-linux-gnu
BUILD=x86_64-pc-linux-gnu
PREFIX=$(LOCAL)

OLD_GCC?=gcc
OLD_GXX?=g++
