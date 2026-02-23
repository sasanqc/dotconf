return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		preset = "modern",
		delay = 500, -- Show which-key after 500ms for incomplete sequences
		plugins = {
			marks = true,
			registers = true,
			spelling = {
				enabled = true,
				suggestions = 20,
			},
			presets = {
				operators = true,
				motions = true,
				text_objects = true,
				windows = true,
				nav = true,
				z = true,
				g = true,
			},
		},
		win = {
			border = "rounded",
			padding = { 1, 2 },
		},
		layout = {
			height = { min = 4, max = 25 },
			width = { min = 20, max = 50 },
			spacing = 3,
			align = "left",
		},
		-- Disable for specific keys that should execute immediately
		spec = {
			{ "<leader>h", group = "harpoon", mode = "n" },
			{ "<leader>g", group = "git", mode = "n" },
			{ "<leader>f", group = "find/format", mode = "n" },
			{ "<leader>w", group = "workspace", mode = "n" },
			{ "<leader>c", group = "code", mode = "n" },
		},
	},
	keys = {
		{
			"<leader>?",
			function()
				require("which-key").show({ global = false })
			end,
			desc = "Buffer Local Keymaps (which-key)",
		},
	},
}
