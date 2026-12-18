TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME ?= rootless

include $(THEOS)/makefiles/common.mk

# Theos' framework.mk copies the built framework into $(THEOS_LIBRARY_PATH) (= $THEOS/lib) so other
# projects can link it. Keep that copy inside this project instead of modifying the shared Theos
# install: consumers use -F<this project>/.theos/sdk/iphone/rootless (see README).
THEOS_LIBRARY_PATH := $(CURDIR)/.theos/sdk

# Runtime components only (safe to load into SpringBoard and apps). prefs-ui and
# app-picker/prefs need Preferences.framework: compile them into your preference bundle instead.
DL_DIRS = devlib/jb-paths devlib/prefs-manager devlib/darwin-events devlib/custom-actions \
	devlib/overlay-window devlib/hw-buttons devlib/gesture-kit devlib/app-picker

FRAMEWORK_NAME = __NAME__
__NAME___FILES = __NAME__.m $(foreach d,$(DL_DIRS),$(wildcard $(d)/*.m) $(wildcard $(d)/*.x))
__NAME___PUBLIC_HEADERS = __NAME__.h $(foreach d,$(DL_DIRS),$(wildcard $(d)/*.h))
__NAME___INSTALL_PATH = /Library/Frameworks
__NAME___CFLAGS = -fobjc-arc $(foreach d,$(DL_DIRS),-I$(d))
__NAME___FRAMEWORKS = UIKit AVFoundation QuartzCore
# hw-buttons / gesture-kit contain Logos %group hooks (installed only when their Install
# function is called): generate MobileSubstrate calls and link CydiaSubstrate (ElleKit provides it).
__NAME___LOGOSFLAGS = -c generator=MobileSubstrate

include $(THEOS_MAKE_PATH)/framework.mk
