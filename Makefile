SHELL := /usr/bin/env bash

.PHONY: setup-host setup-toolbox write-config install-autostart run

setup-host:
	./scripts/setup-host.sh

setup-toolbox:
	./scripts/setup-toolbox.sh

write-config:
	./scripts/write-config.sh

install-autostart:
	./scripts/install-autostart.sh

run:
	./scripts/run.sh
