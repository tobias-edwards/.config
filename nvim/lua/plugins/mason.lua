return {
	{
		"mason-org/mason.nvim",
		dependencies = {
			"neovim/nvim-lspconfig",
			"mason-org/mason-lspconfig.nvim",
			"b0o/schemastore.nvim", -- Schemas. TODO: Move this to dep on jsonls only
		},
		config = function()
			require("mason").setup()
			require("mason-lspconfig").setup({
				ensure_installed = {
					"biome",
					"jsonls", -- npm i -g vscode-langservers-extracted
					"lua_ls",
					"ts_ls",
				},
			})

			-- Shared LSP keymaps
			vim.keymap.set("n", "K", function()
				vim.lsp.buf.hover({ border = "single" })
			end)
			vim.keymap.set("n", "gl", function()
				vim.diagnostic.open_float({ border = "single", scope = "line" })
			end)
			vim.keymap.set("n", "ga", vim.lsp.buf.code_action)

			-- vim.lsp.set_log_level("debug") -- debug mode via :LspLog

			-- NOTE: Use snacks picker instead for below
			-- vim.keymap.set("n", "gd", vim.lsp.buf.definition)
			-- vim.keymap.set("n", "gr", function()
			-- 	vim.lsp.buf.references()
			-- end)
		end,
	},
	{
		"jay-babu/mason-null-ls.nvim",
		dependencies = {
			-- Also Mason ^
			"nvimtools/none-ls.nvim",
			"nvimtools/none-ls-extras.nvim",
			"lukas-reineke/lsp-format.nvim",
		},
		config = function()
			local null_ls = require("null-ls")
			local lsp_utils = require("utils.lsp")

			-- Biome is installed globally (for its LSP), so mason-null-ls would otherwise
			-- register it as a formatter everywhere. Only let it run in opted-in repos,
			-- and keep prettier out of the way in those repos.
			local in_biome_repo = require("null-ls.helpers").cache.by_bufnr(function(params)
				if params.bufname == "" then
					return false
				end

				local root = vim.fs.root(params.bufname, { "biome.json", "biome.jsonc" })
				return root ~= nil and lsp_utils.is_biome_repo(root)
			end)

			local function register_with(source_name, methods, opts)
				for _, method in ipairs(methods) do
					null_ls.register(null_ls.builtins[method][source_name].with(opts))
				end
			end

			require("mason-null-ls").setup({
				automatic_installation = false,
				ensure_installed = { "prettier", "stylua" },
				handlers = {
					biome = function(source_name, methods)
						register_with(source_name, methods, { runtime_condition = in_biome_repo })
					end,
					prettier = function(source_name, methods)
						register_with(source_name, methods, {
							runtime_condition = function(params)
								return not in_biome_repo(params)
							end,
						})
					end,
				},
			})

			-- Sync format on save
			local config = {}
			for _, v in pairs(vim.fn.getcompletion("", "filetype")) do
				config[v] = { sync = true }
			end
			require("lsp-format").setup(config)

			require("null-ls").setup({
				sources = {}, -- Always empty. Primary source of truth is mason-null-ls handlers
				on_attach = function(client, _)
					require("lsp-format").on_attach(client)
				end,
			})
		end,
	},
}
