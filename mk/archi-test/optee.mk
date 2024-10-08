
OPTEE_TFA_DIR=archisec/plat/optee_tf-a 
ARM_TOOLCHAIN_DIR=archisec/plat/arm-toolchain
OPTEE_BOOT_DEMO=archisec/application/example/optee_sec_sign
build-optee:
	CC=gcc CXX=g++ make -C $(OPTEE_TFA_DIR)
	
build-optee-python:
	make -C $(ARM_TOOLCHAIN_DIR) python

test-optee-vexpress-boot:
	make -C $(OPTEE_BOOT_DEMO) bootpoint