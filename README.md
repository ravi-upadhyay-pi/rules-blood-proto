# rules-blood-proto

A Weldlang rule that turns `.proto` files into Blood code during the build, so no generated files are checked in.

## Setup

Add this repository, [`rules-blood`](https://github.com/ravi-upadhyay-pi/rules-blood), and [`rules-proto`](https://github.com/ravi-upadhyay-pi/rules-proto) as dependencies in your root `BUILD`:

```text
git_dep(
    name: "rules_blood",
    url: "https://github.com/ravi-upadhyay-pi/rules-blood.git",
    branch: "native-weld",
)

git_dep(
    name: "rules_blood_proto",
    url: "https://github.com/ravi-upadhyay-pi/rules-blood-proto.git",
    branch: "native-weld",
)

git_dep(
    name: "rules_proto",
    url: "https://github.com/ravi-upadhyay-pi/rules-proto.git",
    branch: "native-weld",
)
```

The dependency names must match those shown here. Clang 16 or newer is the only tool you need to install; everything else is downloaded when it is first needed.

## `blood_proto_library`

```text
# api/BUILD
load("@rules_blood//rules:defs.weld", blood)
load("@rules_blood_proto//rules:defs.weld", blood_proto)
load("@rules_proto//rules:defs.weld", proto)

proto.proto_library(
    name: "user_proto",
    srcs: ["user.proto"],
)

blood_proto.blood_proto_library(
    name: "user_blood_proto",
    proto: ":user_proto",
)

blood.blood_binary(
    name: "server",
    srcs: ["server.blood"],
    deps: [
        ":user_blood_proto",
        "@rules_blood//pkgs:proto",
    ],
)
```

Each message becomes a struct with `encode` and `decode`. The `package` line in the `.proto` file becomes the Blood namespace, so message `User` in `package api.v1` is `api.v1.User`.

| Attribute | Meaning |
|---|---|
| `proto` | A `proto_library`, or any target that provides `ProtoInfo` from `rules-proto`. Code is generated for its files and everything they import. |
| `package_name` | Name of the generated Blood package. Defaults to `name`. |
| `visibility` | Targets that may depend on the library. |

- Two `blood_proto_library` targets that share an imported `.proto` file cannot be linked into the same binary. Put both under one `proto_library` without `srcs` or `named_srcs`, and generate from that instead.
- Only `proto3` files are supported. Custom option definitions (`extend google.protobuf.*Options`) are ignored, because they do not affect encoding.
- Services produce method descriptions, but no gRPC clients or servers.

## Layout

- `rules/` — Weldlang helper `blood_proto_library` and rule `generated_sources` invoking `//tools:generate_protos`.
- `tools/` — Blood helper that reads `ProtoSourceSet` JSON, stages `.proto` files, and invokes `bproto`.

## Development

```sh
weld build //...
weld test //...
```
