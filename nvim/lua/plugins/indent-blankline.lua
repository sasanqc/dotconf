return {
	"lukas-reineke/indent-blankline.nvim",
	main = "ibl",
	event = { "BufReadPost", "BufNewFile" },
	opts = {
		-- Character for indent lines
		indent = {
			char = "│",
			tab_char = "│",
		},

		-- Scope shows the current context (function, class, etc.)
		scope = {
			enabled = true,
			char = "│",
			show_start = true,
			show_end = false,
			show_exact_scope = true,
			injected_languages = true,
			highlight = {
				"RainbowDelimiterRed",
				"RainbowDelimiterYellow",
				"RainbowDelimiterBlue",
				"RainbowDelimiterOrange",
				"RainbowDelimiterGreen",
				"RainbowDelimiterViolet",
				"RainbowDelimiterCyan",
			},
			priority = 1024,
		},

		-- Exclude certain filetypes and buffer types
		exclude = {
			filetypes = {
				"help",
				"alpha",
				"dashboard",
				"neo-tree",
				"Trouble",
				"trouble",
				"lazy",
				"mason",
				"notify",
				"toggleterm",
				"lazyterm",
			},
			buftypes = {
				"terminal",
				"nofile",
				"quickfix",
				"prompt",
			},
		},
	},

	config = function(_, opts)
		-- Define highlight groups BEFORE setup
		local hooks = require("ibl.hooks")
		hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
			-- Subtle indent line color (barely visible)
			vim.api.nvim_set_hl(0, "IblIndent", { fg = "#2a2e36" })
			
			-- Scope lines with subtle rainbow colors (more visible but not too bright)
			vim.api.nvim_set_hl(0, "RainbowDelimiterRed", { fg = "#5a3a3a" })
			vim.api.nvim_set_hl(0, "RainbowDelimiterYellow", { fg = "#5a5a3a" })
			vim.api.nvim_set_hl(0, "RainbowDelimiterBlue", { fg = "#3a4a5a" })
			vim.api.nvim_set_hl(0, "RainbowDelimiterOrange", { fg = "#5a4a3a" })
			vim.api.nvim_set_hl(0, "RainbowDelimiterGreen", { fg = "#3a5a3a" })
			vim.api.nvim_set_hl(0, "RainbowDelimiterViolet", { fg = "#4a3a5a" })
			vim.api.nvim_set_hl(0, "RainbowDelimiterCyan", { fg = "#3a5a5a" })
		end)

		-- Setup indent-blankline
		require("ibl").setup(opts)
	end,
}
