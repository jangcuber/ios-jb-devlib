TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME ?= rootless
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

# devlib components (copied by tools/new_project.py into ./devlib/<id>/)
DL_DIRS = devlib/jb-paths devlib/prefs-manager
DL_INCLUDES = $(foreach d,$(DL_DIRS) devlib/prefs-ui devlib/safe-mode,-I$(d))
# devlib ObjC classes are compiled into every binary that uses them. Prefix them per project so
# two tweaks built from devlib (possibly different versions) never collide in one process.
DL_OBJC_CLASSES = DLPreferences DLPrefsListController
DL_RENAME = $(foreach c,$(DL_OBJC_CLASSES),-D$(c)=__NAME__$(c))

# --- the tweak (runs in SpringBoard) ---
TWEAK_NAME = __NAME__
__NAME___FILES = Tweak.x $(foreach d,$(DL_DIRS),$(wildcard $(d)/*.m)) devlib/safe-mode/DLSafeMode.m
__NAME___CFLAGS = -fobjc-arc $(DL_INCLUDES) $(DL_RENAME)
__NAME___FRAMEWORKS = UIKit

# --- the preference bundle (runs in Preferences.app) ---
BUNDLE_NAME = __NAME__Prefs
__NAME__Prefs_FILES = prefs/__NAME__RootListController.m devlib/prefs-ui/DLPrefsListController.m devlib/prefs-ui/DLRespring.m $(wildcard devlib/prefs-manager/*.m)
__NAME__Prefs_RESOURCE_DIRS = prefs/Resources
__NAME__Prefs_INSTALL_PATH = /Library/PreferenceBundles
__NAME__Prefs_CFLAGS = -fobjc-arc $(DL_INCLUDES) $(DL_RENAME)
__NAME__Prefs_FRAMEWORKS = UIKit
__NAME__Prefs_PRIVATE_FRAMEWORKS = Preferences

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/bundle.mk
