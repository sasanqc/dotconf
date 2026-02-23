return {
	-- Mason: LSP server installer and manager
	{
		"williamboman/mason.nvim",
		build = ":MasonUpdate",
		opts = {
			ui = {
				border = "rounded",
				icons = {
					package_installed = "✓",
					package_pending = "➜",
					package_uninstalled = "✗",
				},
			},
		},
	},

	-- Mason-LSPConfig bridge
	{
		"williamboman/mason-lspconfig.nvim",
		dependencies = { "williamboman/mason.nvim" },
		opts = {
			ensure_installed = {
				-- Frontend
				"ts_ls", -- TypeScript/JavaScript
				"eslint", -- ESLint
				"html", -- HTML
				"cssls", -- CSS
				"tailwindcss", -- Tailwind CSS
				"emmet_ls", -- Emmet
				"svelte", -- Svelte
				"vuels", -- Vue.js

				-- Backend
				"pyright", -- Python
				"rust_analyzer", -- Rust
				-- "gopls", -- Go (commented out due to PATH issues)
				"clangd", -- C/C++
				"cmake", -- CMake
				"jdtls", -- Java
				"omnisharp", -- C#
				-- "dart", -- Dart/Flutter (install manually via :Mason if needed)

				-- DevOps & Config
				"dockerls", -- Docker
				"yamlls", -- YAML
				"jsonls", -- JSON
				"bashls", -- Bash
				"lua_ls", -- Lua
				"marksman", -- Markdown
			},
			automatic_installation = true,
		},
	},

	-- SchemaStore for JSON/YAML schemas
	{
		"b0o/schemastore.nvim",
		lazy = true,
	},

	-- Main LSP configuration
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"williamboman/mason-lspconfig.nvim",
			"hrsh7th/cmp-nvim-lsp",
			"b0o/schemastore.nvim",
		},
		config = function()
			-- Get capabilities for nvim-cmp integration
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			local has_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
			if has_cmp then
				capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
			end

			-- Configure diagnostics
			vim.diagnostic.config({
				virtual_text = {
					source = "if_many",
					spacing = 2,
					prefix = "●",
				},
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = "",
						[vim.diagnostic.severity.WARN] = "",
						[vim.diagnostic.severity.HINT] = "",
						[vim.diagnostic.severity.INFO] = "",
					},
				},
				underline = true,
				update_in_insert = false,
				severity_sort = true,
				float = {
					border = "rounded",
					source = "always",
					header = "",
					prefix = "",
				},
			})

			-- LSP attach function for keymaps and settings
			local function on_attach(client, bufnr)
				local map = function(mode, lhs, rhs, opts)
					opts = opts or {}
					opts.buffer = bufnr
					opts.silent = opts.silent ~= false
					vim.keymap.set(mode, lhs, rhs, opts)
				end

				-- Navigation
				map("n", "gd", vim.lsp.buf.definition, { desc = "Go to Definition" })
				map("n", "gD", vim.lsp.buf.declaration, { desc = "Go to Declaration" })
				map("n", "gi", vim.lsp.buf.implementation, { desc = "Go to Implementation" })
				map("n", "go", vim.lsp.buf.type_definition, { desc = "Go to Type Definition" })
				map("n", "gr", vim.lsp.buf.references, { desc = "Go to References" })

				-- Information
				map("n", "K", vim.lsp.buf.hover, { desc = "Hover Documentation" })
				map("n", "<C-k>", vim.lsp.buf.signature_help, { desc = "Signature Help" })
				map("i", "<C-k>", vim.lsp.buf.signature_help, { desc = "Signature Help" })

				-- Code actions
				map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code Action" })
				map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename Symbol" })

				-- Formatting
				if client:supports_method("textDocument/formatting") then
					map({ "n", "v" }, "<leader>f", function()
						vim.lsp.buf.format({ async = true })
					end, { desc = "Format Document" })
				end

				-- Diagnostics
				map("n", "gl", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
				map("n", "[d", vim.diagnostic.goto_prev, { desc = "Previous Diagnostic" })
				map("n", "]d", vim.diagnostic.goto_next, { desc = "Next Diagnostic" })
				map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Diagnostic Quickfix" })

				-- Workspace
				map("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, { desc = "Add Workspace Folder" })
				map("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, { desc = "Remove Workspace Folder" })
				map("n", "<leader>wl", function()
					print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
				end, { desc = "List Workspace Folders" })

				-- Enable inlay hints if supported (Neovim 0.10+)
				if client:supports_method("textDocument/inlayHint") then
					vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
					map("n", "<leader>ih", function()
						vim.lsp.inlay_hint.enable(
							not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }),
							{ bufnr = bufnr }
						)
					end, { desc = "Toggle Inlay Hints" })
				end

				-- Document highlight
				if client:supports_method("textDocument/documentHighlight") then
					local highlight_group = vim.api.nvim_create_augroup("lsp_document_highlight", { clear = false })
					vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
						buffer = bufnr,
						group = highlight_group,
						callback = vim.lsp.buf.document_highlight,
					})
					vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
						buffer = bufnr,
						group = highlight_group,
						callback = vim.lsp.buf.clear_references,
					})
				end
			end

			-- Server configurations using Neovim 0.12+ native config
			local servers = {
				-- Lua
				lua_ls = {
					cmd = { "lua-language-server" },
					filetypes = { "lua" },
					root_markers = { { ".luarc.json", ".luarc.jsonc" }, ".git" },
					settings = {
						Lua = {
							runtime = { version = "LuaJIT" },
							diagnostics = { globals = { "vim" } },
							workspace = {
								checkThirdParty = false,
								library = {
									vim.env.VIMRUNTIME,
									"${3rd}/luv/library",
									"${3rd}/busted/library",
								},
							},
							telemetry = { enable = false },
							hint = { enable = true },
							completion = { callSnippet = "Replace" },
						},
					},
				},

				-- TypeScript/JavaScript
				ts_ls = {
					cmd = { "typescript-language-server", "--stdio" },
					filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
					root_markers = { "package.json", "tsconfig.json", "jsconfig.json", ".git" },
					on_attach = function(client, bufnr)
						-- Disable formatting from ts_ls, let Prettier handle it
						client.server_capabilities.documentFormattingProvider = false
						client.server_capabilities.documentRangeFormattingProvider = false
					end,
					settings = {
						typescript = {
							inlayHints = {
								includeInlayParameterNameHints = "all",
								includeInlayParameterNameHintsWhenArgumentMatchesName = false,
								includeInlayFunctionParameterTypeHints = true,
								includeInlayVariableTypeHints = false,
								includeInlayPropertyDeclarationTypeHints = true,
								includeInlayFunctionLikeReturnTypeHints = true,
								includeInlayEnumMemberValueHints = true,
							},
						},
						javascript = {
							inlayHints = {
								includeInlayParameterNameHints = "all",
								includeInlayParameterNameHintsWhenArgumentMatchesName = false,
								includeInlayFunctionParameterTypeHints = true,
								includeInlayVariableTypeHints = false,
								includeInlayPropertyDeclarationTypeHints = true,
								includeInlayFunctionLikeReturnTypeHints = true,
								includeInlayEnumMemberValueHints = true,
							},
						},
					},
				},

				-- Python
				pyright = {
					cmd = { "pyright-langserver", "--stdio" },
					filetypes = { "python" },
					root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", "Pipfile", ".git" },
					settings = {
						python = {
							analysis = {
								autoSearchPaths = true,
								useLibraryCodeForTypes = true,
								diagnosticMode = "workspace",
							},
						},
					},
				},

				-- Go
				gopls = {
					cmd = { "gopls" },
					filetypes = { "go", "gomod", "gowork", "gotmpl" },
					root_markers = { "go.work", "go.mod", ".git" },
					settings = {
						gopls = {
							analyses = {
								unusedparams = true,
								unreachable = true,
							},
							staticcheck = true,
							gofumpt = true,
							usePlaceholders = true,
							hints = {
								assignVariableTypes = true,
								compositeLiteralFields = true,
								constantValues = true,
								functionTypeParameters = true,
								parameterNames = true,
								rangeVariableTypes = true,
							},
						},
					},
				},

				-- Rust
				rust_analyzer = {
					cmd = { "rust-analyzer" },
					filetypes = { "rust" },
					root_markers = { "Cargo.toml", "rust-project.json", ".git" },
					settings = {
						["rust-analyzer"] = {
							cargo = { allFeatures = true },
							check = { command = "clippy" },
							procMacro = { enable = true },
							inlayHints = {
								bindingModeHints = { enable = false },
								chainingHints = { enable = true },
								closingBraceHints = { enable = true, minLines = 25 },
								closureReturnTypeHints = { enable = "never" },
								lifetimeElisionHints = { enable = "never", useParameterNames = false },
								maxLength = 25,
								parameterHints = { enable = true },
								reborrowHints = { enable = "never" },
								renderColons = true,
								typeHints = {
									enable = true,
									hideClosureInitialization = false,
									hideNamedConstructor = false,
								},
							},
						},
					},
				},

				-- C/C++
				clangd = {
					cmd = {
						"clangd",
						"--background-index",
						"--clang-tidy",
						"--header-insertion=iwyu",
						"--completion-style=detailed",
						"--function-arg-placeholders",
						"--fallback-style=llvm",
					},
					filetypes = { "c", "cpp", "objc", "objcpp", "cuda", "proto" },
					root_markers = {
						".clangd",
						".clang-tidy",
						".clang-format",
						"compile_commands.json",
						"compile_flags.txt",
						"configure.ac",
						"CMakeLists.txt",
						"Makefile",
						".git",
					},
					init_options = {
						useLSPDiagnostics = true,
						clangdFileStatus = true,
					},
					settings = {
						clangd = {
							inlayHints = {
								designatedInitializers = true,
								parameterNames = true,
								typeHints = true,
							},
						},
					},
				},

				-- CMake
				cmake = {
					cmd = { "cmake-language-server" },
					filetypes = { "cmake" },
					root_markers = {
						"CMakePresets.json",
						"CTestConfig.cmake",
						".cmake-format",
						"CMakeLists.txt",
						".git",
					},
					init_options = {
						buildDirectory = "build",
					},
					settings = {
						cmake = {
							validate = true,
							format = {
								enable = true,
							},
						},
					},
				},

				-- JSON
				jsonls = {
					cmd = { "vscode-json-language-server", "--stdio" },
					filetypes = { "json", "jsonc" },
					root_markers = { ".git" },
					settings = {
						json = {
							schemas = require("schemastore").json.schemas(),
							validate = { enable = true },
						},
					},
				},

				-- YAML
				yamlls = {
					cmd = { "yaml-language-server", "--stdio" },
					filetypes = { "yaml", "yml" },
					root_markers = { ".git" },
					settings = {
						yaml = {
							schemaStore = { enable = false, url = "" },
							schemas = require("schemastore").yaml.schemas(),
							keyOrdering = false,
						},
					},
				},

				-- HTML
				html = {
					cmd = { "vscode-html-language-server", "--stdio" },
					filetypes = { "html" },
					root_markers = { ".git" },
				},

				-- CSS
				cssls = {
					cmd = { "vscode-css-language-server", "--stdio" },
					filetypes = { "css", "scss", "less" },
					root_markers = { ".git" },
				},

				-- Tailwind CSS
				tailwindcss = {
					cmd = { "tailwindcss-language-server", "--stdio" },
					filetypes = {
						"html",
						"css",
						"scss",
						"javascript",
						"javascriptreact",
						"typescript",
						"typescriptreact",
						"vue",
						"svelte",
					},
					root_markers = {
						"tailwind.config.js",
						"tailwind.config.ts",
						"postcss.config.js",
						"postcss.config.ts",
						".git",
					},
				},

				-- ESLint
				eslint = {
					cmd = { "vscode-eslint-language-server", "--stdio" },
					filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue", "svelte" },
					root_markers = {
						"eslint.config.mjs",
						"eslint.config.js",
						"eslint.config.cjs",
						".eslintrc.js",
						".eslintrc.json",
						".eslintrc.yml",
						".eslintrc.yaml",
						"package.json",
						".git",
					},
					settings = {
						codeAction = {
							disableRuleComment = {
								enable = true,
								location = "separateLine",
							},
							showDocumentation = {
								enable = true,
							},
						},
						codeActionOnSave = {
							enable = false,
							mode = "all",
						},
						experimental = {
							useFlatConfig = true,
						},
						format = true,
						nodePath = "",
						onIgnoredFiles = "off",
						problems = {
							shortenToSingleLine = false,
						},
						quiet = false,
						rulesCustomizations = {},
						run = "onType",
						useESLintClass = false,
						validate = "on",
						workingDirectory = {
							mode = "location",
						},
					},
				},

				-- Docker
				dockerls = {
					cmd = { "docker-langserver", "--stdio" },
					filetypes = { "dockerfile" },
					root_markers = { "Dockerfile", ".git" },
				},

				-- Bash
				bashls = {
					cmd = { "bash-language-server", "start" },
					filetypes = { "sh", "bash" },
					root_markers = { ".git" },
				},

				-- Markdown
				marksman = {
					cmd = { "marksman", "server" },
					filetypes = { "markdown" },
					root_markers = { ".marksman.toml", ".git" },
				},

				-- Dart/Flutter
				dartls = {
					cmd = { "dart", "language-server", "--protocol=lsp" },
					filetypes = { "dart" },
					root_markers = { "pubspec.yaml", ".git" },
					init_options = {
						onlyAnalyzeProjectsWithOpenFiles = true,
						suggestFromUnimportedLibraries = true,
						closingLabels = true,
						outline = true,
						flutterOutline = true,
					},
					settings = {
						dart = {
							completeFunctionCalls = true,
							showTodos = true,
							renameFilesWithClasses = "prompt",
							enabledExperimentalFeatures = {},
							updateImportsOnRename = true,
							insertArgumentPlaceholders = true,
						},
					},
				},
			}

			-- Configure each server using Neovim 0.12+ native config
			for server_name, config in pairs(servers) do
				-- Set up the native LSP config
				vim.lsp.config[server_name] = vim.tbl_deep_extend("force", {
					capabilities = capabilities,
					on_attach = on_attach,
				}, config)
			end

			-- Auto-enable LSP for configured filetypes
			vim.api.nvim_create_autocmd("FileType", {
				callback = function(args)
					local bufnr = args.buf
					local filetype = vim.bo[bufnr].filetype

					for server_name, config in pairs(servers) do
						if vim.tbl_contains(config.filetypes or {}, filetype) then
							vim.lsp.enable(server_name)
							break
						end
					end
				end,
			})
		end,
	},

	-- Conform.nvim for formatting (including Prettier)
	{
		"stevearc/conform.nvim",
		event = { "BufWritePre" },
		cmd = { "ConformInfo" },
		keys = {
			{
				"<leader>f",
				function()
					require("conform").format({ async = true, lsp_fallback = true })
				end,
				mode = "",
				desc = "Format buffer",
			},
		},
		opts = {
			formatters_by_ft = {
				javascript = { "prettier" },
				javascriptreact = { "prettier" },
				typescript = { "prettier" },
				typescriptreact = { "prettier" },
				json = { "prettier" },
				html = { "prettier" },
				css = { "prettier" },
				scss = { "prettier" },
				markdown = { "prettier" },
				yaml = { "prettier" },
				lua = { "stylua" },
				python = { "isort", "black" },
				go = { "goimports", "gofmt" },
				rust = { "rustfmt" },
				dart = { "dart_format" },
				c = { "clang_format" },
				cpp = { "clang_format" },
				cmake = { "cmake_format" },
			},
			format_on_save = {
				timeout_ms = 500,
				lsp_fallback = true,
			},
			formatters = {
				prettier = {
					prepend_args = { "--stdin-filepath", "$FILENAME" },
				},
				dart_format = {
					command = "dart",
					args = { "format", "--stdin-name", "$FILENAME" },
					stdin = true,
				},
				clang_format = {
					command = "clang-format",
					args = { "--assume-filename", "$FILENAME" },
					stdin = true,
				},
				cmake_format = {
					command = "cmake-format",
					args = { "-" },
					stdin = true,
				},
			},
		},
	},

	-- nvim-cmp: Completion engine
	{
		"hrsh7th/nvim-cmp",
		event = "InsertEnter",
		dependencies = {
			-- Completion sources
			"hrsh7th/cmp-nvim-lsp", -- LSP completions
			"hrsh7th/cmp-buffer", -- Buffer completions
			"hrsh7th/cmp-path", -- Path completions
			"hrsh7th/cmp-cmdline", -- Command line completions
			"hrsh7th/cmp-nvim-lua", -- Neovim Lua API completions
			"hrsh7th/cmp-emoji", -- Emoji completions

			-- Snippet engine and source
			"L3MON4D3/LuaSnip", -- Snippet engine
			"saadparwaiz1/cmp_luasnip", -- Snippet completions
			"rafamadriz/friendly-snippets", -- Collection of snippets

			-- Icons
			"onsails/lspkind.nvim", -- VS Code-like pictograms
		},
		config = function()
			local cmp = require("cmp")
			local luasnip = require("luasnip")
			local lspkind = require("lspkind")

			-- Load friendly-snippets
			require("luasnip.loaders.from_vscode").lazy_load()

			-- Helper function for super-tab behavior
			local has_words_before = function()
				local line, col = unpack(vim.api.nvim_win_get_cursor(0))
				return col ~= 0
					and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match("%s") == nil
			end

			cmp.setup({
				snippet = {
					expand = function(args)
						luasnip.lsp_expand(args.body)
					end,
				},

				window = {
					completion = cmp.config.window.bordered(),
					documentation = cmp.config.window.bordered(),
				},

				mapping = cmp.mapping.preset.insert({
					["<C-b>"] = cmp.mapping.scroll_docs(-4),
					["<C-f>"] = cmp.mapping.scroll_docs(4),
					["<C-Space>"] = cmp.mapping.complete(),
					["<C-e>"] = cmp.mapping.abort(),

					-- Enhanced <CR> mapping for autopairs integration
					["<CR>"] = cmp.mapping({
						i = function(fallback)
							if cmp.visible() and cmp.get_active_entry() then
								cmp.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = false })
							else
								fallback()
							end
						end,
						s = cmp.mapping.confirm({ select = true }),
						c = cmp.mapping.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = true }),
					}),

					-- Super-Tab behavior
					["<Tab>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_next_item()
						elseif luasnip.expand_or_jumpable() then
							luasnip.expand_or_jump()
						elseif has_words_before() then
							cmp.complete()
						else
							fallback()
						end
					end, { "i", "s" }),

					["<S-Tab>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_prev_item()
						elseif luasnip.jumpable(-1) then
							luasnip.jump(-1)
						else
							fallback()
						end
					end, { "i", "s" }),
				}),

				sources = cmp.config.sources({
					{ name = "nvim_lsp" }, -- LSP completions (highest priority)
					{ name = "luasnip" }, -- Snippet completions
					{ name = "nvim_lua" }, -- Neovim Lua API
				}, {
					{ name = "buffer" }, -- Buffer completions (lower priority)
					{ name = "path" }, -- Path completions
					{ name = "emoji" }, -- Emoji completions
				}),

				formatting = {
					format = lspkind.cmp_format({
						mode = "symbol_text",
						maxwidth = 50,
						ellipsis_char = "...",
						before = function(entry, vim_item)
							-- Source name
							vim_item.menu = ({
								nvim_lsp = "[LSP]",
								luasnip = "[Snippet]",
								buffer = "[Buffer]",
								path = "[Path]",
								nvim_lua = "[Lua]",
								emoji = "[Emoji]",
							})[entry.source.name]
							return vim_item
						end,
					}),
				},

				performance = {
					debounce = 60,
					throttle = 30,
					max_view_entries = 200,
				},
			})

			-- Command line completion (disabled to avoid interfering with :w and other commands)
			-- Uncomment below if you want command-line completion
			-- cmp.setup.cmdline(":", {
			-- 	mapping = cmp.mapping.preset.cmdline(),
			-- 	sources = cmp.config.sources({
			-- 		{ name = "path" },
			-- 	}, {
			-- 		{ name = "cmdline" },
			-- 	}),
			-- })

			-- Search completion (disabled)
			-- cmp.setup.cmdline({ "/", "?" }, {
			-- 	mapping = cmp.mapping.preset.cmdline(),
			-- 	sources = {
			-- 		{ name = "buffer" },
			-- 	},
			-- })
		end,
	},
}
