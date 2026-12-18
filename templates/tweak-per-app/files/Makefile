TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME ?= rootless

include $(THEOS)/makefiles/common.mk

# devlib components (copied by tools/new_project.py into ./devlib/<id>/)
DL_INCLUDES = -Idevlib/safe-mode -Idevlib/jb-paths -Idevlib/prefs-manager -Idevlib/prefs-ui -Idevlib/app-picker -Idevlib/app-picker/prefs
# Per-project class prefix: several devlib-based tweaks can live in one app process.
DL_OBJC_CLASSES = DLPreferences DLPrefsListController DLAppProfileStore DLAppProfileListController
DL_RENAME = $(foreach c,$(DL_OBJC_CLASSES),-D$(c)=__NAME__$(c))

# --- the tweak: injected into every UIKit process (Filter com.apple.UIKit), bails out early
#     unless the process is an .app that the user selected ---
TWEAK_NAME = __NAME__
__NAME___FILES = Tweak.x $(wildcard devlib/prefs-manager/*.m) devlib/app-picker/DLAppProfiles.m devlib/safe-mode/DLSafeMode.m
__NAME___CFLAGS = -fobjc-arc $(DL_INCLUDES) $(DL_RENAME)
__NAME___FRAMEWORKS = UIKit QuartzCore

# --- the preference bundle. AltList is NOT linked (not shipped with Theos): it is dlopen()ed at
#     runtime (devlib/app-picker/prefs/DLAltListSupport.m) and declared in control:
#     Depends: com.opa334.altlist ---
BUNDLE_NAME = __NAME__Prefs
__NAME__Prefs_FILES = $(wildcard prefs/*.m) devlib/prefs-ui/DLPrefsListController.m devlib/prefs-ui/DLRespring.m \
	$(wildcard devlib/prefs-manager/*.m) devlib/app-picker/DLAppProfiles.m $(wildcard devlib/app-picker/prefs/*.m)
__NAME__Prefs_RESOURCE_DIRS = prefs/Resources
__NAME__Prefs_INSTALL_PATH = /Library/PreferenceBundles
__NAME__Prefs_CFLAGS = -fobjc-arc $(DL_INCLUDES) $(DL_RENAME)
__NAME__Prefs_FRAMEWORKS = UIKit
__NAME__Prefs_PRIVATE_FRAMEWORKS = Preferences

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/bundle.mk
