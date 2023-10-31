
GCC_INSTALL_VERSION=10.1.0
GDB_VERSION=11.2

$(info $(GCC_LOCAL_DEPS))
PIP36_PACKAGE=ipython telnetlib3
PIP39_PACKAGE=ipython pyelftools pycryptodome pre-commit pydot cryptography


-include mk/local.mk
-include mk/gcc.mk
-include mk/openssl.mk
-include mk/python.mk


gcc-specs:
	gcc-10 -dumpspecs 

clean-deps:
	rm -rf deps

install-gcc:deps/local/bin/x86_64-pc-linux-gnu-gcc-$(GCC_INSTALL_VERSION)
	