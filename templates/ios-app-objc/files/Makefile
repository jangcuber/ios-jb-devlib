# __NAME__ — UIKit (Objective-C) app, Theos, rootless .deb
# Based on Theos NIC template iphone/application_modern (CC0).
TARGET := iphone:clang:16.5:15.0
ARCHS = arm64
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = __NAME__

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = __NAME__

__NAME___FILES = main.m __NAME__AppDelegate.m __NAME__RootViewController.m \
	devlib/error-handling/DLErrorHandling.m
__NAME___FRAMEWORKS = UIKit CoreGraphics
__NAME___CFLAGS = -fobjc-arc -Idevlib/error-handling
# Entitlements are optional for a plain app. Uncomment to sign with custom entitlements
# (ldid -S is run by Theos with this file):
# __NAME___CODESIGN_FLAGS = -S__NAME__.entitlements

include $(THEOS_MAKE_PATH)/application.mk

# Add DEBIAN/postinst + prerm that run uicache (Theos does not do this for apps).
internal-stage::
	$(ECHO_NOTHING)mkdir -p "$(THEOS_STAGING_DIR)/DEBIAN"$(ECHO_END)
	$(ECHO_NOTHING)for s in postinst prerm; do \
		sed 's|@PREFIX@|$(THEOS_PACKAGE_INSTALL_PREFIX)|g' packaging/$$s.sh > "$(THEOS_STAGING_DIR)/DEBIAN/$$s"; \
		chmod 0755 "$(THEOS_STAGING_DIR)/DEBIAN/$$s"; \
	done$(ECHO_END)
