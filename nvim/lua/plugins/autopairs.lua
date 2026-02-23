return {
	-- nvim-autopairs: Auto-close brackets, parentheses, quotes, etc.
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		dependencies = { "hrsh7th/nvim-cmp" },
		config = function()
			local autopairs = require("nvim-autopairs")
			local cmp_autopairs = require("nvim-autopairs.completion.cmp")
			local cmp = require("cmp")

			-- Setup nvim-autopairs with default config
			autopairs.setup({
				check_ts = true, -- Enable treesitter integration
				ts_config = {
					lua = { "string" }, -- Don't add pairs in lua string treesitter nodes
					javascript = { "template_string" }, -- Don't add pairs in JS template strings
					java = false, -- Don't check treesitter on java
				},
				disable_filetype = { "TelescopePrompt", "vim" },
				disable_in_macro = false, -- Disable when recording or executing a macro
				disable_in_visualblock = false, -- Disable when insert after visual block mode
				disable_in_replace_mode = true,
				ignored_next_char = [=[[%w%%%'%[%"%.%`%$]]=],
				enable_moveright = true,
				enable_afterquote = true, -- Add bracket pairs after quote
				enable_check_bracket_line = true, -- Check bracket in same line
				enable_bracket_in_quote = true,
				enable_abbr = false, -- Trigger abbreviation
				break_undo = true, -- Switch for basic rule break undo sequence
				check_comma = true,
				map_cr = true, -- Map <CR> to insert a new line between brackets
				map_bs = true, -- Map backspace to delete pairs
				map_c_h = false, -- Map <C-h> to delete pairs
				map_c_w = false, -- Map <C-w> to delete a pair if possible
			})

			-- Integration with nvim-cmp
			-- If you want insert `(` after select function or method item
			cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())

			-- Fast wrap feature
			-- Press <Alt-e> to fast wrap
			autopairs.setup({
				fast_wrap = {
					map = "<M-e>",
					chars = { "{", "[", "(", '"', "'" },
					pattern = [=[[%'%"%>%]%)%}%,]]=],
					end_key = "$",
					keys = "qwertyuiopzxcvbnmasdfghjkl",
					check_comma = true,
					highlight = "Search",
					highlight_grey = "Comment",
				},
			})

			-- Add custom rules for specific languages
			local Rule = require("nvim-autopairs.rule")
			local cond = require("nvim-autopairs.conds")

			-- Add spaces between parentheses
			-- Before: (|)
			-- After: ( | )
			local brackets = { { "(", ")" }, { "[", "]" }, { "{", "}" } }
			autopairs.add_rules({
				Rule(" ", " "):with_pair(function(opts)
					local pair = opts.line:sub(opts.col - 1, opts.col)
					return vim.tbl_contains({
						brackets[1][1] .. brackets[1][2],
						brackets[2][1] .. brackets[2][2],
						brackets[3][1] .. brackets[3][2],
					}, pair)
				end),
			})

			-- Move past commas and semicolons
			for _, punct in pairs({ ",", ";" }) do
				autopairs.add_rules({
					Rule("", punct)
						:with_move(function(opts)
							return opts.char == punct
						end)
						:with_pair(function()
							return false
						end)
						:with_del(function()
							return false
						end)
						:with_cr(function()
							return false
						end)
						:use_key(punct),
				})
			end

			-- Arrow key for JavaScript/TypeScript
			autopairs.add_rules({
				Rule("%(.*%)%s*%=>$", " {  }", { "typescript", "typescriptreact", "javascript", "javascriptreact" })
					:use_regex(true)
					:set_end_pair_length(2),
			})

			-- Auto add space on =
			autopairs.add_rules({
				Rule("=", "")
					:with_pair(cond.not_inside_quote())
					:with_pair(function(opts)
						local last_char = opts.line:sub(opts.col - 1, opts.col - 1)
						if last_char:match("[%w%=%s]") then
							return true
						end
						return false
					end)
					:replace_endpair(function(opts)
						local prev_2char = opts.line:sub(opts.col - 2, opts.col - 1)
						local next_char = opts.line:sub(opts.col, opts.col)
						next_char = next_char == " " and "" or " "
						if prev_2char:match("%w$") then
							return "<bs> =" .. next_char
						end
						if prev_2char:match("%=$") then
							return next_char
						end
						if prev_2char:match("=") then
							return "<bs><bs>=" .. next_char
						end
						return ""
					end)
					:set_end_pair_length(0)
					:with_move(cond.none())
					:with_del(cond.none()),
			})
		end,
	},
}
