SHELL=/bin/sh

all: build install

build:
	dune build

clean:

distclean: clean
	$(RM) -fr _build

install:
	cp _build/default/driver.exe ../../bin/nspbind
