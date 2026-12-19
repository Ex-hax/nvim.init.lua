require("lazy").setup({
    spec = {

        -- Custom dashboard
        { 'goolord/alpha-nvim' },

        -- 📂 File Explorer (configured in uia/widget/file_explorer.lua)
        {
            "nvim-neo-tree/neo-tree.nvim",
            branch = "v3.x",
            dependencies = {
                "nvim-lua/plenary.nvim",
                "MunifTanjim/nui.nvim",
                "nvim-tree/nvim-web-devicons",
            },
        },

        { "akinsho/bufferline.nvim",         dependencies = { "nvim-tree/nvim-web-devicons" } },

        -- 🔠 Icons (Load immediately as other plugins depend on them)
        { "nvim-tree/nvim-web-devicons",     lazy = false },

        -- 🎨 Syntax Highlighting (Lazy load when a buffer is read)
        --   branch "master": the default branch is now "main", a rewrite without
        --   require("nvim-treesitter.configs") (used in lang/treesitter.lua)
        { "nvim-treesitter/nvim-treesitter", branch = "master", build = ":TSUpdate",           event = "BufReadPost" },

        -- Comment
        { "numToStr/Comment.nvim" },

        -- 📝 Auto-completion (Lazy load when inserting text)
        {
            "hrsh7th/nvim-cmp",
            event = "InsertEnter",
            dependencies = {
                "hrsh7th/cmp-nvim-lsp",
                "hrsh7th/cmp-buffer",
                "hrsh7th/cmp-path",
                "hrsh7th/cmp-cmdline",
                "L3MON4D3/LuaSnip",
            }
        },

        -- ⚡ LSP (Lazy load when opening a file with an LSP server)
        {
            "neovim/nvim-lspconfig",
            event = { "BufReadPre", "BufNewFile" }
        },
        {
            "williamboman/mason.nvim",
              
        },
        {
            "williamboman/mason-lspconfig.nvim",
            dependencies = { 
                "neovim/nvim-lspconfig",
                "williamboman/mason.nvim"
            },
        },

        -- 🧹 Formatting & linting (configured in lang/format.lua; SQL uses sqlfluff)
        { "stevearc/conform.nvim" },
        { "mfussenegger/nvim-lint" },

        -- 🛢 Database: table/column autocomplete + schema sidebar (configured in lang/database.lua)
        { "tpope/vim-dadbod",                    lazy = false },
        {
            "kristijanhusak/vim-dadbod-ui",
            dependencies = { "tpope/vim-dadbod" },
            cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
        },
        {
            "kristijanhusak/vim-dadbod-completion",
            dependencies = { "tpope/vim-dadbod" },
            ft = { "sql", "mysql", "plsql" },
            -- Connecting is handled by lang/database.lua: after the file is shown, with a
            -- timeout, one short message on failure and no retry on every keystroke.
            config = function() require("lang.database").setup_completion() end,
        },

        -- 🐞 Debugging (Lazy load when starting a debugging session)
        { "mfussenegger/nvim-dap",         cmd = "DapToggleBreakpoint" },

        -- 🔄 Git Integration (Lazy load when opening a git file)
        { "lewis6991/gitsigns.nvim",       event = "BufRead" },

        -- 🔀 Side-by-side git diff of all changed files + history of a file
        --   <leader>gd  what changed (vs last commit)    <leader>gh  history of this file
        --   <leader>gH  history of the whole repo        <leader>gq  close the diff tab
        --   Inside: Tab / S-Tab next/prev file, - stage/unstage, ]x [x next/prev conflict
        {
            "sindrets/diffview.nvim",
            cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggleFiles" },
            keys = {
                { "<leader>gd", "<cmd>DiffviewOpen<cr>",          desc = "Git diff (changed files)" },
                { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "Git history of this file" },
                { "<leader>gH", "<cmd>DiffviewFileHistory<cr>",   desc = "Git history of the repo" },
                { "<leader>gh", ":DiffviewFileHistory<cr>",       mode = "v", desc = "Git history of selected lines" },
                { "<leader>gq", "<cmd>DiffviewClose<cr>",         desc = "Close git diff" },
            },
            opts = { enhanced_diff_hl = true },
        },

        -- 🔎 Fuzzy Finder (Lazy load when using Telescope)
        { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" }, cmd = "Telescope" },

        -- 🖥️ Terminal (Lazy load when opening ToggleTerm)
        { "akinsho/toggleterm.nvim",       cmd = "ToggleTerm" },

        -- 🎨 Themes (Load Immediately)
        { "marko-cerovac/material.nvim",         lazy = false },
        { "folke/tokyonight.nvim",               lazy = false },

        -- 📊 Status Line (Lazy load when opening Neovim)
        { "nvim-lualine/lualine.nvim",           event = "VimEnter" },

        -- 📏 Indent Guides (Lazy load when opening a file)
        { "lukas-reineke/indent-blankline.nvim", event = "BufReadPost" },

        -- 🔍 hlslens (Lazy load when searching)
        { "kevinhwang91/nvim-hlslens",           event = "CmdlineEnter" },

        -- 📜 Scrollbar (Lazy load when opening a file)
        { "petertriho/nvim-scrollbar",           event = "BufReadPost" },

        -- 🤖 Claude Code (IDE-style integration: chat, diffs, context sync)
        { "folke/snacks.nvim",                   lazy = true },
        {
            "coder/claudecode.nvim",
            dependencies = { "folke/snacks.nvim" },
            config = true,
            cmd = {
                "ClaudeCode", "ClaudeCodeFocus", "ClaudeCodeSelectModel",
                "ClaudeCodeAdd", "ClaudeCodeSend", "ClaudeCodeTreeAdd",
                "ClaudeCodeStatus", "ClaudeCodeStart", "ClaudeCodeStop",
                "ClaudeCodeOpen", "ClaudeCodeClose", "ClaudeCodeDiffAccept",
                "ClaudeCodeDiffDeny", "ClaudeCodeCloseAllDiffs",
            },
            keys = {
                { "<leader>ac", "<cmd>ClaudeCode<cr>",           desc = "Toggle Claude" },
                { "<leader>af", "<cmd>ClaudeCodeFocus<cr>",      desc = "Focus Claude" },
                { "<leader>as", "<cmd>ClaudeCodeSend<cr>",       mode = "v",             desc = "Send selection to Claude" },
                { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept Claude diff" },
                { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>",   desc = "Reject Claude diff" },
            },
        },
    },
    install = { colorscheme = { "material" } }, -- You can change this to "tokyonight"
    -- Check for plugin updates in the background. lazy's own report (a multi-line
    -- list) is off: it opened a "Press ENTER" prompt under the login box and froze
    -- it. core/update_alert.lua shows a one-line alert instead, after login.
    checker = { enabled = true, notify = false },
})
