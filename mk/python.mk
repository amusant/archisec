PYTHON_WGET_URL=https://www.python.org/ftp/python/
PYTHON_CONFIGURE_CMD=--prefix=$(PREFIX) --enable-optimizations  
$(info PYHTON.MK)

deps/src/Python-%:deps
	make deps/dl/Python-$*.tgz URL=$(PYTHON_WGET_URL)$*/Python-$*.tgz
	tar -xf deps/dl/Python-$*.tgz -C $(SRC)
	rm -rf deps/dl/Python-$*.tgz
#INSTALL and CLEAN Python
install-python-%:deps/src/Python-% $(GCC_LOCAL_DEPS)
	$(TOOLCHAIN_SET) cd $< && $(TOOLCHAIN_SET) ./configure $(PYTHON_CONFIGURE_CMD) --enable-shared --with-suffix=d  CC=$(NEW_GCC) CXX=$(NEW_GXX)
	$(TOOLCHAIN_SET) make -C $< clean
	$(TOOLCHAIN_SET) make -C $< -j$(JOBS)
	$(TOOLCHAIN_SET) make -C $< install -j$(JOBS)
install-python-static-%:deps/src/Python-% $(GCC_LOCAL_DEPS)
	$(TOOLCHAIN_SET) cd $< && $(TOOLCHAIN_SET) ./configure $(PYTHON_CONFIGURE_CMD) --disable-shared CC=$(NEW_GCC) CXX=$(NEW_GXX)
	$(TOOLCHAIN_SET) make -C $< clean
	$(TOOLCHAIN_SET) make -C $< -j$(JOBS)
	$(TOOLCHAIN_SET) make -C $< install -j$(JOBS)
clean-python-%:deps/src/Python-% 
	rm -rf $<


#precise dependencies
$(LOCAL)/bin/python3.6:
	make install-python-3.6.15
	pip3.6 install $(PIP36_PACKAGE)
	make clean-python-3.6.15
$(LOCAL)/bin/python3.9: 
	make install-python-static-3.9.16
	make install-python-3.9.16
	rm -f deps/local/bin/python
	ln deps/local/bin/python3.9 deps/local/bin/python
	$(TOOLCHAIN_SET) pip3.9 install $(PIP39_PACKAGE)
	make clean-python-3.9.16

#scons 4.5.0 breaks gem5 sconstruct
deps/local/bin/scons:deps/local/bin/python3.9
	$(BIN)/pip3.9 install scons==4.3.0 