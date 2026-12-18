# Orion (Swift) tweak, rootless. Based on Theos NIC iphone/tweak_swift.
# First build compiles Orion's preprocessor (needs network for SwiftPM deps once; slow).
TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = __NAME__

__NAME___FILES = $(shell find Sources/__NAME__ -name '*.swift') $(shell find Sources/__NAME__C -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp') $(wildcard devlib/*/*.m)
__NAME___SWIFTFLAGS = -ISources/__NAME__C/include
__NAME___CFLAGS = -fobjc-arc -ISources/__NAME__C/include $(addprefix -I,$(wildcard devlib/*))

include $(THEOS_MAKE_PATH)/tweak.mk
