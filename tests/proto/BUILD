load("@rules_blood//rules:defs.weld", blood)
load("@rules_proto//rules:defs.weld", proto)
load("//rules:defs.weld", blood_proto)

proto.proto_library(
    name: "descriptor_proto",
    named_srcs: { "google/protobuf/descriptor.proto": "descriptor.proto" },
)

proto.proto_library(
    name: "options_proto",
    srcs: ["options.proto"],
    deps: [":descriptor_proto"],
)

proto.proto_library(
    name: "directory_proto",
    srcs: [
        "directory.proto",
        "person.proto",
    ],
    deps: [":options_proto"],
)

blood_proto.blood_proto_library(
    name: "directory_blood_proto",
    proto: ":directory_proto",
)

blood.blood_test(
    name: "directory_test",
    srcs: ["directory_tests.blood"],
    deps: [
        ":directory_blood_proto",
        "@rules_blood//pkgs:proto",
    ],
)
