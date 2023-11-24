-include mk/common.mk
GLIBC_GIT=https://sourceware.org/git/glibc.git
GLIBC_VERSION=release/2.34/master
GLIBC_CONFIGURE_CMD=--prefix=$(PREFIX) \
  --without-selinux
FIRST_GCC_CONFIGURE=--host=$(HOST) --target=$(TARGET) --build=$(BUILD) \
	--with-newlib -v --with-abi=m64 
 

$(SRC)/glibc:deps
	git clone $(GLIBC_GIT) -b $(GLIBC_VERSION) $@
$(SRC)/glibc/gcc-%:$(SRC)/glibc
	make $(DL)/gcc-$*.tar.gz URL=$(GCC_FTP_URL)gcc-$*/gcc-$*.tar.gz
	tar -xf $(DL)/gcc-$*.tar.gz -C $(SRC)/glibc/
	rm -rf $(DL)/gcc-$*.tar.gz 

first-gcc-%:$(SRC)/glibc/gcc-%
	mkdir -p $(SRC)/glibc/first-gcc/
	cd $< && ./configure $(FIRST_GCC_CONFIGURE) --prefix=$(SRC)/glibc/first-gcc/ CC=$(OLD_GCC)
	make -C $< -j$(JOBS) all-gcc

install-glibc:$(SRC)/glibc
	mkdir -p $<-build
	cd $<-build && ../glibc/configure $(GLIBC_CONFIGURE_CMD) CC=$(OLD_GCC)
	LD_LIBRARY_PATH= make -C $<-build -j$(JOBS) 
	LD_LIBRARY_PATH= make -C $<-build install -j$(JOBS)
clean-glibc:deps/src/glibc 
	rm -rf $<
	rm -rf $<-build