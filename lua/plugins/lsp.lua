return {
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPost" },
		cmd = { "LspInfo", "LspInstall", "LspUninstall", "Mason" },
		dependencies = {
			-- Plugin and UI to automatically install LSPs to stdpath
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",

			"hrsh7th/cmp-nvim-lsp",
			-- Install none-ls for diagnostics, code actions, and formatting
			"nvimtools/none-ls.nvim",

			"WhoIsSethDaniel/mason-tool-installer.nvim",


			-- Progress/Status update for LSP
			{ "j-hui/fidget.nvim", tag = "legacy" },
		},
		config = function()
			local null_ls = require("null-ls")
			local map_lsp_keybinds = require("config.keymaps").map_lsp_keybinds -- Has to load keymaps before pluginslsp

			-- lua_ls awareness of the Neovim runtime is handled by lazydev.nvim (lua/plugins/lazydev.lua)

			-- mason.setup() lives in lua/plugins/mason.lua; tools are installed by
			-- mason-tool-installer there. Servers are enabled explicitly below, so
			-- don't let mason-lspconfig (v2) auto-enable everything Mason has installed.
			require("mason-lspconfig").setup({
				automatic_enable = false,
			})

			-- Override tsserver diagnostics to filter out specific messages
			local messages_to_filter = {
				"This may be converted to an async function.",
				"'_Assertion' is declared but never used.",
				"'__Assertion' is declared but never used.",
				"The signature '(data: string): string' of 'atob' is deprecated.",
				"The signature '(data: string): string' of 'btoa' is deprecated.",
			}

			local function tsserver_on_publish_diagnostics_override(_, result, ctx, config)
				local filtered_diagnostics = {}

				for _, diagnostic in ipairs(result.diagnostics) do
					local found = false
					for _, message in ipairs(messages_to_filter) do
						if diagnostic.message == message then
							found = true
							break
						end
					end
					if not found then
						table.insert(filtered_diagnostics, diagnostic)
					end
				end

				result.diagnostics = filtered_diagnostics

				vim.lsp.diagnostic.on_publish_diagnostics(_, result, ctx, config)
			end

			-- LSP servers to install (see list here: https://github.com/williamboman/mason-lspconfig.nvim#available-lsp-servers )
			local servers = {
				bashls = {},
				-- clangd = {},
				cssls = {},
				gleam = {},
				graphql = {},
				html = {},
				jsonls = {},
				lua_ls = {
					settings = {
						Lua = {
							workspace = { checkThirdParty = false },
							telemetry = { enabled = false },
						},
					},
				},
				marksman = {},
				ocamllsp = {},
				prismals = {},
				pyright = {},
				solidity = {},
				sqlls = {},
				tailwindcss = {
					-- filetypes = { "reason" },
				},
				ts_ls = {
					settings = {
						experimental = {
							enableProjectDiagnostics = true,
						},
					},
					handlers = {
						["textDocument/publishDiagnostics"] = tsserver_on_publish_diagnostics_override,
					},
				},
				yamlls = {},
			}

			-- nvim-cmp supports additional completion capabilities
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			local default_capabilities = require("cmp_nvim_lsp").default_capabilities(capabilities)

			---@diagnostic disable-next-line: unused-local
			local on_attach = function(_client, buffer_number)
				-- Pass the current buffer to map lsp keybinds
				map_lsp_keybinds(buffer_number)

				-- Create a command `:Format` local to the LSP buffer
				vim.api.nvim_buf_create_user_command(buffer_number, "Format", function(_)
					vim.lsp.buf.format({
						filter = function(format_client)
							-- Use Prettier to format TS/JS if it's available
							return format_client.name ~= "ts_ls" or not null_ls.is_registered("prettier")
						end,
					})
				end, { desc = "LSP: Format current buffer with LSP" })

				-- if client.server_capabilities.codeLensProvider then
				-- 	vim.api.nvim_create_autocmd({ "BufEnter", "InsertLeave", "CursorHold" }, {
				-- 		buffer = buffer_number,
				-- 		callback = vim.lsp.codelens.refresh,
				-- 		desc = "LSP: Refresh code lens",
				-- 		group = vim.api.nvim_create_augroup("codelens", { clear = true }),
				-- 	})
				-- end
			end

			-- Iterate over our servers and set them up via the native (nvim 0.11+) API;
			-- the `require("lspconfig")[name].setup()` framework is deprecated.
			for name, config in pairs(servers) do
				vim.lsp.config(name, {
					capabilities = default_capabilities,
					filetypes = config.filetypes,
					handlers = config.handlers,
					on_attach = on_attach,
					settings = config.settings,
				})
				-- Only enable servers whose executable exists on this host (Mason's bin
				-- dir is on PATH), so missing ones don't warn on every matching buffer.
				local cmd = vim.lsp.config[name] and vim.lsp.config[name].cmd
				if type(cmd) ~= "table" or vim.fn.executable(cmd[1]) == 1 then
					vim.lsp.enable(name)
				end
			end

			-- Congifure LSP linting, formatting, diagnostics, and code actions
			local formatting = null_ls.builtins.formatting
			local diagnostics = null_ls.builtins.diagnostics
			local code_actions = null_ls.builtins.code_actions


			null_ls.setup({
				border = "rounded",
				sources = {
					-- formatting
					formatting.prettier,
					formatting.stylua,
					formatting.ocamlformat.with({
						condition = function()
							return vim.fn.executable("ocamlformat") == 1
						end,
					}),

          -- TODO: add these eslint sections back in!
					-- diagnostics
					-- diagnostics.eslint_d.with({
					-- 	condition = function(utils)
					-- 		return utils.root_has_file({ ".eslintrc.js", ".eslintrc.cjs", ".eslintrc.json" })
					-- 	end,
					-- }),

					-- code actions
					-- code_actions.eslint_d.with({
					-- 	condition = function(utils)
					-- 		return utils.root_has_file({ ".eslintrc.js", ".eslintrc.cjs", ".eslintrc.json" })
					-- 	end,
					-- }),
				},
			})

			-- Configure borderd for LspInfo ui
			require("lspconfig.ui.windows").default_options.border = "rounded"

			-- Configure diagostics border
			vim.diagnostic.config({
				float = {
					border = "rounded",
				},
			})
		end,
	},
}
