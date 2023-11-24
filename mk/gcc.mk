-include mk/common.mk
GCC_FTP_URL=ftp.fu-berlin.de/unix/languages/gcc/releases/
GCC_CONFIGURE_CMD= --prefix=$(PREFIX)  \
	--with-system-lzma --with-system-zlib \
	--enable-languages=c,c++,lto \
    --enable-bootstrap --disable-werror \
    --host=$(HOST) --target=$(TARGET) --build=$(BUILD) \
    --program-prefix= --enable-shared --enable-linker-build-id \
    --enable-clocale=gnu --enable-libstdcxx-debug --enable-libstdcxx-time=yes --enable-threads=posix \
    --enable-plugin --with-system-zlib --with-target-system-zlib=auto --enable-objc-gc=auto --enable-multiarch \
    --with-default-libstdcxx-abi=new --enable-gnu-unique-object --disable-vtable-verify \
	--with-target-system-zlib=auto --enable-objc-gc=auto \
	--enable-multiarch  \
	--with-arch-32=i686 --with-abi=m64 --with-multilib-list=m32,m64,mx32 \
	--enable-multilib --with-tune=generic \
	LIBRARY_PATH=$(PREFIX)/lib:$(PREFIX)/lib64  \
	C_INCLUDE_PATH=$(PREFIX)/include  LIBRARY_PATH=$(PREFIX)/lib:$(PREFIX)/lib64 


$(DL)/%:deps
	mkdir -p $(DL)
	cd $(DL) && wget $(URL)

$(SRC)/gcc-%:deps
	make $(DL)/gcc-$*.tar.gz URL=$(GCC_FTP_URL)gcc-$*/gcc-$*.tar.gz
	tar -xf $(DL)/gcc-$*.tar.gz -C $(SRC)
	rm -rf $(DL)/gcc-$*.tar.gz 

install-gcc-%:$(SRC)/gcc-%
	cd $< && ./configure  $(GCC_CONFIGURE_CMD) --program-suffix=-$(word 1,$(subst ., ,$*))  CC=$(OLD_GCC) CXX=$(OLD_GXX)
	make -C $< -j$(JOBS) all
	make -C $< -j$(JOBS) install
	rm -f $(BIN)/gcc
	rm -f $(BIN)/g++
	ln -s gcc-$(word 1,$(subst ., ,$*)) $(BIN)/gcc
	ln -s g++-$(word 1,$(subst ., ,$*)) $(BIN)/g++ 
clean-gcc-%:$(SRC)/gcc-% 
	rm -rf $<

#Real install target
deps/local/bin/x86_64-pc-linux-gnu-gcc-%:
	make install-gcc-$*
	make clean-gcc-$*
