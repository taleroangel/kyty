--- @meta kyty

--- Kyty version string.
--- @type string
--- @readonly
KYTY_VERSION = ""

--- Absolute path to the project directory.
--- @type string
--- @readonly
KYTY_PROJECT_ROOT = ""

--- @class (exact) kyty.profile.command Command hierarchy for Kyty profile
--- @field description string Command description
---	@field subcommand? table<string, kyty.profile.command> Nested subcommands
---	@field exec? function Function to execute when the command is called

--- @alias kyty.profile table<string, kyty.profile.command>
---		`init.lua` Kyty profile definition

--- Main Kyty API namespace exposed by the embedded Lua runtime.
---
--- This table is provided by the host Rust runtime and exists
--- at runtime without being required or imported.
--- @class kyty
kyty = {}

--- Filesystem utilities. (early-loading)
--- This module is available during `auto.lua` and `init.lua` parsing
---
--- @class kyty.fs
kyty.fs = {}

--- Check whether a path exists and is a directory.
---
--- @param path string
---     Absolute or relative (to project root) filesystem path
---
--- @return boolean
---     `true` if the path exists and is a directory, `false` otherwise.
function kyty.fs.is_dir(path) end

--- Check whether a path exists and is a regular file.
---
--- @param path string
---     Absolute or relative (to project root) filesystem path
---
--- @return boolean
---     `true` if the path exists and is a file, `false` otherwise.
function kyty.fs.is_file(path) end

--- Read a file and get its content as a string.
---
--- @param path string
---     Absolute or relative (to project root) filesystem path.
---
--- @return string|nil
---     File contents as string.
--- @return string|nil
---     IO Error, file does not exist?.
function kyty.fs.read_to_string(path) end

--- Get a list of all items within a directory.
---
--- @param path string
---     Absolute or relative (to project root) path to directory.
---
--- @return table|nil
---     Array with paths to items in directory.
--- @return string|nil
---     IO Error, directory does not exist?.
function kyty.fs.read_dir(path) end

--- Create a new directory.
---
--- @param path string
---		Absolute or relative (to project root) path for the directory.
---
--- @return string
---     IO error if operation fails, nil if success
function kyty.fs.mkdir(path) end

--- Create a new file.
---
--- @param path string
---		Absolute or relative (to project root) path for the file.
---		Will fail if parent directory does not exist
---
--- @return string
---     IO error if operation fails, nil if success
function kyty.fs.mkfile(path) end

--- Rename a single file.
---
--- @param file string
---		Absolute or relative (to project root) path to the file to be renamed
---
--- @param newname string
---		New filename (including extension). Just the filename, this function will
---		leave the file in the same directory it is already in.
---		Do not use this function to move files around, use `fs.move` instead.
---
--- @return string|nil
---     Path to the renamed file
--- @return string|nil
---     IO Error
function kyty.fs.rename(file, newname) end

--- Move a file to new directory
---
--- @param file string
---		Absolute or relative (to project root) path to the file to be renamed
---
--- @param dir string
---		Path to the new directory for the file (must be a directory and it must exist)
---
--- @return string|nil
---     New path to the file
--- @return string|nil
---     IO Error, target directory does not exist?
function kyty.fs.move(file, dir) end

--- Delete a file
---
--- @param file string
---		Absolute or relative (to project root) path to the file to be deleted
---
--- @return string|nil
---     IO Error, target directory does not exist?
function kyty.fs.delete(file) end

--- Copy a file into a new path.
--- Operation will fail if the target file already exists
---
--- @param src string
---		Absolute or relative (to project root) path to the file to be copied
---
--- @param dst string
---		Absolute or relative (to project root) path to the new copy file
---
--- @return string|nil
---     IO Error, source does not exist or dst already exist?
function kyty.fs.copy(src, dst) end

-- @kyty.embed:fs

--- TUI related I/O.
--- @class kyty.io
kyty.io = {}

--- Prompt user to input a string
---
--- @param prompt string
---     Message to show on the input prompt
---
--- @return string
---     User input, fails if no input is given
function kyty.io.input(prompt) end

--- Prompt user to choose from a range of options, analogous to html <select>
---
--- @param prompt string
---     Message to show on the input prompt
---
--- @param opts table
---     Array with options as strings
---
--- @return string
---     Selected option, fails if no option was selected
function kyty.io.select(prompt, opts) end

--- Prompt the user for a numeric input (Integer only).
---
--- @param prompt string
---     Message to show on the input prompt
---
--- @param min integer|nil
---     Minimum value (default none)
---
--- @param max integer|nil
---     Maximum value (default none)
---
--- @return integer
---     User selected integer, fails if no input is given
function kyty.io.int(prompt, min, max) end

--- Confirm and action (y/n prompt).
---
--- @param prompt string
---     Message to show on the input prompt
---
--- @return boolean
---     True for (y) and False for (n), fails if no input is given
function kyty.io.confirm(prompt) end

--- Render a markdown string into terminal.
---
--- @param content string
---     Markdown text to be rendered
---
--- @return nil
---     None. terminates program on error, use `pcall` if required.
function kyty.io.markdown(content) end

--- Print info log message
--- You can still use lua's builtin `print`, but this function will pretty
--- print using rust log crate
---
--- @param msg string
---     Message to print
---
--- @return nil
---		None
function kyty.io.info(msg) end

--- Print error log message
--- You can still use lua's builtin `print`, but this function will pretty
--- print using rust log crate
---
--- @param msg string
---     Message to print
---
--- @return nil
---		None
function kyty.io.error(msg) end

