return {
	"folke/tokyonight.nvim",
	lazy = false, -- load during startup
	priority = 1000, -- load before other plugins
	config = function()
		require("tokyonight").setup({
			style = "storm", -- or "night" / "moon" / "day"
			transparent = true, -- 👈 enable transparency
			styles = {
				sidebars = "transparent",
				floats = "transparent",
			},
		})

		-- load the colorscheme
		vim.cmd([[colorscheme tokyonight]])
	end,
}
