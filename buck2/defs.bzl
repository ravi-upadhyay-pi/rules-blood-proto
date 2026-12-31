"""Buck2 macro for generating Blood packages from `.proto` files."""

load("@rules_blood//buck2:defs.bzl", "blood_library")
load("@rules_proto//buck2:defs.bzl", "ProtoInfo")
load(
    "//starlark:proto.bzl",
    "collect_transitive_schemas",
    "default_package_name",
    "generate_protos_args",
    "generated_sources_target_name",
    "validate_transitive_schemas",
)

def blood_proto_library(name, proto, package_name = None, visibility = []):
    """Generates message codecs for a `proto_library` and everything it imports, as one `blood_library`.
    All those files go into the Blood package `package_name`, which defaults to `name`.
    """
    sources_name = generated_sources_target_name(name)
    _generated_sources(
        name = sources_name,
        proto = proto,
    )
    blood_library(
        name = name,
        package_name = default_package_name(name, package_name),
        srcs = [":" + sources_name],
        deps = ["@rules_blood//pkgs:proto"],
        visibility = visibility,
    )

def _generated_sources_impl(ctx: AnalysisContext) -> list[Provider]:
    proto = ctx.attrs.proto[ProtoInfo]
    ordered = collect_transitive_schemas(proto.transitive_sources.traverse())
    error = validate_transitive_schemas(ordered)
    if error:
        fail("{}: {}".format(ctx.label.raw_target(), error))
    schemas = ctx.actions.write(
        "schemas.tsv",
        [cmd_args(file, "\t", import_path, delimiter = "") for import_path, file in ordered],
        with_inputs = True,
    )
    out = ctx.actions.declare_output("generated", dir = True)
    ctx.actions.run(
        cmd_args(
            generate_protos_args(
                ctx.attrs._generate_protos[RunInfo],
                ctx.attrs._bproto[RunInfo],
                schemas,
                out.as_output(),
            ),
            # Building the descriptor set makes `rules_proto` reject invalid files, and different files with one import path.
            hidden = proto.descriptor_set,
        ),
        category = "blood_generate_protos",
    )
    return [DefaultInfo(default_output = out)]

_generated_sources = rule(
    impl = _generated_sources_impl,
    attrs = {
        "proto": attrs.dep(providers = [ProtoInfo]),
        "_bproto": attrs.exec_dep(providers = [RunInfo], default = "@rules_blood//pkgs:bproto"),
        "_generate_protos": attrs.exec_dep(providers = [RunInfo], default = "//tools:generate_protos"),
    },
)
