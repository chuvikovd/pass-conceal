PREFIX  ?= /usr/local
LIBEXEC ?= $(PREFIX)/libexec/pass-conceal
SHARE   ?= $(PREFIX)/share/pass-conceal

SWIFTC  ?= swiftc

all: build/pbcopy

build/pbcopy: src/pbcopy.swift
	@mkdir -p build
	$(SWIFTC) -O $< -o $@

install: build/pbcopy
	install -d $(DESTDIR)$(LIBEXEC) $(DESTDIR)$(SHARE)
	install -m 755 build/pbcopy $(DESTDIR)$(LIBEXEC)/pbcopy
	install -m 644 shell/pass-conceal.sh $(DESTDIR)$(SHARE)/pass-conceal.sh

uninstall:
	rm -f $(DESTDIR)$(LIBEXEC)/pbcopy $(DESTDIR)$(SHARE)/pass-conceal.sh
	-rmdir $(DESTDIR)$(LIBEXEC) $(DESTDIR)$(SHARE) 2>/dev/null

clean:
	rm -rf build

.PHONY: all install uninstall clean
