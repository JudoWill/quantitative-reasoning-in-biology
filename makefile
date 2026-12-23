SHELL := /bin/bash
.DEFAULT_GOAL := help

ROOT := $(CURDIR)
export PATH := $(ROOT)/venv/bin:$(PATH)

.PHONY: help all book uploads vale clean install

help:
	@echo "Applied Biostats source makefile"
	@echo
	@echo "  make help       Show this message"
	@echo "  make uploads    Build student notebooks, solutions, and zip files into _workfiles/"
	@echo "  make book       Build the Jupyter Book into _book/"
	@echo "  make all        Build uploads and the book"
	@echo "  make vale       Run vale on content markdown"
	@echo "  make clean      Remove generated _book/, _workfiles/, and otter builds"
	@echo "  make install    Create the course conda environment in ./venv"

all: uploads book

book:
	snakemake -c 1 _book/book

uploads:
	snakemake -c 1 build_student_uploads

vale:
	vale content/*/*.md

clean:
	rm -rf _book
	rm -rf _workfiles
	rm -rf content/Module*/_build

install:
	mamba env create -f env-minimal.yaml -p ./venv
