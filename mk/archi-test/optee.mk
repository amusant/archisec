
OPTEE_TFA_DIR=archisec/plat/optee_tf-a 
ARM_TOOLCHAIN_DIR=archisec/plat/arm-toolchain
build-optee:
	CC=gcc CXX=g++ make -C $(OPTEE_TFA_DIR)
build-optee-python:
	make -C$(ARM_TOOLCHAIN_DIR) python
	