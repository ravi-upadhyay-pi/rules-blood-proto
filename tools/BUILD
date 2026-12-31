load("@rules_blood//rules:defs.bzl", "blood_binary", "blood_lint", "blood_test")

_CAPS = [
    "Env",
    "Fs",
    "Process",
    "Stdio",
]

blood_binary(
    name = "generate_protos",
    srcs = ["generate_protos.blood"],
    caps = _CAPS,
    release = True,
    visibility = ["PUBLIC"],
)

blood_test(
    name = "generate_protos_unit_test",
    package_name = "generate_protos",
    srcs = [
        "generate_protos.blood",
        "generate_protos_tests.blood",
    ],
    deps = ["@rules_blood//pkgs:verify"],
)

blood_lint(
    name = "generate_protos_lint",
    caps = _CAPS,
    dead = True,
    entries = ["generate_protos.main"],
    package_name = "generate_protos",
    srcs = ["generate_protos.blood"],
)
