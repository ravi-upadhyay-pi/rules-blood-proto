"""Pure Starlark unit tests for `//starlark:proto.bzl`, run during package loading."""

load(
    "//starlark:proto.bzl",
    "DESCRIPTOR_PROTO",
    "collect_transitive_schemas",
    "default_package_name",
    "generate_protos_args",
    "generated_sources_target_name",
    "validate_import_path",
    "validate_transitive_schemas",
)

def check_starlark_core():
    """Executes all pure Starlark helper assertions."""
    _assert_eq(default_package_name("user_proto"), "user_proto", "default_pkg_fallback")
    _assert_eq(default_package_name("user_proto", None), "user_proto", "default_pkg_none")
    _assert_eq(default_package_name("user_proto", ""), "user_proto", "default_pkg_empty")
    _assert_eq(default_package_name("user_proto", "custom_pkg"), "custom_pkg", "default_pkg_override")
    _assert_eq(generated_sources_target_name("user_proto"), "user_proto_sources", "generated_sources_name")
    _assert_eq(collect_transitive_schemas([]), [], "collect_transitive_schemas_empty")
    ordered = collect_transitive_schemas([
        {"z.proto": "f_z", "a.proto": "f_a1"},
        {"m.proto": "f_m", "a.proto": "f_a2"},
    ])
    _assert_eq(
        ordered,
        [("a.proto", "f_a2"), ("m.proto", "f_m"), ("z.proto", "f_z")],
        "collect_transitive_schemas_override_and_sort",
    )
    _assert_eq(validate_transitive_schemas(ordered), None, "validate_transitive_schemas_valid")
    _assert_eq(validate_transitive_schemas([(DESCRIPTOR_PROTO, "f_d"), ("a.proto", "f_a")]), None, "validate_transitive_schemas_with_descriptor")
    _assert_true(validate_transitive_schemas([]) != None, "validate_transitive_schemas_rejects_empty")
    _assert_true(validate_transitive_schemas([(DESCRIPTOR_PROTO, "f_d")]) != None, "validate_transitive_schemas_rejects_descriptor_only")
    for bad in ("", "/abs.proto", "dir/", "../x.proto", "a/../b.proto", "a//b.proto", "./a.proto", "a/./b.proto", "a\\b.proto", "C:a.proto", "a\tb.proto", "a\nb.proto"):
        _assert_true(validate_import_path(bad) != None, "reject_import_path_{}".format(repr(bad)))
        _assert_true(validate_transitive_schemas([(bad, "f_bad")]) != None, "reject_schema_import_path_{}".format(repr(bad)))
    _assert_eq(
        generate_protos_args("tool", "bproto", "schemas.tsv", "out"),
        ["tool", "bproto", "schemas.tsv", "out"],
        "generate_protos_args",
    )

def _assert_eq(got, want, label):
    if got != want:
        fail("{}: got {}, want {}".format(label, repr(got), repr(want)))

def _assert_true(cond, label):
    if not cond:
        fail("{}: expected True".format(label))
