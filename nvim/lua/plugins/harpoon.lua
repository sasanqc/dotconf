return {
	"ThePrimeagen/harpoon",
	branch = "harpoon2",
	dependencies = { "nvim-lua/plenary.nvim" },
	config = function()
		local harpoon = require("harpoon")

		-- REQUIRED: Setup harpoon
		harpoon:setup({
			settings = {
				save_on_toggle = true,
				sync_on_ui_close = true,
				key = function()
					-- Use git branch as key for project-specific marks
					return vim.loop.cwd()
				end,
			},
			default = {
				get_root_dir = function()
					return vim.loop.cwd()
				end,
			},
		})

		-- Basic keymaps
		local keymap = vim.keymap

		-- Add current file to harpoon
		keymap.set("n", "<leader>a", function()
			harpoon:list():add()
			vim.notify("Added to Harpoon", vim.log.levels.INFO)
		end, { desc = "Harpoon: Add File" })

		-- Toggle harpoon menu
		keymap.set("n", "<leader>h", function()
			harpoon.ui:toggle_quick_menu(harpoon:list())
		end, { desc = "Harpoon: Toggle Menu" })

		-- Quick navigation to marked files (1-4)
		keymap.set("n", "<leader>1", function()
			harpoon:list():select(1)
		end, { desc = "Harpoon: File 1" })

		keymap.set("n", "<leader>2", function()
			harpoon:list():select(2)
		end, { desc = "Harpoon: File 2" })

		keymap.set("n", "<leader>3", function()
			harpoon:list():select(3)
		end, { desc = "Harpoon: File 3" })

		keymap.set("n", "<leader>4", function()
			harpoon:list():select(4)
		end, { desc = "Harpoon: File 4" })

		keymap.set("n", "<leader>5", function()
			harpoon:list():select(5)
		end, { desc = "Harpoon: File 5" })

		-- Navigate to next/previous harpoon file
		keymap.set("n", "<C-S-P>", function()
			harpoon:list():prev()
		end, { desc = "Harpoon: Previous File" })

		keymap.set("n", "<C-S-N>", function()
			harpoon:list():next()
		end, { desc = "Harpoon: Next File" })

		-- Alternative: Use Tab and Shift-Tab for cycling (optional)
		-- Uncomment if you prefer this over the above
		-- keymap.set("n", "<S-Tab>", function()
		-- 	harpoon:list():prev()
		-- end, { desc = "Harpoon: Previous File" })
		--
		-- keymap.set("n", "<Tab>", function()
		-- 	harpoon:list():next()
		-- end, { desc = "Harpoon: Next File" })

		-- Telescope integration (optional but recommended)
		-- Uncomment if you want to use Telescope to view harpoon marks
		-- keymap.set("n", "<leader>fh", function()
		-- 	local conf = require("telescope.config").values
		-- 	local function toggle_telescope(harpoon_files)
		-- 		local file_paths = {}
		-- 		for _, item in ipairs(harpoon_files.items) do
		-- 			table.insert(file_paths, item.value)
		-- 		end
		--
		-- 		require("telescope.pickers")
		-- 			.new({}, {
		-- 				prompt_title = "Harpoon",
		-- 				finder = require("telescope.finders").new_table({
		-- 					results = file_paths,
		-- 				}),
		-- 				previewer = conf.file_previewer({}),
		-- 				sorter = conf.generic_sorter({}),
		-- 			})
		-- 			:find()
		-- 	end
		-- 	toggle_telescope(harpoon:list())
		-- end, { desc = "Harpoon: Telescope" })
	end,
}
