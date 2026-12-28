TARGET := iphone:clang:latest:15.0
ARCHS := arm64 arm64e
THEOS_PACKAGE_SCHEME := rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := iPad9TapWake
iPad9TapWake_FILES := Tweak.xm
iPad9TapWake_CFLAGS := -fobjc-arc -Wall -Wextra
iPad9TapWake_FRAMEWORKS := Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
