"""Build-system-agnostic helpers for `blood_proto_library` rules."""

DESCRIPTOR_PROTO = "google/protobuf/descriptor.proto"

def default_package_name(name, package_name = None):
    """Returns `package_name` when set, otherwise `name`."""
    return package_name or name

def generated_sources_target_name(name):
    """Returns the companion generated-sources target name for `name`."""
    return name + "_sources"

def collect_transitive_schemas(source_maps):
    """Merges `{import_path: file}` dicts in order and returns sorted `(import_path, file)` pairs."""
    files = {}
    for sources in source_maps:
        files.update(sources)
    return [(import_path, files[import_path]) for import_path in sorted(files.keys())]

def validate_import_path(import_path):
    """Returns an error string when `import_path` is empty, absolute, drive-prefixed, contains `\\` or control chars, or has invalid segments."""
    if type(import_path) != "string" or not import_path:
        return "invalid import path `{}`: must be a non-empty string".format(import_path)
    if import_path.startswith("/") or import_path.endswith("/"):
        return "invalid import path `{}`: must not start or end with `/`".format(import_path)
    if "\\" in import_path:
        return "invalid import path `{}`: must not contain `\\`".format(import_path)
    first = import_path[0]
    if len(import_path) >= 2 and import_path[1] == ":" and (("a" <= first and first <= "z") or ("A" <= first and first <= "Z")):
        return "invalid import path `{}`: must not have a drive prefix".format(import_path)
    for index in range(len(import_path)):
        ch = import_path[index]
        if ch < " " or ch == "\x7f":
            return "invalid import path {}: must not contain control characters".format(repr(import_path))
    for segment in import_path.split("/"):
        if segment in ("", ".", ".."):
            return "invalid import path `{}`: contains invalid segment `{}`".format(import_path, segment)
    return None

def validate_transitive_schemas(ordered):
    """Validates every `(import_path, file)` entry and requires at least one generatable `.proto` file."""
    has_generatable = False
    for import_path, _ in ordered:
        error = validate_import_path(import_path)
        if error:
            return error
        if import_path != DESCRIPTOR_PROTO:
            has_generatable = True
    if not has_generatable:
        return "no `.proto` files to generate (empty or `{}` only)".format(DESCRIPTOR_PROTO)
    return None

def generate_protos_args(generate_protos, bproto, schemas, out_dir):
    """Builds the positional argument list for `tools/generate_protos.blood`."""
    return [generate_protos, bproto, schemas, out_dir]
