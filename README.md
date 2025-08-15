# 🧭 Switcher.nvim: C/C++ Header Switcher for Neovim

A lightweight Neovim plugin written in Lua to quickly switch between C/C++ source (`.cpp`, `.c`, etc.) and header files (`.h`, `.hpp`, etc.). Searches asynchronously in configurable paths and opens the matching file.

---

## ✨ Features

- 🔁 Switch between header and implementation files
- ⚙️ Configure which file extensions count as header/source
- 🔍 Searches in specified directories (defaults to current dir)
- ⚡ Asynchronous file lookup (non-blocking)
- 🧠 Automatically includes `"."` (current dir) in search path
- 🔭 Supports **Telescope** and 🍿 **Snacks.nvim** for multi-file selection

---

## 📦 Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "Atlas34/Switcher.nvim",
  config = function()
    require("switcher").setup({
      search_location = { ".", "../inc", "../src" },
      header_file_extensions = { "h", "hpp" },
      code_file_extensions = { "cpp", "cc", "cxx" },
      fuzzy_picker = "snacks", -- or "telescope"
    })

    vim.keymap.set("n", "<leader>hh", require("switcher").switch, { desc = "Switch header/source" })
  end,
}
```

### Using packer.nvim

```lua
use({
  "Atlas34/Switcher.nvim",
  config = function()
    require("switcher").setup({
      search_location = { ".", "../inc", "../src" },
      header_file_extensions = { "h", "hpp" },
      code_file_extensions = { "cpp", "cc", "cxx" },
      fuzzy_picker = "snacks",
    })

    vim.keymap.set("n", "<leader>hh", require("switcher").switch, { desc = "Switch header/source" })
  end,
})
```

---

## ⚙️ Configuration

Call `require("switcher").setup()` with an optional config table:

### 🧩 Options

| Name                    | Type                           | Description                                                 |
|-------------------------|--------------------------------|-------------------------------------------------------------|
| `search_location`        | `string[]`                     | 🗂️ Relative directories to search in                        |
| `header_file_extensions` | `string[]`                     | 📄 Extensions considered header files                       |
| `code_file_extensions`   | `string[]`                     | ⚙️ Extensions considered code files                         |
| `fuzzy_picker`           | `"telescope"` or `"snacks"`    | 🔍 Picker to use when multiple matches are found           |

### 🧠 Type Definition

```lua
---@class CppSwitcherConfig
---@field search_location string[]              -- 🗂️ Relative search paths (e.g. { ".", "../inc" })
---@field header_file_extensions string[]       -- 📄 Extensions considered as header files (e.g. { "h", "hpp" })
---@field code_file_extensions string[]         -- ⚙️ Extensions considered as code files (e.g. { "cpp", "cxx" })
---@field fuzzy_picker "telescope"|"snacks"     -- 🔍 Picker UI when multiple results are found
```

### Example Setup

```lua
require("switcher").setup({
  search_location = { ".", "../inc", "../src" },
  header_file_extensions = { "h", "hpp" },
  code_file_extensions = { "cpp", "cc", "cxx" },
  fuzzy_picker = "snacks",
})
```

---

## 🚀 Usage

Set a keymap in your Neovim config:

```lua
vim.keymap.set("n", "<leader>hh", require("switcher").switch, { desc = "Switch header/source" })
```

Then in any C or C++ file, hit:

```
<leader>hh
```

It will search asynchronously for the matching file and open it.

If multiple matches are found, it will use your configured picker (`telescope` or `snacks`) to let you choose.

---

## 🧠 How It Works

- Determines if the current file is a header or source file based on its extension
- Looks in the configured `search_location` for a file with the same basename and a corresponding extension
- Uses `vim.loop.fs_stat()` for **non-blocking**, **async** file checking
- Supports fuzzy selection with:
  - 🔭 [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim)
  - 🍿 [snacks.nvim](https://github.com/folke/snacks.nvim)

---

## 📁 Example Project Layout

```
my_project/
├── src/
│   └── engine.cpp
├── inc/
│   └── engine.hpp
```

With this config:

```lua
search_location = { ".", "../inc", "../src" },
```

Calling `switcher.switch()` in `engine.cpp` jumps to `engine.hpp`, and vice versa.

---

## 🔍 Example Picker Integration

If multiple files are found, `Switcher.nvim` invokes the fuzzy finder you choose:

### Telescope (default)

```lua
fuzzy_picker = "telescope"
```

Uses the `telescope.pickers.new()` API to present a list.

### Snacks.nvim

```lua
fuzzy_picker = "snacks"
```

If [snacks.nvim](https://github.com/folke/snacks.nvim) is installed, it will use that instead.

---

## 🧪 Supported File Types

By default:

```lua
header_file_extensions = { "h", "hpp" },
code_file_extensions = { "cpp", "cc", "cxx" },
```

You can customize these to fit your own codebase.

---

## 🔧 Developer Notes

Switcher uses internally documented functions with type annotations:

```lua
---@param list string[]
---@return table<string, boolean>
local function list_to_set(list)
```

```lua
---@param opts CppSwitcherConfig|nil
M.setup = function(opts)
```

These allow for fast validation and integration with editors like **Neovim** and **Lua LS**.

---

## 📝 License

MIT

---

## 🙋‍♂️ Contributing

Pull requests and bug reports are very welcome!

If your project has a unique structure or build system, feel free to open a feature request — happy to improve compatibility.
