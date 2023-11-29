
GCC_INSTALL_FULL_VERSION=11.3.0#10.1.0
GCC_INSTALL_VERSION=11
GDB_VERSION=11.2

$(info $(GCC_LOCAL_DEPS))
PIP36_PACKAGE=ipython telnetlib3
PIP39_PACKAGE=ipython pyelftools pycryptodome pre-commit pydot cryptography


-include mk/local.mk



install-gcc:deps/local/bin/x86_64-pc-linux-gnu-gcc-$(GCC_INSTALL_FULL_VERSION)

install-python:deps/local/bin/scons
	