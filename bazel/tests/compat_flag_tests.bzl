# Protocol Buffers - Google's data interchange format
# Copyright 2026 Google LLC
#
# Use of this source code is governed by a BSD-style
# license that can be found in the LICENSE file or at
# https://developers.google.com/open-source/licenses/bsd
"""Tests for `compat_flag.bzl`."""

load("@bazel_skylib//rules:common_settings.bzl", "BuildSettingInfo")
load("@rules_testing//lib:analysis_test.bzl", "analysis_test", "test_suite")
load("@rules_testing//lib:util.bzl", "util")
load("//bazel/private:compat_flag.bzl", "compat_string_list_flag")

def compat_flag_test_suite(name):
    test_suite(
        name = name,
        tests = [_test_deprecated_string_list_flag],
    )

# Verifies that a deprecated flag still forwards an explicitly set value.
def _test_deprecated_string_list_flag(name):
    util.helper_target(
        compat_string_list_flag,
        name = name + "_flag",
        build_setting_default = [".pb.h"],
        deprecation = "Test flag is deprecated.",
    )
    analysis_test(
        name = name,
        target = name + "_flag",
        config_settings = {
            str(Label("//bazel/tests:" + name + "_flag")): [".pb.h", ".pb.h.meta"],
        },
        impl = _test_deprecated_string_list_flag_impl,
    )

def _test_deprecated_string_list_flag_impl(env, target):
    env.expect.that_collection(target[BuildSettingInfo].value).contains_exactly([".pb.h", ".pb.h.meta"]).in_order()
