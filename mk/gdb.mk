-include mk/common.mk
GDB_VERSION=11.2
GDB_SRC=deps/src/gdb-$(GDB_VERSION)

GDB_FTP_URL=ftp.lip6.fr/pub/gnu/gdb/
GDB_CONFIGURE_CMD=--prefix=$(PREFIX) --host=$(HOST) --target=$(TARGET) \
             --with-expat \
             --without-libunwind-ia64 \
             --with-lzma \
             --without-babeltrace \
             --without-intel-pt \
             --disable-libmcheck \
             --with-mpfr \
             --without-guile \
             --enable-tui --enable-64-bit-bfd --with-curses --with-system-readline \
             --disable-source-highligh  \
             --with-python=/usr

$(DL)/%:deps
	mkdir -p $(DL)
	cd $(DL) && wget $(URL)
$(SRC)/gdb-%:deps
	make $(DL)/gdb-$*.tar.xz URL=$(GDB_FTP_URL)/gdb-$*.tar.xz
	tar -xf $(DL)/gdb-$*.tar.xz -C $(SRC)
	rm -rf $(DL)/gdb-$*.tar.xz 

install-gdb-%:$(SRC)/gdb-% $(GCC_LOCAL_DEPS)
	cd $< && $(TOOLCHAIN_SET) ./configure $(GDB_CONFIGURE_CMD)
	$(TOOLCHAIN_SET) make -C $< -j$(JOBS)
	$(TOOLCHAIN_SET) make -C $< install -j$(JOBS)
clean-gdb-%:$(SRC)/gdb-% 
	rm -rf $<

deps/local/bin/gdb:
	make install-gdb-$(GDB_VERSION)
	make clean-gdb-$(GDB_VERSION)