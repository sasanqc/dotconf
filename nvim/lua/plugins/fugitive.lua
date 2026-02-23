return {
	"tpope/vim-fugitive",
	cmd = { "Git", "G", "Gdiffsplit", "Gread", "Gwrite", "Ggrep", "GMove", "GDelete", "GBrowse", "GRemove", "GRename" },
	keys = {
		{ "<leader>gs", "<cmd>Git<cr>", desc = "Git Status" },
		{ "<leader>gd", "<cmd>Gdiffsplit<cr>", desc = "Git Diff" },
		{ "<leader>gb", "<cmd>Git blame<cr>", desc = "Git Blame" },
		{ "<leader>gl", "<cmd>Git log<cr>", desc = "Git Log" },
		{ "<leader>gp", "<cmd>Git push<cr>", desc = "Git Push" },
		{ "<leader>gP", "<cmd>Git pull<cr>", desc = "Git Pull" },
	},
	config = function()
		-- Fugitive is ready to use with default settings
		-- You can add custom configurations here if needed
	end,
}
