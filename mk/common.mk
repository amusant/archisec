PWD=$(realpath $(shell pwd))
LOCAL=$(PWD)/deps/local
BIN=$(LOCAL)/bin
SRC=$(PWD)/deps/src/
DL=$(PWD)/deps/dl
JOBS?=$(shell echo $$(( $(shell nproc) > 10 ?  10 : $(shell nproc))))

NEW_PATH:=$(LOCAL)/bin:$(PATH)
NEW_LD_LIBRARY_PATH:=$(LOCAL)/lib:$(LOCAL)/lib64
NEW_C_INCLUDE_PATH:=$(LOCAL)/include