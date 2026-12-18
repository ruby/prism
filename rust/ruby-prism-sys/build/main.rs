#[cfg(feature = "vendored")]
mod vendored;

use std::path::{Path, PathBuf};

fn main() {
    let clang_args = ruby_prism_cflags();

    #[cfg(feature = "vendored")]
    let clang_args = vendored::build(clang_args).expect("failed to build Prism from source");

    let ruby_build_path = prism_lib_path();
    let ruby_include_path = prism_include_path();
    emit_rerun_hints(&ruby_include_path);

    // Tell cargo/rustc that we want to link against `libprism.a`.
    println!("cargo:rustc-link-lib=static=prism");

    // Add `[root]/build/` to the search paths, so it can find `libprism.a`.
    println!("cargo:rustc-link-search=native={}", ruby_build_path.to_str().unwrap());

    #[cfg(not(feature = "buildtime_bindgen"))]
    let _ = clang_args;

    #[cfg(feature = "buildtime_bindgen")]
    {
        // This is where the magic happens.
        let bindings = generate_bindings(&ruby_include_path, &clang_args, true);

        // Write the bindings to file.
        write_bindings(&bindings);

        // The pregenerated copy omits layout tests, which hardcode the host
        // target's sizes and would break other pointer widths (e.g. wasm32).
        if let Some(path) = std::env::var_os("PRISM_GENERATE_BINDINGS") {
            generate_bindings(&ruby_include_path, &clang_args, false)
                .write_to_file(&path)
                .expect("Couldn't write pregenerated bindings!");
        }
    }
}

fn emit_rerun_hints(ruby_include_path: &Path) {
    println!("cargo:rerun-if-env-changed=RUBY_PRISM_CFLAGS");
    println!("cargo:rerun-if-env-changed=PRISM_GENERATE_BINDINGS");
    println!("cargo:rerun-if-env-changed=PRISM_INCLUDE_DIR");
    println!("cargo:rerun-if-env-changed=PRISM_LIB_DIR");
    println!("cargo:rerun-if-changed={}", ruby_include_path.display());

    if let Some(project_root) = ruby_include_path.parent() {
        let src_path = project_root.join("src");
        if src_path.exists() {
            println!("cargo:rerun-if-changed={}", src_path.display());
        }
    }
}

fn ruby_prism_cflags() -> Vec<String> {
    let Ok(cflags) = std::env::var("RUBY_PRISM_CFLAGS") else {
        return Vec::new();
    };

    shlex::split(&cflags).expect("RUBY_PRISM_CFLAGS contains invalid shell quoting")
}

/// Gets the path to project files (`libprism*`) at `[root]/build/`.
///
fn prism_lib_path() -> PathBuf {
    if let Ok(lib_dir) = std::env::var("PRISM_LIB_DIR") {
        return PathBuf::from(lib_dir);
    }

    cargo_manifest_path().join("../../build/").canonicalize().unwrap()
}

/// Gets the path to the header files that `bindgen` needs for doing code
/// generation.
///
fn prism_include_path() -> PathBuf {
    if let Ok(include_dir) = std::env::var("PRISM_INCLUDE_DIR") {
        return PathBuf::from(include_dir);
    }

    cargo_manifest_path().join("../../include/").canonicalize().unwrap()
}

fn cargo_manifest_path() -> PathBuf {
    PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").unwrap())
}

#[cfg(feature = "buildtime_bindgen")]
#[derive(Debug)]
struct Callbacks;

#[cfg(feature = "buildtime_bindgen")]
impl bindgen::callbacks::ParseCallbacks for Callbacks {
    /// Accept a string that is a comment on a node. Replace any internal code
    /// examples that are indented by 4 spaces with a fenced code block.
    fn process_comment(&self, comment: &str) -> Option<String> {
        let mut result = String::new();

        let mut in_code_block = false;
        let mut previous_blank = false;

        for line in comment.lines() {
            if in_code_block {
                if line.starts_with("    ") {
                    result.push_str(line.strip_prefix("    ").unwrap());
                } else {
                    in_code_block = false;
                    previous_blank = line.trim().is_empty();
                    result.push_str("```\n");
                    result.push_str(line);
                }
            } else if line.starts_with("    ") && previous_blank {
                in_code_block = true;
                result.push_str("``` ruby\n");
                result.push_str(line.strip_prefix("    ").unwrap());
            } else {
                previous_blank = line.trim().is_empty();
                result.push_str(line);
            }

            result.push('\n');
        }

        if in_code_block {
            result.push_str("```\n");
        }

        Some(result)
    }
}

