-- ───────────────────────────────────────────────────────────
-- 📌 Bootstrap lazy.nvim
-- ───────────────────────────────────────────────────────────
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo(
            { { "Failed to clone lazy.nvim:\n", "ErrorMsg" }, { out, "WarningMsg" }, { "\nPress any key to exit..." } },
            true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end
vim.opt.rtp:prepend(lazypath)

-- Leader key must be set BEFORE lazy.nvim loads: plugin shortcuts written as
-- <leader>… (diffview <leader>gd, Claude <leader>ac, …) are created right away
-- with whatever the leader is at that moment (otherwise the default "\").
vim.g.mapleader = " "

-- ───────────────────────────────────────────────────────────
-- 🔧 Core Configurations
-- ───────────────────────────────────────────────────────────
require("core.plugins") -- Plugin setup & lazy loading
require("core.options") -- General settings (line numbers, search, etc.)
require("core.keymaps") -- Keybindings
require("core.diagnostic")
require("core.commands.__init__")
require("core.update_alert") -- one-line "plugin updates available" (after login)

-- ───────────────────────────────────────────────────────────
-- 🎨 UI & Appearance
-- ───────────────────────────────────────────────────────────
-- Default theme: "material" or "tokyonight" (settings in uia/themes/<name>.lua).
-- Switching live with :colorscheme tokyonight keeps the same transparent look.
require("uia.themes.common").use("material")

-- ───────────────────────────────────────────────────────────
-- 🔧 Custom dashboard
-- ───────────────────────────────────────────────────────────
require("uia.alpha_dashboard")      -- Custom dashboard

-- ───────────────────────────────────────────────────────────
-- 🎨 Widget
-- ───────────────────────────────────────────────────────────
require("uia.widget._hlslens")      -- Enhanced search highlighting
require("uia.widget._scrollbar")    -- Scrollbar for visual navigation
require("uia.widget.file_explorer") -- neo-tree settings
require("uia.widget._tab")          -- File buffer tab

-- ───────────────────────────────────────────────────────────
-- 🤖 Language Features & Autocompletion
-- ───────────────────────────────────────────────────────────
require("lang._cmp")       -- Autocomplete setup
require("lang.treesitter") -- Syntax highlighting
require("lang.mason_lsp")  -- mason lsp
require("lang.lsp")        -- LSP (Uncomment if using)
require("lang.comment")    -- Comment/Uncomment code
require("lang.format")     -- Formatter & linter (SQL: sqlfluff)
require("lang.database")   -- SQL autocomplete from the database + schema sidebar

-- ───────────────────────────────────────────────────────────
-- 🔎 Code Navigation & Search
-- ───────────────────────────────────────────────────────────
require("navsearch._telescope") -- Fuzzy finder

-- ───────────────────────────────────────────────────────────
-- 🛠️ Development Tools
-- ───────────────────────────────────────────────────────────
require("devtools.git")      -- Git integration
