vim.cmd("let g:netrw_banner = 0")

local opt = vim.opt
opt.modifiable = true
opt.relativenumber = true
opt.number = true

-- Folding (powered by nvim-ufo)
opt.foldcolumn = "1" -- Show fold column
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- tabs & indentation
opt.tabstop = 2 -- 2 spaces for tabs (prettier default)
opt.shiftwidth = 2 -- 2 spaces for indent width
opt.expandtab = true -- expand tab to spaces
opt.autoindent = true -- copy indent from current line when starting new one

opt.wrap = false

-- search settings
opt.ignorecase = true -- ignore case when searching
opt.smartcase = true -- if you include mixed case in your search, assumes you want case-sensitive

opt.cursorline = true

-- turn on termguicolors for tokyonight colorscheme to work
-- (have to use iterm2 or any other true color terminal)
opt.termguicolors = true
opt.background = "dark" -- colorschemes that can be light or dark will be made dark
opt.signcolumn = "yes" -- show sign column so that text doesn't shift

-- backspace
opt.backspace = "indent,eol,start" -- allow backspace on indent, end of line or insert mode start position

-- clipboard
opt.clipboard:append("unnamedplus") -- use system clipboard as default register

-- split windows
opt.splitright = true -- split vertical window to the right
opt.splitbelow = true -- split horizontal window to the bottom

-- turn off swapfile
opt.swapfile = false

opt.ai = true
opt.wildignore:append("*/node_modules/*")

-- Reduce timeout for which-key and key sequences
opt.timeoutlen = 500 -- Time in ms to wait for a mapped sequence to complete (default is 1000)
opt.updatetime = 200 -- Faster completion and diagnostics

-- Remove cmdline space (noice.nvim handles cmdline)
opt.cmdheight = 0 -- Hide command line when not in use
opt.laststatus = 3 -- Global statusline (single statusline at bottom)
opt.showmode = false -- Don't show mode (lualine shows it)
