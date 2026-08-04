# Pin the stylua version used by CI for reproducible formatting checks.
STYLUA_VERSION ?= 0.20.0

.PHONY: fmt check

fmt:
	stylua lua/ plugin/ ftplugin/ examples/

check:
	stylua --check lua/ plugin/ ftplugin/ examples/
