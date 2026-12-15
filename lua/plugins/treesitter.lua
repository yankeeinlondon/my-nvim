return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		-- On install/update: remove parsers left behind by the old `master`
		-- branch (they shadow the new ones and break queries), then update.
		build = function(plugin)
			for _, dir in ipairs({ "parser", "parser-info" }) do
				vim.fn.delete(plugin.dir .. "/" .. dir, "rf")
			end
			vim.cmd("TSUpdate")
		end,
	},
	{
		"MeanderingProgrammer/treesitter-modules.nvim",
		branch = "main",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
			{
				"nvim-treesitter/nvim-treesitter-textobjects",
				branch = "main",
			},
			{
				-- Autopairs is no longer built into Treesitter; this plugin adds context‑aware pairs
				"windwp/nvim-autopairs",
				opts = {
					check_ts = true,
				},
			},
			{
				-- Autotag for HTML/JSX/TSX – also no longer built into Treesitter
				"windwp/nvim-ts-autotag",
				opts = {},
			},
			{
				-- Optional: incremental selection replacement
				"shushtain/incselect.nvim",
				-- no setup options; map your keybindings here to mimic your old config
				config = function()
					-- these keymaps replicate your old <c-space>/<c-s>/<c-backspace> mappings
					vim.keymap.set({ "n", "x" }, "<C-space>", function()
						return require("incselect").init()
					end, { expr = true, silent = true })
					vim.keymap.set("x", "<C-s>", function()
						return require("incselect").parent()
					end, { expr = true, silent = true })
					vim.keymap.set("x", "<C-BS>", function()
						return require("incselect").undo()
					end, { expr = true, silent = true })
				end,
			},
		},
		opts = {
			ensure_installed = {
				"bash",
				"c",
				"css",
				-- "gleam",
				-- "graphql",
				"html",
				"javascript",
				"json",
				"lua",
				"prisma",
				"typescript",
				"vim",
			},
			auto_install = true,
			highlight = { enable = true },
			indent = {
				enable = true,
				disable = { "ocaml", "ocaml_interface" },
			},
		},
	},
}
