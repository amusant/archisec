# How to build the Archisec platform
The Archisec platform is composed of 3 parts:
* the gem5 repo and its dependencies (Ramulator, SimPoint...)
* the archisec platform repo.

You can clone directly the gem5 repo recursively to also clone the archisec platform.

The branch that you should clone is :
* gem5v22-lirmm-dev

Running the following command:

    git clone git@gitlab.enst.fr:archisec/gem5-lirmm.git -b gem5v22-lirmm-dev --recursive


# Building gem5:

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

# Using the platform:
The platform has various requirements depending on the example built.
Generally, it requires:
* An up-to-date compiler for ARM/AARCH64: typically *aarch64-none-linux-gnu*
* Tools for building disk image: *mk2fs*,...

# Automatic makefile

There is also a provided makefile that:
* Download and Build: 
  * gcc-10.4.0
  * Python3.6
  * Python3.9
* Install specific python package
* Build gem5 with the environement created
*  

