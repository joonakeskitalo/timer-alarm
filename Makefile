APP := build/Timer.app

.PHONY: build debug app run install clean help

help:
	@echo "make build    - swift release build"
	@echo "make debug    - swift debug build"
	@echo "make app      - build $(APP) bundle"
	@echo "make run      - build and open the app"
	@echo "make install  - copy the app to /Applications"
	@echo "make clean    - remove build artifacts"

build:
	swift build -c release

debug:
	swift build

app:
	./build_app.sh

run: app
	open $(APP)

install: app
	rm -rf /Applications/Timer.app
	cp -R $(APP) /Applications/

clean:
	swift package clean
	rm -rf build
