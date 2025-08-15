local M = {}

-- 🌍 Plugin configuration with type annotations
---@class CppSwitcherConfig
---@field search_location string[]              -- 🗂️ Relative directories to search in (e.g., { ".", "src", "include" })
---@field header_file_extensions string[]       -- 📄 Extensions considered as header files (e.g., { "h", "hpp" })
---@field code_file_extensions string[]         -- ⚙️ Extensions considered as code files (e.g., { "cpp", "c" })
---@field fuzzy_picker "telescope"|"snacks"     -- 🔍 Picker UI to use when multiple matches are found

-- 💾 Default configuration values
---@type CppSwitcherConfig
local config = {
	search_location = { "." },                          -- 🌐 Search in current directory by default
	header_file_extensions = { "h", "hpp" },            -- 📁 Recognized header files
	code_file_extensions = { "c", "cpp", "cc", "cxx" }, -- 🛠️ Recognized code files
	fuzzy_picker = "telescope",                         -- 🔭 Default picker
}

-- 🔧 Converts a list (array) into a set (table with boolean values for fast lookup)
---@param list string[]
---@return table<string, boolean> -- ⚡️ Set-style lookup
local function list_to_set(list)
	local set = {}
	for _, v in ipairs(list) do
		set[v] = true
	end
	return set
end

-- 🧠 Ensures "." is included in the search paths if not already present
---@param paths string[]
---@return string[]
local function ensure_current_dir(paths)
	for _, p in ipairs(paths) do
		if p == "." then
			return paths
		end
	end
	table.insert(paths, ".")
	return paths
end

-- 🚀 Setup function to initialize plugin with user-defined config
---@param opts CppSwitcherConfig|nil -- 🛠️ Optional override config from user
M.setup = function(opts)
	opts = opts or {}
	config = vim.tbl_deep_extend("force", config, opts) -- 🧬 Merge user config with defaults
	config.search_location = ensure_current_dir(config.search_location)
	config._header_set = list_to_set(config.header_file_extensions) -- ⚡️ Fast lookup for header extensions
	config._code_set = list_to_set(config.code_file_extensions)     -- ⚡️ Fast lookup for code extensions
end

-- 🎯 Opens a fuzzy picker UI (either Telescope or Snacks)
---@param paths string[] -- 📋 List of candidate files to switch to
local function call_fuzzy_picker(paths)
	if config.fuzzy_picker == "snacks" then
		local status_ok, Snacks = pcall(require, "snacks")
		if not status_ok then
			vim.notify("Snacks.nvim plugin not found! 🍿", vim.log.levels.ERROR)
			return -1
		end
		Snacks.picker.select(paths, {
			prompt = "Select file:",
		}, function(item)
			if item == nil then
				vim.notify("switcher.nvim: Picker cancelled", vim.log.levels.INFO)
				return
			end
			vim.cmd("edit " .. item) -- ✨ Open selected file
		end)
	else
		-- 🔭 Telescope fallback
		local pickers = require("telescope.pickers")
		local finders = require("telescope.finders")
		local conf = require("telescope.config").values

		pickers
			.new({}, {
				prompt_title = "Select file",
				finder = finders.new_table({ results = paths }),
				sorter = conf.generic_sorter({}),
				attach_mappings = function(_, map)
					map("i", "<CR>", function(prompt_bufnr)
						local selection = require("telescope.actions.state").get_selected_entry()
						require("telescope.actions").close(prompt_bufnr)
						vim.cmd("edit " .. selection[1])
					end)
					return true
				end,
			})
			:find()
	end
end

-- 🔁 Switch between header and source files based on current file
M.switch = function()
	local basename = vim.fn.expand("%:t:r") -- 📛 Get current file name without extension
	local ext = vim.fn.expand("%:e")        -- 📎 Get current file extension
	local dir = vim.fn.expand("%:p:h")      -- 📁 Get current file's directory

	local is_header = config._header_set[ext]
	local is_code = config._code_set[ext]

	if not is_header and not is_code then
		vim.notify("cpp_switcher: Unsupported extension '" .. ext .. "' ❌", vim.log.levels.WARN)
		return
	end

	local targets = is_header and config.code_file_extensions or config.header_file_extensions
	local matches_set = {} -- ✅ Set to avoid duplicates
	local matches = {}     -- 📋 Ordered list of potential matching files

	for _, sd in ipairs(config.search_location) do
		local base = dir .. "/" .. sd .. "/" .. basename
		if sd == "." then
			base = dir .. "/" .. basename
		end
		base = vim.fn.fnamemodify(base, ":p") -- 🧼 Normalize path

		for _, t in ipairs(targets) do
			local fp = base .. "." .. t
			if not matches_set[fp] then
				matches_set[fp] = true
				table.insert(matches, fp)
			end
		end
	end

	local results = {} -- 📂 Valid file paths
	local pending = #matches -- ⏳ Number of checks left

	if pending == 0 then
		vim.notify("switcher.nvim: No candidates to check. 📭")
		return
	end

	for _, fp in ipairs(matches) do
		if (vim.uv or vim.loop).fs_stat(fp) then -- 🧪 Check if file exists
			table.insert(results, fp)
		end
		pending = pending - 1
	end

	if pending == 0 then
		vim.schedule(function()
			if #results == 0 then
				-- 🪹 No matching files found
				vim.notify("switcher.nvim: No match for " .. basename .. "." .. ext)
			elseif #results == 1 then
				-- 🎯 Open the only match
				vim.cmd("edit " .. results[1])
			else
				-- 🤹 Let the user choose
				call_fuzzy_picker(results)
			end
		end)
	end
end

return M
