GNO ?= gno
REMOTE ?= https://rpc.onyx.testnets.gno.land:443

.PHONY: download test test-packages

download:
	(cd ./p/laws && $(GNO) mod download -remote-overrides "gno.land=$(REMOTE)")
	(cd ./r/continuum && $(GNO) mod download -remote-overrides "gno.land=$(REMOTE)")
	(cd ./r/arena && $(GNO) mod download -remote-overrides "gno.land=$(REMOTE)")

test-packages:
	$(GNO) test -v ./p/walras ./p/laws

test:
	$(GNO) test -v ./p/walras ./p/laws ./r/continuum ./r/arena
