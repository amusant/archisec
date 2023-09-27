
-include mk/common.mk

CMAKE_UPPER_URL=https://github.com/Kitware/CMake/releases/download/v3.27.4/
CMAKE_URL=$(CMAKE_UPPER_URL)/cmake-3.27.4-linux-x86_64.tar.gz
CMAKE_TAR_GZ=$(DL)/cmake-3.27.4-linux-x86_64.tar.gz

CLANG_URL=https://github.com/llvm/llvm-project.git
CLANG_OPTION=-G "Unix Makefiles" \
-DCMAKE_INSTALL_PREFIX=$(LOCAL)\
-DLLVM_ENABLE_PROJECTS="clang;clang-tools-extra;lldb;lld;polly"\
-DCMAKE_BUILD_TYPE=Release\
-DLLVM_PARALLEL_COMPILE_JOBS=$(JOBS) \
-DLLVM_PARALLEL_LINK_JOBS=$(JOBS)


$(CMAKE_TAR_GZ):
	cd $(DL) && wget $(CMAKE_URL)

install-cmake:$(CMAKE_TAR_GZ)
	tar -xf $< -C $(LOCAL) --strip-components=1 cmake-3.27.4-linux-x86_64 
	rm -rf $<


$(SRC)/clang:
	git clone --depth 1 $(CLANG_URL) $(SRC)/clang
	
$(SRC)/clang/build:$(SRC)/clang
	PATH=$(NEW_PATH) cmake --version
	mkdir $</build
	PATH=$(NEW_PATH) CC=gcc-10 cmake CXX=g++-10 -S $</llvm -B $</build $(CLANG_OPTION)

build-clang:$(SRC)/clang/build
	PATH=$(NEW_PATH) make -C $< 

