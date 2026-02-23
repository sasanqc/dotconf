return {
	"kylechui/nvim-surround",
	version = "*", -- Use for stability; omit to use `main` branch for the latest features
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		require("nvim-surround").setup({
			-- Configuration here, or leave empty to use defaults
			keymaps = {
				insert = "<C-g>s",
				insert_line = "<C-g>S",
				normal = "ys",
				normal_cur = "yss",
				normal_line = "yS",
				normal_cur_line = "ySS",
				visual = "S",
				visual_line = "gS",
				delete = "ds",
				change = "cs",
				change_line = "cS",
			},

			-- Aliases for common surrounds
			aliases = {
				["a"] = ">", -- HTML tag
				["b"] = ")", -- Parentheses
				["B"] = "}", -- Curly braces
				["r"] = "]", -- Square brackets
				["q"] = { '"', "'", "`" }, -- Quotes
				["s"] = { "}", "]", ")", ">", '"', "'", "`" }, -- All surrounds
			},

			-- Highlight on yank/change
			highlight = {
				duration = 200,
			},

			-- Move cursor to the end of the surround after adding
			move_cursor = "begin",

			-- Indent on surround
			indent_lines = function(start, stop)
				local b = vim.bo
				-- Only re-indent the selection if a formatter is set up already
				if start < stop and (b.equalprg ~= "" or b.indentexpr ~= "" or b.cindent or b.smartindent or b.lisp) then
					vim.cmd(string.format("silent normal! %dG=%dG", start, stop))
				end
			end,
		})
	end,
}
