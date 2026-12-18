# __NAME__ — SwiftUI app for iPadOS (multi-window, sidebar, shortcuts, pointer), Theos, rootless .deb
# Based on Theos NIC template iphone/application_swiftui (CC0).
#
# SDK note: Swift code must be compiled against an SDK whose .swiftinterface files match
# the compiler. With Xcode 27's Swift 6.x, theos/sdks/iPhoneOS16.5.sdk FAILS
# ("this SDK is not supported by the compiler"), so we use `latest`, which Theos resolves to
# Xcode's own iPhoneOS SDK. The deployment target (16.0: NavigationSplitView, openWindow) still controls the minimum iOS.
TARGET := iphone:clang:latest:16.0
ARCHS = arm64
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = __NAME__

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = __NAME__

__NAME___FILES = $(wildcard Sources/*.swift) \
	devlib/error-handling/DLResult.swift devlib/error-handling/DLResult+ObjC.swift \
	devlib/error-handling/DLErrorHandling.m
__NAME___CFLAGS = -fobjc-arc -Idevlib/error-handling
# ObjC -> Swift bridge (Theos default name is <APPLICATION_NAME>-Bridging-Header.h)
__NAME___SWIFT_BRIDGING_HEADER = __NAME__-Bridging-Header.h
__NAME___FRAMEWORKS = UIKit SwiftUI

include $(THEOS_MAKE_PATH)/application.mk

# Add DEBIAN/postinst + prerm that run uicache (Theos does not do this for apps).
internal-stage::
	$(ECHO_NOTHING)mkdir -p "$(THEOS_STAGING_DIR)/DEBIAN"$(ECHO_END)
	$(ECHO_NOTHING)for s in postinst prerm; do \
		sed 's|@PREFIX@|$(THEOS_PACKAGE_INSTALL_PREFIX)|g' packaging/$$s.sh > "$(THEOS_STAGING_DIR)/DEBIAN/$$s"; \
		chmod 0755 "$(THEOS_STAGING_DIR)/DEBIAN/$$s"; \
	done$(ECHO_END)
