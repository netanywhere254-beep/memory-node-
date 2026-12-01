SHELL := /bin/sh
.PHONY: check test
check: test
	python3 -m py_compile bin/ingest-inbox.py bin/recall-brief.py
	sh -n bin/*.sh install.sh
	@echo "Static checks passed."
test:
	python3 -m unittest discover -s tests -v
