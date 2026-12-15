-- Tools Mason should keep installed on every host.
-- Formatters are used by conform.nvim.
local tools = {
    -- LSP servers
    "lua-language-server",
    "vim-language-server",
    "bash-language-server",
    "css-lsp",
    "dockerfile-language-server",
    "html-lsp",
    "json-lsp",
    "pyright",
    "rust-analyzer",
    "svelte-language-server",
    "taplo",
    "typescript-language-server",
    "yaml-language-server",
    -- Linters (used by nvim-lint)
    "htmlhint",
    "markdownlint",
    "oxlint",
    -- Formatters
    "prettier",
    "prettierd",
    "stylua",
    "shfmt",
    -- "isort",
    -- "black",
    "yamlfmt",
}

-- System programs Mason needs to install a tool. If one is missing on a host,
-- skip that tool there instead of retrying (and erroring) on every startup.
local npm_tools = {
    "vim-language-server",
    "bash-language-server",
    "css-lsp",
    "dockerfile-language-server",
    "html-lsp",
    "json-lsp",
    "markdownlint",
    "pyright",
    "svelte-language-server",
    "typescript-language-server",
    "yaml-language-server",
    "htmlhint",
    "oxlint",
    "prettier",
    "prettierd",
}
local requires = { stylua = { "unzip" } }
for _, name in ipairs(npm_tools) do
    requires[name] = { "npm" }
end

local function installable_tools()
    local ok, skipped = {}, {}
    for _, name in ipairs(tools) do
        local missing = vim.tbl_filter(function(exe)
            return vim.fn.executable(exe) == 0
        end, requires[name] or {})
        if #missing == 0 then
            table.insert(ok, name)
        else
            table.insert(skipped, ("%s (needs %s)"):format(name, table.concat(missing, ", ")))
        end
    end
    return ok, skipped
end

return {
    "williamboman/mason.nvim",
    dependencies = {
        "williamboman/mason-lspconfig.nvim",
        "WhoIsSethDaniel/mason-tool-installer.nvim",
    },
    config = function()
        require("mason").setup {
            ui = {
                border = "rounded",
            },
        }

        local ensure_installed, skipped = installable_tools()
        require("mason-tool-installer").setup {
            ensure_installed = ensure_installed,
        }

        -- Skipped tools are reported on demand rather than at every startup.
        vim.api.nvim_create_user_command("MasonSkipped", function()
            if #skipped == 0 then
                vim.notify("Mason: no tools skipped on this host", vim.log.levels.INFO)
            else
                vim.notify(
                    "Mason skipped (missing system programs):\n  " .. table.concat(skipped, "\n  "),
                    vim.log.levels.WARN
                )
            end
        end, { desc = "List Mason tools skipped because a system program is missing" })
    end,
}
