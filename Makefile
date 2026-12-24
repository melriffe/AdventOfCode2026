GST ?= gst
LIB_FILES := $(sort $(wildcard lib/*.st))
TEST_FILES := $(sort $(wildcard test/*.st))

.PHONY: test
test:
	$(GST) -q bin/bootstrap.st $(LIB_FILES) $(TEST_FILES) bin/run-tests.st
