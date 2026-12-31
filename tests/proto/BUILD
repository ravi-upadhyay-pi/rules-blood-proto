load("@rules_blood//rules:defs.bzl", "blood_test")
load("@rules_proto//rules:defs.bzl", "proto_library")
load("//rules:defs.bzl", "blood_proto_library")

proto_library(
    name = "descriptor_proto",
    srcs = {"google/protobuf/descriptor.proto": "descriptor.proto"},
)

proto_library(
    name = "options_proto",
    srcs = ["options.proto"],
    deps = [":descriptor_proto"],
)

proto_library(
    name = "directory_proto",
    srcs = [
        "directory.proto",
        "person.proto",
    ],
    deps = [":options_proto"],
)

blood_proto_library(
    name = "directory_blood_proto",
    proto = ":directory_proto",
)

blood_test(
    name = "directory_test",
    srcs = ["directory_tests.blood"],
    deps = [
        ":directory_blood_proto",
        "@rules_blood//pkgs:proto",
    ],
)