-- @kyty.embed:io

--- Templating system API.
--- @class kyty.template
kyty.template = {}

--- Render a template file and get its contents as a string.
---
--- @param template string
---     Template file path (must be relative to profile `templates` directory)
---
---     i.e "foo/bar.txt" resolves to "{profileDir}/foo/bar.txt"
---
--- @param params table
---     json-like parameters for the template
---
--- @return string
---     Rendered template contents. terminates program on error, use `pcall` if required.
function kyty.template.get(template, params) end

--- Create a new file from a given template file.
---
--- @param destination string
---     New file absolute or relative (to project root)
---     Parent directories will be created if they don't exist!
---
--- @param template string
---     Template file path (must be relative to profile `templates` directory)
---     i.e "foo/bar.txt" resolves to "{profileDir}/foo/bar.txt"
---
--- @param params table
---     json-like parameters for the template
---
--- @return nil
---     None. terminates program on error, use `pcall` if required.
function kyty.template.create(destination, template, params) end

--- Create a file from a given inline template string.
---	An alternative to `kyty.template.create` with inline templates
---
--- @see kyty.template.create
---
--- @param destination string
---     New file absolute or relative (to project root)
---     Parent directories will be created if they don't exist!
---
--- @param template_str string
---     Template as a raw string
---
--- @param params table
---     json-like parameters for the template
---
--- @return nil
---     None. terminates program on error, use `pcall` if required.
function kyty.template.create_inline(destination, template_str, params) end

--- Append contents of a template file into an already existing file.
---
--- Create insertion points in file by creating a comment with the contents:
---     `@kyty.embed` or `@kyty.embed:<named>`
---
--- Contents will be appended before an _insertion point_, these are
--- comment lines on the destination file that contain the following string
--- `@kyty.embed:<ipoint>`, use parameter `ipoint` to specify multiple or
--- distinct insertion points, if `ipoint` is not specified (nil), then
--- the template will be inserted before all of the insertion points.
---
--- @param destination string
---     Filepath absolute or relative (to project root)
---
--- @param ipoint string|nil
---     Insertion point specifier, or nil to use them all!
---
---     i.e
---         "foo" will insert before every "@kyty.embed:foo"
---         nil will insert at every "@kyty.embed:*"
---
---     You can also specify an unique insertion point "@kyty.embed" and
---     keep this parameter nil
---
--- @param template string
---     Template file path (must be relative to profile `templates` directory)
---
---     i.e "foo/bar.txt" resolves to "{profileDir}/foo/bar.txt"
---
--- @param params table
---     json-like parameters for the template
---
--- @return nil
---     None. terminates program on error, use `pcall` if required.
function kyty.template.embed(destination, ipoint, template, params) end

--- Append contents of a template string into an already existing file.
--- An alternative to `kyty.template.embed` with inline templates
---
--- @see kyty.template.embed on how to create insertion points.-
---
--- @param destination string
---     Filepath absolute or relative (to project root)
---
--- @param ipoint string|nil
---     Insertion point specifier
---
--- @param template_str string
---     Template as a raw string
---
--- @param params table
---     json-like parameters for the template
---
--- @return nil
---     None. terminates program on error, use `pcall` if required.
function kyty.template.embed_inline(destination, ipoint, template_str, params) end

-- @kyty.embed:template

--- Text manipulation utilities
--- @class kyty.txt
kyty.txt = {}

--- Transform a text into `snake_case`.
--- i.e "foo_bar"
---
--- @param str string
---     String to apply casing to
---
--- @return string
---     String with casing applied
function kyty.txt.to_snake_case(str) end

--- Transform a text into `constant_case`.
--- i.e "FOO_BAR"
---
--- @param str string
---     String to apply casing to
---
--- @return string
---     String with casing applied
function kyty.txt.to_constant_case(str) end

--- Transform a text into `ada_case`.
--- i.e "Foo_Bar"
---
--- @param str string
---     String to apply casing to
---
--- @return string
---     String with casing applied
function kyty.txt.to_ada_case(str) end

--- Transform a text into `camel_case`.
---	i.e "fooBar"
---
--- @param str string
---     String to apply casing to
---
--- @return string
---     String with casing applied
function kyty.txt.to_camel_case(str) end

--- Transform a text into `upper_camel_case`.
--- i.e "FooBar"
---
--- Alias to `to_pascal_case`
---
--- @param str string
---     String to apply casing to
---
--- @return string
---     String with casing applied
function kyty.txt.to_upper_camel_case(str) end

--- Transform a text into `pascal_case`.
--- i.e "FooBar"
---
--- @param str string
---     String to apply casing to
---
--- @return string
---     String with casing applied
function kyty.txt.to_pascal_case(str) end

--- Transform a text into `kebab_case`.
--- i.e "foo-bar"
---
--- @param str string
---     String to apply casing to
---
--- @return string
---     String with casing applied
function kyty.txt.to_kebab_case(str) end

--- Transform a text into `train_case`.
--- i.e "Foo-Bar"
---
--- @param str string
---     String to apply casing to
---
--- @return string
---     String with casing applied
function kyty.txt.to_train_case(str) end

--- Transform a text into `cobol_case`.
--- i.e "FOO-BAR"
---
--- @param str string
---     String to apply casing to
---
--- @return string
---     String with casing applied
function kyty.txt.to_cobol_case(str) end

-- @kyty.embed:txt
