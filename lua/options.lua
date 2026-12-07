vim.opt.wrap = true
vim.opt.linebreak = true

-- Enable relative line numbers
vim.opt.nu = true
vim.opt.rnu = true

-- Set tabs to 2 spaces
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true

-- Enable auto indenting and set it to spaces
vim.opt.smartindent = true
vim.opt.autoindent = true
vim.opt.shiftwidth = 2

-- Enable smart indenting (see https://stackoverflow.com/questions/1204149/smart-wrap-in-vim)
vim.opt.breakindent = true

-- Enable incremental searching
vim.opt.incsearch = true
vim.opt.hlsearch = true

-- Set leader key to space
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Better splitting
vim.opt.splitbelow = true
vim.opt.splitright = true

-- Enable mouse mode
vim.opt.mouse = "a"

-- Enable ignorecase + smartcase for better searching
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Decrease updatetime to 200ms
vim.opt.updatetime = 50

-- Set completeopt to have a better completion experience
vim.opt.completeopt = { "menuone", "noinsert", "noselect" }

-- Enable persistent undo history
vim.opt.undofile = true

-- Enable 24-bit color
vim.opt.termguicolors = true

-- Enable the sign column to prevent the screen from jumping
vim.opt.signcolumn = "yes"

local env = vim.env
local forward_clipboard = env.REX_SESSION
    or env.TERM == "xterm-rex"
    or env.SSH_TTY
    or env.SSH_CONNECTION
    or env.TERMUX_VERSION
local has_osc52, osc52 = pcall(require, "vim.ui.clipboard.osc52")

if forward_clipboard and has_osc52 then
    local send = osc52.copy "+"
    local latest = { {}, "v" }
    local function copy(lines, regtype)
        latest = { lines, regtype:sub(1, 1) }
        send(lines)
    end

    -- Use Rex's terminal clipboard for both explicit clipboard registers.
    -- Paste from the last local copy to avoid an OSC 52 read request.
    local function paste()
        return latest
    end
    vim.g.clipboard = {
        name = "OSC 52",
        copy = { ["+"] = copy, ["*"] = copy },
        paste = { ["+"] = paste, ["*"] = paste },
    }
    vim.opt.clipboard = ""

    -- Forward yanks while keeping normal deletes and puts in Neovim's registers.
    vim.api.nvim_create_autocmd("TextYankPost", {
        group = vim.api.nvim_create_augroup("TerminalClipboard", { clear = true }),
        callback = function()
            local yank = vim.v.event
            if yank.operator ~= "y" or yank.regname == "_" or yank.regname == "+" or yank.regname == "*" then
                return
            end

            local lines = yank.regcontents
            if yank.regtype == "V" then
                lines[#lines + 1] = ""
            end
            copy(lines, yank.regtype)
        end,
    })
else
    vim.opt.clipboard = "unnamed,unnamedplus"
end

-- Enable cursor line highlight
vim.opt.cursorline = true

-- Set fold settings
-- These options were reccommended by nvim-ufo
-- See: https://github.com/kevinhwang91/nvim-ufo#minimal-configuration
vim.opt.foldcolumn = "0"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true

-- Always keep 8 lines above/below cursor unless at start/end of file
vim.opt.scrolloff = 8

-- Place a column line
vim.opt.colorcolumn = "120"

-- Always show the sign column
vim.opt.signcolumn = "yes"

-- Disable vim-kitty-navigator default mappings
-- vim.g.kitty_navigator_no_mappings = 1

vim.opt.guicursor = {
    "n-v-c:block", -- Normal, visual, command-line: block cursor
    "i-ci-ve:ver25", -- Insert, command-line insert, visual-exclude: vertical bar cursor with 25% width
    "r-cr:hor20", -- Replace, command-line replace: horizontal bar cursor with 20% height
    "o:hor50", -- Operator-pending: horizontal bar cursor with 50% height
    "a:blinkwait700-blinkoff400-blinkon250", -- All modes: blinking settings
    "sm:block-blinkwait175-blinkoff150-blinkon175", -- Showmatch: block cursor with specific blinking settings
}
