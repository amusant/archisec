OPTEE_RK_DIR=archisec/plat/optee-rk
OPTEE_RK_DEMO_DIR=archisec/application/example/optee-4.4-rk-attack

#Building the OP-TEE bootrom for the rockchip platform
build-optee-rk-toolchain:
	make -C $(OPTEE_RK_DIR) toolchains toolchains_python  toolchains_pip_install_default toolchains_openssl JOBS=$(JOBS)

build-optee-rk: build-optee-rk-toolchain
	make -C $(OPTEE_RK_DIR) rk-build-all-optee-3.21.0 rk-build-all-optee-4.4.0 JOBS=$(JOBS)

build-optee-rk-wsl: build-optee-rk-toolchain
	make -C $(OPTEE_RK_DIR) rk-build-all-wsl-optee-3.21.0 rk-build-all-wsl-optee-4.4.0 JOBS=$(JOBS)

#Lauching boot demo for optee-rk-demo

test-optee-rk-boot:
	make -C $(OPTEE_RK_DEMO_DIR) disk
	make -C $(OPTEE_RK_DEMO_DIR) bootpoint