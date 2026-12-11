return {
    "mfussenegger/nvim-lint",
    event = {
        "BufReadPre",
        "BufNewFile",
    },
    config = function()
        local lint = require "lint"

        lint.linters_by_ft = {
            ansible = { "ansible_lint" },
            javascript = { "oxlint" },
            typescript = { "oxlint" },
            javascriptreact = { "oxlint" },
            typescriptreact = { "oxlint" },
            html = { "htmlhint" },
            svelte = { "oxlint" },
            python = { "pylint" },
            protobuf = { "protolint" },
            markdown = { "markdownlint" },
            nix = { "nix" },
            bash = { "shellcheck" },
            plain = { "vale" },
            text = { "vale" },
            yaml = { "yamllint" },
        }

        local function lint_current_buffer()
            local names = lint._resolve_linter_by_ft(vim.bo.filetype)
            local available = vim.tbl_filter(function(name)
                local linter = assert(lint.linters[name], "Unknown linter: " .. name)
                if type(linter) == "function" then
                    linter = linter()
                end
                local command = linter.cmd
                if type(command) == "function" then
                    command = command()
                end
                return vim.fn.executable(command) == 1
            end, names)
            lint.try_lint(available)
        end

        local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })
        vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
            group = lint_augroup,
            callback = lint_current_buffer,
        })

        vim.keymap.set("n", "<leader>l", lint_current_buffer, { desc = "Trigger linting for current file" })

        vim.keymap.set("n", "<C+l>", function()
            local linters = require("lint").get_running()
            if #linters == 0 then
                return "[]"
            end
            return "[] " .. table.concat(linters, ", ")
        end)
    end,
}
