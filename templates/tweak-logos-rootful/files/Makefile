# Rootful (checkra1n / unc0ver / Taurine / palera1n rootful). Installs under /.
# arm64e caveat: Xcode 12+ emits the *new* arm64e ABI, which only loads on iOS 14+.
# For arm64e devices (A12+) on iOS 12-13 you need an old-ABI toolchain (Xcode 11),
# or drop arm64e there. See README.
TARGET := iphone:clang:14.5:12.0
ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = __NAME__

__NAME___FILES = Tweak.x $(wildcard devlib/*/*.m)
__NAME___CFLAGS = -fobjc-arc $(addprefix -I,$(wildcard devlib/*))

include $(THEOS_MAKE_PATH)/tweak.mk
