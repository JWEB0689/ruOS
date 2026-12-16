SHELL := /bin/bash
VERSION := 0.7.0
CRATES := ruos-agent ruos-backup ruos-sensors ruos-voice
CRATE_BASE := crates
OUTDIR := out
SCRIPTS := scripts

.PHONY: all amd64 arm64 deb deb-amd64 deb-arm64 deb-brain deb-embedder clean test-docker test-arm64 release

all: amd64 arm64

amd64:
	@mkdir -p $(OUTDIR)/amd64
	@for crate in $(CRATES); do \
		if [ -d $(CRATE_BASE)/$$crate ]; then \
			echo "==> Building $$crate (amd64, native)"; \
			cd $(CRATE_BASE)/$$crate && \
			cargo build --release && \
			cp target/release/$$crate ../../$(OUTDIR)/amd64/ || exit 1; \
		fi; \
		done

arm64:
	@mkdir -p $(OUTDIR)/arm64
	@for crate in $(CRATES); do \
		if [ -d $(CRATE_BASE)/$$crate ]; then \
			echo "==> Building $$crate (arm64, cross)"; \
			cd $(CRATE_BASE)/$$crate && \
			cross build --release --target aarch64-unknown-linux-gnu && \
			cp target/aarch64-unknown-linux-gnu/release/$$crate ../../$(OUTDIR)/arm64/ || exit 1; \
		fi; \
		done

deb-amd64: amd64
	$(SCRIPTS)/build-deb.sh amd64

deb-arm64: arm64
	$(SCRIPTS)/build-deb.sh arm64

deb: deb-amd64 deb-arm64

deb-brain:
	$(SCRIPTS)/build-brain-deb.sh

deb-desktop:
	$(SCRIPTS)/build-desktop-deb.sh

deb-embedder:
	$(SCRIPTS)/build-embedder-deb.sh

test-docker: deb-amd64 deb-brain
	$(SCRIPTS)/test-install.sh

test-arm64: deb-arm64
	$(SCRIPTS)/test-arm64-qemu.sh

release: deb deb-brain deb-embedder test-docker test-arm64

clean:
	rm -rf $(OUTDIR)
