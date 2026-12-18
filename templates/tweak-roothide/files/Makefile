# roothide (Dopamine-roothide / Bootstrap). jbroot is a random path; use jbroot()/DLJBPath.
# Requires roothide's Theos fork (https://github.com/roothide/theos), which provides
# the 'roothide' package scheme, <roothide.h> and libroothide. Stock Theos fails with
# "'roothide' package scheme does not exist".
TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = roothide
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = __NAME__

__NAME___FILES = Tweak.x $(wildcard devlib/*/*.m)
__NAME___CFLAGS = -fobjc-arc -DDL_SCHEME_ROOTHIDE=1 $(addprefix -I,$(wildcard devlib/*))

include $(THEOS_MAKE_PATH)/tweak.mk
