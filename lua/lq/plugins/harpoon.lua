return {
	{
		"ThePrimeagen/harpoon",
		branch = "harpoon2",
		dependencies = { "nvim-lua/plenary.nvim" },
		event = "VimEnter",
		config = function()
			local harpoon = require("harpoon")
			harpoon:setup({ settings = { save_on_toggle = true } })
			harpoon:extend(require("harpoon.extensions").builtins.highlight_current_file())

			local map = vim.keymap.set
			map("n", "<leader>a", function()
				harpoon:list():add()
			end)
			map("n", "<C-k>", function()
				harpoon.ui:toggle_quick_menu(harpoon:list())
			end)

			map("n", "<leader>A", function()
				local files = vim.fn.systemlist("git ls-files --modified --others --exclude-standard")
				if vim.v.shell_error ~= 0 then
					vim.notify("Not in a git repository", vim.log.levels.WARN)
					return
				end

				local list = harpoon:list()
				local readable = vim.tbl_filter(function(file)
					return vim.fn.filereadable(file) == 1
				end, files)
				list:resolve_displayed(readable, #readable)
				vim.notify("Added " .. #readable .. " modified file(s) to harpoon", vim.log.levels.INFO)
			end, { desc = "Add git modified files to harpoon" })

			-- Cycle from the current file, including after a menu or numbered jump.
			local function cycle(step)
				local list = harpoon:list()
				if list:length() > 0 then
					local _, index = list:get_by_value(vim.fn.expand("%:."))
					list:select(((index or 1) - 1 + step) % list:length() + 1)
				end
			end
			map("n", "<A-l>", function()
				cycle(1)
			end)
			map("n", "<A-j>", function()
				cycle(-1)
			end)
			for i = 1, 4 do
				map("n", "<A-" .. i .. ">", function()
					harpoon:list():select(i)
				end)
			end
		end,
	},
}
