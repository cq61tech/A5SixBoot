export ARCHS = armv7
export TARGET = iphone:clang:12.4:8.0
export GO_EASY_ON_ME = 1
export THEOS_PLATFORM_DEB_COMPRESSION_TYPE = gzip

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = A5SixBoot
A5SixBoot_FILES = $(wildcard src/app/*.m)
A5SixBoot_FRAMEWORKS = UIKit CoreGraphics QuartzCore
A5SixBoot_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Werror=unguarded-availability

TOOL_NAME = a5sixhelper
a5sixhelper_FILES = $(wildcard src/helper/*.c)
a5sixhelper_LDFLAGS = -lz
a5sixhelper_INSTALL_PATH = /usr/libexec/a5sixboot

include $(THEOS_MAKE_PATH)/application.mk
include $(THEOS_MAKE_PATH)/tool.mk
