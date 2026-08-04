# 🧵 Kyty

From _[muysca](https://en.wikipedia.org/wiki/Muisca_language)_, meaning "loom".

**Kyty** is a profile-driven automation runtime that lets you use Lua to define _cli_ command trees that perform structured, template-based code generation, embedding, or introspection.

In simple terms, **Kyty** helps you automate code scaffolding and project workflows:

* **Create custom CLI commands**: Define project-specific commands and subcommands using simple Lua scripts.
* **Generate files from templates**: Render new code files, components, or boilerplate using dynamic templates (powered by Tera/Jinja2).
* **Inject code into existing files**: Automatically insert imports, initialization code, or snippets into existing files at specified comment markers (`@kyty.embed`).
* **Prompt for user input**: Interactively ask for text input or menu selections right in the terminal.
* **Display rich Markdown in terminal**: Render formatted Markdown in the CLI for documentation, introspection, or command output.

## Quickstart 🚀

Get up and running with **Kyty** in a few steps by creating a project-local profile:

#### 1. Installation

Install Kyty directly from [crates.io](https://crates.io/crates/kyty):

```bash
cargo install kyty --version 0.2.5-beta
```

Or install from source:

```bash
cargo install --path .
```

#### 2. Set up a project-local profile

Create a `.kyty` directory in the project root with a profile folder:

```bash
mkdir -p .kyty/my-profile/templates
```

#### 3. Add `auto.lua` & `init.lua`

Create `.kyty/my-profile/auto.lua` so Kyty automatically activates this profile when inside the project directory:

```lua
-- .kyty/my-profile/auto.lua
return true
```

Create `.kyty/my-profile/init.lua` to define custom commands:

```lua
-- .kyty/my-profile/init.lua
return {
  component = {
    description = "Component generation commands",
    subcommand = {
      create = {
        description = "Create a new UI component",
        exec = function()
          local name = kyty.io.input("Component name (e.g., Button)")
          kyty.template.create(
            "src/components/" .. name .. ".js",
            "component.js",
            { name = name }
          )
        end,
      },
    },
  },
}
```

#### 4. Create a template

Create `.kyty/my-profile/templates/component.js`:

```javascript
// .kyty/my-profile/templates/component.js
export function {{ name }}() {
  return <div>{{ name }} Component</div>;
}
```

#### 5. Run the command

Execute the CLI command:

```bash
kyty component create
```

Kyty will prompt for the component name, render the template, and create `src/components/Button.js`

### Examples

Check more advanced use cases in the `examples` directory, you can also check this repository's `.kyty` directory.

##  Profiles 📑

A **profile** is a self-contained module written in Lua that defines a CLI command tree and provides the templates to use.

Profile directory structure:

```
my-profile/
  init.lua
  auto.lua (optional)
  templates/
```

### `init.lua`

`init.lua` must return a Lua table describing the command hierarchy.

Example:

```lua
return {
  -- Top level command
  widget = {
    description = "Widget utilities",
    subcommand = {
      -- Subcommand within widget command
      create = {
        description = "Create a widget",
        exec = function()
          local name = kyty.io.input("Widget name")
          -- Create a new file from a template
          kyty.template.create(
            -- New file name (parent directories will be created)
            "lib/widgets/" .. name .. ".dart",
            -- Template path from profile (<profile>/templates/widget.dart)
            "widget.dart",
            -- Template parameters
            { name = name }
          )
        end,
      },
    },
  },
}
```

This creates the following command:

```
kyty widget create
```

Each node may contain:

* `description` - String describing the command (for showing help on bad usage)
* `subcommand` - Table with key, value pairs for other commands
* `exec` - Function to execute when the command is called

A command can only have *subcommand* or *exec*

### `templates/`

This directory contains all user-defined templates (visit [Templates](#templates) on how templates work and how to create them).

Templates are resolved relative to the profile’s `templates/` directory.

i.e.

```
my-profile/
    templates/
        foo/
            bar.md
        baz.md
```

```lua
-- Create a file `hello.md` from template `my-profile/templates/foo/bar.md`
kyty.template.create("hello.md", "foo/bar.md", {})
-- Get rendered template as string from `my-profile/templates/baz.md`
local baz = kyty.template.get("baz.md", {})

-- Render template to cli (kyty has an embedded markdown CLI renderer)
-- You can use this feature to build introspection commands (i.e list classes,
-- show dependencies, etc) and presenting them with your own markdown template
kyty.io.markdown(baz);
```

### `auto.lua`

Helps `kyty` decide _which **profile** to use_ for the current project. If no `auto.lua` is specified, then the profile must be explicitly specified using `kyty -p my-profile`.

`auto.lua` is executed for every profile (when no profile is specified with `-p`). This file must return a boolean (`true` if the profile applies, `false` otherwise). Only one profile must be valid at a time; Kyty will request explicit profile selection on conflict.

In `auto.lua`, only `early-loading` API modules (such as `kyty.fs`) are available. It does not have access to other profile-specific modules or templates.

Here's a simple example of detecting a profile for a Rust application:

```lua
return kyty.fs.is_file("Cargo.toml")
```

For most project specific profiles ([.kyty directory](#profile-locations)) a simple `return true` statement is enough.

### Profile Locations

Profiles can be defined either system-wide or per project.

**System profiles** live in the configured data directory, `~/.local/share/kyty` by default, but location can be changed in the configuration file `~/.config/kyty/kyty.toml`:

```toml
data_dir = "/home/<user>/.local/share/kyty"
```

Paths vary by OS and are resolved using the Rust [directories](https://crates.io/crates/directories) crate.

**Project-local profiles** live inside a folder named `.kyty` in the project root directory.
```
my-project/
    src/
    .kyty/ (Project-local profiles)
        my-profile/
```

Use the data directory for reusable profiles, and `.kyty/` for project-specific ones.

## Templates 📐

Kyty uses [Tera](https://keats.github.io/tera/docs/) as its template rendering engine. Tera is a powerful templating engine inspired by Jinja2 and Django templates.

### Overview

Templates live in your profile's `templates/` directory and support dynamic expression substitution (`{{ variable }}`), control flow constructs (`{% if %}`, `{% for %}`), filters, and formatting logic.

You can interact with templates using the Lua API:

- **`kyty.template.create(destination, template_path, params)`**: Renders a template and creates a new file at `destination`.
- **`kyty.template.embed(destination, insertion_point, template_path, params)`**: Renders a template and inserts its content into an existing file right before matching `@kyty.embed` or `@kyty.embed:<named>` insertion point comments.
- **`kyty.template.get(template_path, params)`**: Renders a template and returns the resulting content as a string.

You can also use _inline_ variant (create_inline, embed_inline) to use template strings instead of template paths.

For full details on template syntax, variables, filters, and control structures, check the official [Tera Documentation](https://keats.github.io/tera/docs/).

## Insertion Points 🪡

**Insertion points** allow Kyty to inject dynamically rendered code directly into existing files at specific locations marked by special comments.

### Comment Syntax

Place an insertion point comment anywhere in your target file using your language's standard comment syntax (`//`, `/* ... */`, `#`, `--`, `<!-- ... -->`):

- **Default Insertion Point**: `@kyty.embed` (matches when `ipoint` is `nil`)
- **Named Insertion Point**: `@kyty.embed:<name>` (e.g., `@kyty.embed:includes`, `@kyty.embed:routes`)

```c
// main.c
#include <stdio.h>

/* @kyty.embed:includes */

int main(void) {
    /* @kyty.embed:init */

    return 0;
}
```

### Embedding via Lua API

Use `kyty.template.embed` or `kyty.template.embed_inline` to insert content at an insertion point:

- **`kyty.template.embed(destination, ipoint, template_path, params)`**: Renders a template file and inserts it.
- **`kyty.template.embed_inline(destination, ipoint, template_str, params)`**: Renders an inline template string and inserts it.

#### Parameters:
* `destination` *(string)*: Target file path relative to project root.
* `ipoint` *(string | nil)*: Target insertion point name (e.g., `"includes"` matches `@kyty.embed:includes`). Pass `nil` to target generic `@kyty.embed` comments.
* `template` / `template_str` *(string)*: Template file path inside `templates/` or raw template string.
* `params` *(table)*: Parameters passed to the Tera rendering engine.

### Example

In your Lua profile script (`init.lua`):

```lua
-- Inject an include statement at `@kyty.embed:includes`
kyty.template.embed_inline("main.c", "includes", '#include "{{ header }}"', { header = "module.h" })

-- Inject initialization code at `@kyty.embed:init`
kyty.template.embed_inline("main.c", "init", 'init_module("{{ name }}");', { name = "my_module" })
```

#### Resulting `main.c`:

```c
#include <stdio.h>

#include "module.h"
/* @kyty.embed:includes */

int main(void) {
    init_module("my_module");
    /* @kyty.embed:init */

    return 0;
}
```

### Key Behaviors

* **Automatic Indentation Matching**: Injected code automatically matches the indentation (leading spaces or tabs) of the insertion point comment line.
* **Marker Preservation**: The insertion point comment remains in place after injection, allowing subsequent commands to insert additional code at the same marker.
* **Multiple Markers**: If multiple matching insertion point comments exist in the target file, content is injected before each occurrence.

## Lua API ⚒️

Kyty exposes a global `kyty` namespace in the Lua runtime along with environment constants:

### Global Constants
* `KYTY_VERSION`: Current Kyty version string.
* `KYTY_PROJECT_ROOT`: Absolute path to the root directory of the current project.

### API Modules
* **`kyty.fs`**: Filesystem utilities (`is_dir`, `is_file`, `read_to_string`, `read_dir`). Available during early-loading (`auto.lua`).
* **`kyty.io`**: TUI and user interaction tools (`input`, `select`, `markdown`).
* **`kyty.template`**: Template rendering and code generation utilities (`create`, `embed`, `get`).
* **`kyty.txt`**: String casing transformation helpers (`to_snake_case`, `to_camel_case`, `to_pascal_case`, `to_upper_camel_case`, `to_kebab_case`).

For full type definitions, function signatures, and docstrings, see the definition file [`static/lua/kyty.d.lua`](static/lua/kyty.d.lua) (or generate it locally via `kyty --meta > .kyty.d.lua`).

## Lua LSP 🧰

Need help navigating the API? _kyty_ can create a [Lua Definition File](https://luals.github.io/wiki/definition-files/), this file will be used by your LSP to give you proper diagnostics and completion.

Create a **definition file** using the following command:
```
kyty --meta > .kyty.d.lua
```

Then, setup the LSP to use it.

**LuaLS** example, `.luarc.json`:
```json
{
    "workspace.library": [".kyty.d.lua"],
    "diagnostics.globals": ["kyty", "KYTY_VERSION", "KYTY_PROJECT_ROOT"]
}
```

## Acknowledgements ❤️

Kyty is built on top of amazing open-source libraries in the Rust ecosystem:

* [**mlua**](https://crates.io/crates/mlua) - Embedded Lua runtime bindings for Rust.
* [**tera**](https://crates.io/crates/tera) - Powerful Jinja2/Django-inspired templating engine.
* [**clap**](https://crates.io/crates/clap) - Command line argument parsing and help formatting.
* [**inquire**](https://crates.io/crates/inquire) - Interactive terminal prompts for user inputs and selections.
* [**termimad**](https://crates.io/crates/termimad) - In-terminal Markdown rendering engine.
* [**directories**](https://crates.io/crates/directories) - Cross-platform path resolution for system configuration and data folders.
* [**convert_case**](https://crates.io/crates/convert_case) - String case conversion helpers (_kyty.txt_ API).

## AI Notice 🤖

The core codebase of Kyty is mostly human-written (90%+). AI assistance was brealy used and was mainly focused on documentation and minor boilerplate

