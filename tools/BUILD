load("@rules_blood//rules:defs.weld", blood)

const CAPS = [
    "Env",
    "Fs",
    "Process",
    "Stdio",
]

blood.blood_binary(
    name: "generate_protos",
    srcs: ["generate_protos.blood"],
    caps: CAPS,
    release: true,
    visibility: ["PUBLIC"],
)

blood.blood_test(
    name: "generate_protos_unit_test",
    package_name: "generate_protos",
    srcs: [
        "generate_protos.blood",
        "generate_protos_tests.blood",
    ],
    deps: ["@rules_blood//pkgs:verify"],
)

blood.blood_lint(
    name: "generate_protos_lint",
    caps: CAPS,
    dead: true,
    entries: ["generate_protos.main"],
    package_name: "generate_protos",
    srcs: ["generate_protos.blood"],
)