/// Uses `bindgen` to generate bindings to the C API. Update this to allow new
/// types/functions/etc to be generated (it's allowlisted to only expose
/// functions that'd make sense for public consumption).
///
/// This method only generates code in memory here--it doesn't write it to file.
///
#[cfg(feature = "buildtime_bindgen")]
fn generate_bindings(ruby_include_path: &Path, clang_args: &[String], layout_tests: bool) -> bindgen::Bindings {
    bindgen::Builder::default()
        .derive_default(true)
        .formatter(bindgen::Formatter::Prettyplease)
        .generate_block(true)
        .generate_comments(true)
        .header(ruby_include_path.join("prism.h").to_str().unwrap())
        .clang_arg(format!("-I{}", ruby_include_path.to_str().unwrap()))
        .clang_arg("-fparse-all-comments")
        .clang_args(clang_args)
        .impl_debug(true)
        .layout_tests(layout_tests)
        .merge_extern_blocks(true)
        .parse_callbacks(Box::new(bindgen::CargoCallbacks::new()))
        .parse_callbacks(Box::new(Callbacks))
        .prepend_enum_name(false)
        .size_t_is_usize(true)
        .sort_semantically(true)
        // Structs
        .allowlist_type("pm_comment_t")
        .allowlist_type("pm_constant_t")
        .allowlist_type("pm_diagnostic_t")
        .allowlist_type("pm_error_level_t")
        .allowlist_type("pm_line_column_t")
        .allowlist_type("pm_line_offset_list_t")
        .allowlist_type("pm_location_t")
        .allowlist_type("pm_magic_comment_t")
        .allowlist_type("pm_node_t")
        .allowlist_type("pm_node_type")
        .allowlist_type("pm_options_t")
        .allowlist_type("pm_options_scope_t")
        .allowlist_type("pm_string_query_t")
        .allowlist_type("pm_string_t")
        .allowlist_type("pm_warning_level_t")
        .allowlist_type(r"^pm_\w+_node_t")
        .allowlist_type(r"^pm_\w+_flags")
        // Enums
        .rustified_non_exhaustive_enum("pm_comment_type_t")
        .rustified_non_exhaustive_enum("pm_error_level_t")
        .rustified_non_exhaustive_enum(r"pm_\w+_flags")
        .rustified_non_exhaustive_enum("pm_node_type")
        .rustified_non_exhaustive_enum("pm_warning_level_t")
        // Functions
        .allowlist_function("pm_arena_free")
        .allowlist_function("pm_arena_new")
        .allowlist_function("pm_comment_location")
        .allowlist_function("pm_comment_next")
        .allowlist_function("pm_comment_type")
        .allowlist_function("pm_constant_length")
        .allowlist_function("pm_constant_start")
        .allowlist_function("pm_diagnostic_error_level")
        .allowlist_function("pm_diagnostic_location")
        .allowlist_function("pm_diagnostic_message")
        .allowlist_function("pm_diagnostic_next")
        .allowlist_function("pm_diagnostic_type")
        .allowlist_function("pm_diagnostic_warning_level")
        .allowlist_function("pm_line_offset_list_line_column")
        .allowlist_function("pm_magic_comment_key")
        .allowlist_function("pm_magic_comment_next")
        .allowlist_function("pm_magic_comment_value")
        .allowlist_function("pm_node_comment")
        .allowlist_function("pm_node_comments_size")
        .allowlist_function("pm_node_list_append")
        .allowlist_function("pm_options_attach_comments_set")
        .allowlist_function("pm_options_command_line_set")
        .allowlist_function("pm_options_encoding_locked_set")
        .allowlist_function("pm_options_encoding_set")
        .allowlist_function("pm_options_filepath_set")
        .allowlist_function("pm_options_filepath_encoding_set")
        .allowlist_function("pm_options_free")
        .allowlist_function("pm_options_frozen_string_literal_set")
        .allowlist_function("pm_options_line_set")
        .allowlist_function("pm_options_main_script_set")
        .allowlist_function("pm_options_new")
        .allowlist_function("pm_options_partial_script_set")
        .allowlist_function("pm_options_scope_forwarding_set")
        .allowlist_function("pm_options_scope_init")
        .allowlist_function("pm_options_scope_local_mut")
        .allowlist_function("pm_options_scope_mut")
        .allowlist_function("pm_options_scopes_init")
        .allowlist_function("pm_options_version_set")
        .allowlist_function("pm_parse")
        .allowlist_function("pm_parser_comments_first")
        .allowlist_function("pm_parser_comments_size")
        .allowlist_function("pm_parser_constant")
        .allowlist_function("pm_parser_constant_at")
        .allowlist_function("pm_parser_constant_insert")
        .allowlist_function("pm_parser_constants_size")
        .allowlist_function("pm_parser_data_loc")
        .allowlist_function("pm_parser_errors_first")
        .allowlist_function("pm_parser_errors_size")
        .allowlist_function("pm_parser_free")
        .allowlist_function("pm_parser_frozen_string_literal")
        .allowlist_function("pm_parser_line_offsets")
        .allowlist_function("pm_parser_magic_comments_first")
        .allowlist_function("pm_parser_magic_comments_size")
        .allowlist_function("pm_parser_new")
        .allowlist_function("pm_parser_start")
        .allowlist_function("pm_parser_start_line")
        .allowlist_function("pm_parser_warnings_first")
        .allowlist_function("pm_parser_warnings_size")
        .allowlist_function("pm_size_to_native")
        .allowlist_function("pm_string_init")
        .allowlist_function("pm_string_length")
        .allowlist_function("pm_string_query_constant")
        .allowlist_function("pm_string_query_keyword")
        .allowlist_function("pm_string_query_local")
        .allowlist_function("pm_string_query_method_name")
        .allowlist_function("pm_string_source")
        .allowlist_function("pm_version")
        // Vars
        .allowlist_var(r"^pm_encoding\S+")
        .allowlist_var(r"^PM_OPTIONS_COMMAND_LINE_\w+")
        .allowlist_var(r"^PM_OPTIONS_SCOPE_FORWARDING_\w+")
        .generate()
        .expect("Unable to generate prism bindings")
}

/// Write the bindings to the `$OUT_DIR/bindings.rs` file. We'll pull these into
/// the actual library in `src/lib.rs`.
#[cfg(feature = "buildtime_bindgen")]
fn write_bindings(bindings: &bindgen::Bindings) {
    let out_path = PathBuf::from(std::env::var_os("OUT_DIR").unwrap());

    bindings
        .write_to_file(out_path.join("bindings.rs"))
        .expect("Couldn't write bindings!");
}
