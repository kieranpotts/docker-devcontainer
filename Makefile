.PHONY: build publish version format help

help:
	@echo "Available targets:"
	@echo "  build   - Compile the image"
	@echo "  publish - Publish the image to Docker Hub"
	@echo "  version - Tag a new release point"
	@echo "  format  - Format the Markdown files"
	@echo "  help    - Show this help message"

build:
	./run/build

publish:
	./run/publish

version:
	./run/version

format:
	./run/format
