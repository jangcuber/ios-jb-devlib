# Plain Objective-C tweak (no Logos). Rootless by default; for rootful remove
# THEOS_PACKAGE_SCHEME and use TARGET iphone:clang:14.5:12.0 (see tweak-logos-rootful).
TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = __NAME__

__NAME___FILES = Tweak.m $(wildcard devlib/*/*.m)
__NAME___CFLAGS = -fobjc-arc $(addprefix -I,$(wildcard devlib/*))
# MSHookMessageEx comes from CydiaSubstrate (ElleKit/libhooker/Substitute provide it on device).
__NAME___FRAMEWORKS = UIKit
__NAME___LIBRARIES = substrate

include $(THEOS_MAKE_PATH)/tweak.mk
