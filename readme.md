# How to build the Archisec platform
The Archisec platform is composed of 2 parts:
* the gem5 repo and its dependencies (Ramulator, SimPoint...)
* the archisec platform repo.

Clone this repository recursively to import all the element of archisec.

    git clone git@gitlab.enst.fr:archisec/building-archisec.git --recursive


# Building archisec platform
This repository also contains makefile to build and test the archisec platform.

To build our gem5, provided that its repo was cloned, you can use:

    make build-gem5-all

You can also use:

    make build-gem5.opt 

    make build-gem5.fast 

    make build-gem5.debug

To build each gem5 version independantly. 

# Using the platform:
The platform has various requirements depending on the example built.
Generally, it requires:
* An up-to-date compiler for ARM/AARCH64: typically *aarch64-none-linux-gnu*
* Tools for building disk image: *mk2fs*,...

Examples typically try to import the necessary tools but this is not mandatory.


# Testing and building specific platform demo
In building archisec, you can find quick makefile command to test
and run archisec platform example.

You can check each individual example for more detail and more control
over the scenario being run.
## OP-TEE vexpress platform
We developped a basic OP-TEE platform compatible with gem5.
It relies on the Vexpress specifications that gem5 ARM implementation follow.

You can build this platform with:

    make build-optee-python build-optee

You can test this platform boot with:

    make test-optee-vexpress-boot

## OP-TEE rockchip
Our rockchip-platform reproduces the RK3399 SoC from Rockchip on the Rockpi 4 C+.
The produced bootrom can be flash to a SD card to run the same sceneraio on a real hardware.

To build the basic bootrom you need to run:

    make build-optee-rk

To run a boot demo and test this platform you can run: 

    make test-optee-rk-boot




# Importing and building dependencies

Building archisec also features a makefile that:
* Download and Build: 
  * gcc-10.4.0
  * Python3.9
* Install specific python package

This makefile is helpful when you want to build and run gem5 natively without needed
to install dependencies at the system-level.

To build the necessary depencies for gem5, run:

    make build-deps

This command build dependencies and install them in ``deps/local``.
You can then use ``source env.sh`` to use the environment to build gem5.



# Building gem5 manually:

Gem5 requires :
* Scons version 3.0 or newer
* The python library 3.6 or newer
    * This library is generated when building a dynamic python.
* gcc version 7 or newer

You can build gem5 using the following command:

    scons build/ARM/gem5.opt -j8

For the debug version:

    scons build/ARM/gem5.debug -j8

You can add the following argument if you're facing issues with scons detecting the right python version:

    scons build/ARM/gem5.opt -j8 LDFLAGS_EXTRA=-rdynamic PYTHON_CONFIG=$PYTHON39D_CONFIG

# Ubuntu dependancies
To install the necessary package at the system level for ubuntu, this package also provide the following commands.

## For gem5
To automatically install dependences for ubuntu :

    make gem5-ubuntu-deps 

## For Op-tee
To automatically build OP-TEE for ubuntu (installing needed dependencies in the process):

    build-optee-ubuntu