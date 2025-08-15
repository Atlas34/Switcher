# 🧭 Switcher.nvim: C/C++ Header Switcher for Neovim

A lightweight Neovim plugin written in Lua to quickly switch between C/C++ source (`.cpp`, `.c`, etc.) and header files (`.h`, `.hpp`, etc.). Searches asynchronously in configurable paths and opens the matching file.

---

## ✨ Features

- 🔁 Switch between header and implementation files
- ⚙️ Configure which file extensions count as header/source
- 🔍 Searches in specified directories (defaults to current dir)
- ⚡ Asynchronous file lookup (non-blocking)
- 🧠 Automatically includes `"."` (current dir) in search path

---

## 📦 Installation

### Lazy.nvim

```lua
{
  "Atlas34/Switcher.nvim",
  config = function()
    require("switcher").setup({
      search_location = { ".", "include", "src" },
      header_file_extensions = { "h", "hpp" },
      code_file_extensions = { "cpp", "cc", "cxx" },
    })

    vim.keymap.set("n", "<leader>hh", require("switcher").switch, { desc = "Switch header/source" })
  end,
}
```

### Packer

```lua
use({
  "Atlas34/Switcher.nvim",
  config = function()
    require("switcher").setup({
      search_location = { ".", "include", "src" },
      header_file_extensions = { "h", "hpp" },
      code_file_extensions = { "cpp", "cc", "cxx" },
    })

    vim.keymap.set("n", "<leader>hh", require("switcher").switch, { desc = "Switch header/source" })
  end,
})
```

---

## ⚙️ Configuration

Call `require("switcher").setup()` with the following options:

| Option                   | Type     | Description                                                                 |
|--------------------------|----------|-----------------------------------------------------------------------------|
| `search_location`        | `table`  | Directories to search in. `"."` (current dir) is always included.          |
| `header_file_extensions` | `table`  | Extensions that count as header files.                                      |
| `code_file_extensions`   | `table`  | Extensions that count as implementation/source files.                       |

### Example

```lua
require("switcher").setup({
  search_location = { ".", "include", "src" },
  header_file_extensions = { "h", "hpp" },
  code_file_extensions = { "cpp", "cc", "cxx" },
})
```

---

## 🚀 Usage

Set a key mapping like:

```lua
vim.keymap.set("n", "<leader>hh", require("switcher").switch, { desc = "Switch header/source" })
```

Then, in any C or C++ file, press:

```
<leader>hh
```

It will asynchronously search for the matching file and open it if found.

---

## 📁 Example Project Layout

```
my_project/
├── src/
│   └── engine.cpp
├── include/
│   └── engine.hpp
```

With this config:

```lua
search_location = { ".", "include", "src" },
```

Switching from `engine.cpp` will jump to `engine.hpp`, and vice versa.

---

## 🔍 How It Works

- Uses the file's extension to determine if it's a **header** or **source** file
- Searches for files with the same basename and any corresponding extension
- Uses `vim.loop.fs_stat()` for fast, asynchronous file checks
- Opens the first matching file found

---

## 🧪 Supported File Types

Supports any extensions you configure.

Default extensions:

```lua
header_file_extensions = { "h", "hpp" },
code_file_extensions = { "cpp", "cc", "cxx" },
```

You can customize this to fit your codebase.

---

## 📝 License

MIT

---

## 🙋‍♂️ Contributing

PRs and issues are welcome. If your project layout has unique needs, feel free to open a feature request!
