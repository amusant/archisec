OPENSSL_GIT_URL=https://github.com/openssl/openssl.git
OPENSSL_CONFIGURE_CMD=--prefix=$(PREFIX)  

#COPY SOURCE
deps/src/openssl:deps
	git clone $(OPENSSL_GIT_URL) $@

install-openssl:deps/src/openssl $(GCC_LOCAL_DEPS)
	cd $< && ./Configure $(OPENSSL_CONFIGURE_CMD)
	make -C $< -j$(JOBS)
	make -C $< install -j$(JOBS)
clean-openssl:deps/src/openssl
	rm -rf $<

deps/local/lib/libssl.so:
	make install-openssl
	make clean-openssl