local M = {}

local config = {
  search_location = { "." },
  header_file_extensions = { "h", "hpp" },
  code_file_extensions = { "cpp", "cc", "cxx" },
}

-- Convert list to set for fast lookup
local function list_to_set(list)
  local set = {}
  for _, v in ipairs(list) do
    set[v] = true
  end
  return set
end

-- Ensure "." is always included in search path
local function ensure_current_dir(paths)
  for _, path in ipairs(paths) do
    if path == "." then return paths end
  end
  table.insert(paths, ".")
  return paths
end

-- Merge user config
M.setup = function(opts)
  opts = opts or {}
  config = vim.tbl_deep_extend("force", config, opts or {})
  config.search_location = ensure_current_dir(config.search_location)

  -- Convert extension lists to sets for fast lookup
  config._header_set = list_to_set(config.header_file_extensions)
  config._code_set = list_to_set(config.code_file_extensions)
end

-- Main async switch function
M.switch = function()
  local basename = vim.fn.expand("%:t:r")
  local current_ext = vim.fn.expand("%:e")
  local current_dir = vim.fn.expand("%:p:h")

  local is_header = config._header_set[current_ext]
  local is_code = config._code_set[current_ext]

  if not is_header and not is_code then
    vim.notify("switcher: Unsupported file extension '" .. current_ext .. "'")
    return
  end

  local targets = is_header and config.code_file_extensions or config.header_file_extensions
  local found = false

  -- Use a shared callback function to avoid scheduling multiple times
  local function open_file(path)
    if found then return end
    found = true
    vim.schedule(function()
      vim.cmd("edit " .. path)
    end)
  end

  for _, dir in ipairs(config.search_location) do
    local target_dir = current_dir .. "/" .. dir
    for _, ext in ipairs(targets) do
      local filepath = string.format("%s/%s.%s", target_dir, basename, ext)

      vim.loop.fs_stat(filepath, function(stat)
        if stat and not found then
          open_file(filepath)
        end
      end)
    end
  end

  -- If no file was found after a short timeout, notify the user
  vim.defer_fn(function()
    if not found then
      vim.notify(string.format("switcher: No matching file found for %s.%s", basename, current_ext))
    end
  end, 100)
end

return M
