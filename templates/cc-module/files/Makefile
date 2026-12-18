TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME ?= rootless
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

DL_INCLUDES = -Idevlib/jb-paths -Idevlib/prefs-manager -Idevlib/darwin-events
DL_OBJC_CLASSES = DLPreferences DLDarwinToken
DL_RENAME = $(foreach c,$(DL_OBJC_CLASSES),-D$(c)=__NAME__$(c))

# Control Center module bundle (loaded into SpringBoard by CCSupport from
# <jbroot>/Library/ControlCenter/Bundles). Based on Theos NIC iphone/control_center_module-11up.
BUNDLE_NAME = __NAME__
__NAME___BUNDLE_EXTENSION = bundle
__NAME___FILES = __NAME__.m $(wildcard devlib/prefs-manager/*.m) $(wildcard devlib/darwin-events/*.m)
__NAME___CFLAGS = -fobjc-arc $(DL_INCLUDES) $(DL_RENAME)
__NAME___FRAMEWORKS = UIKit
__NAME___PRIVATE_FRAMEWORKS = ControlCenterUIKit
__NAME___INSTALL_PATH = /Library/ControlCenter/Bundles/

include $(THEOS_MAKE_PATH)/bundle.mk
