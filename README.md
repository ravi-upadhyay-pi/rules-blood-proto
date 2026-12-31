# rules-blood-proto

A Weld rule that turns `.proto` files into Blood code during the build, so no generated files are checked in.

## Setup

Add this repository, [`rules-blood`](https://github.com/ravi-upadhyay-pi/rules-blood), and [`rules-proto`](https://github.com/ravi-upadhyay-pi/rules-proto) as dependencies in your root `WELD`:

```python
git_dep(
    name = "rules_blood",
    url = "https://github.com/ravi-upadhyay-pi/rules-blood.git",
    rev = "<commit>",
)

git_dep(
    name = "rules_blood_proto",
    url = "https://github.com/ravi-upadhyay-pi/rules-blood-proto.git",
    rev = "<commit>",
)

git_dep(
    name = "rules_proto",
    url = "https://github.com/ravi-upadhyay-pi/rules-proto.git",
    rev = "<commit>",
)
```

For `rules_blood` and `rules_proto`, use the commits in this repository's `WELD`, or newer ones. The dependency names must match those shown here.

Clang 16 or newer is the only tool you need to install. Everything else is downloaded when it is first needed.

## `blood_proto_library`

```starlark
# api/BUILD
load("@rules_blood//rules:defs.bzl", "blood_binary")
load("@rules_blood_proto//rules:defs.bzl", "blood_proto_library")
load("@rules_proto//rules:defs.bzl", "proto_library")

proto_library(
    name = "user_proto",
    srcs = ["user.proto"],
)

blood_proto_library(
    name = "user_blood_proto",
    proto = ":user_proto",
)

blood_binary(
    name = "server",
    srcs = ["server.blood"],
    deps = [
        ":user_blood_proto",
        "@rules_blood//pkgs:proto",
    ],
)
```

Each message becomes a struct with `encode` and `decode`. The `package` line in the `.proto` file becomes the Blood namespace, so message `User` in `package api.v1` is `api.v1.User`.

| Attribute | Meaning |
|---|---|
| `proto` | A `proto_library`, or any target that provides `ProtoInfo` from `rules-proto`. Code is generated for its files and everything they import. |
| `package_name` | Name of the generated Blood package. Defaults to the target name. |
| `visibility` | Targets that may depend on the library. |

- Two `blood_proto_library` targets that share an imported `.proto` file cannot be linked into the same binary. Put both under one `proto_library` without `srcs`, and generate from that instead.
- Only `proto3` files are supported. Custom option definitions (`extend google.protobuf.*Options`) are ignored, because they do not affect encoding.
- Services produce method descriptions, but no gRPC clients or servers.

## Layout

- `starlark/` — build-system-agnostic pure Starlark helpers (target naming, deterministic schema ordering, and `generate_protos` arg builders).
- `rules/` — thin Weld adapter exposing `blood_proto_library` and invoking `//tools:generate_protos`.
- `tools/` — Blood helper that stages `.proto` files and invokes `bproto`.

## Development

```sh
weld build //...
weld test //...
```
