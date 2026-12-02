APP := build/Timer.app

.PHONY: build debug app icon run install clean help

help:
	@echo "make build    - swift release build"
	@echo "make debug    - swift debug build"
	@echo "make app      - build $(APP) bundle"
	@echo "make icon    - regenerate Resources/AppIcon.icns"
	@echo "make run      - build and open the app"
	@echo "make install  - copy the app to /Applications"
	@echo "make clean    - remove build artifacts"

build:
	swift build -c release

debug:
	swift build

app:
	./build_app.sh

icon:
	swift scripts/make_icon.swift Resources/AppIcon.icns

run: app
	open $(APP)

install: app
	rm -rf /Applications/Timer.app
	cp -R $(APP) /Applications/

clean:
	swift package clean
	rm -rf build
