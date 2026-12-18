# SpringBoard customization starter (rootless). For rootful see tweak-logos-rootful Makefile.
TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = __NAME__

# devlib components (copied by tools/new_project.py into devlib/<id>/)
__NAME___FILES = Tweak.x $(wildcard devlib/*/*.m)
__NAME___CFLAGS = -fobjc-arc $(addprefix -I,$(wildcard devlib/*))

include $(THEOS_MAKE_PATH)/tweak.mk
