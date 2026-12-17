-- ───────────────────────────────────────────────────────────
-- 🎨 material theme settings
--   Applied automatically right before material loads (uia/themes/common.lua),
--   at startup or with :colorscheme material. Status line, indent guides and
--   transparency for every theme: uia/themes/common.lua
-- ───────────────────────────────────────────────────────────

local opt = vim.opt
local g = vim.g

-- ───────────────────────────────────────────────────────────
-- Set theme
-- ───────────────────────────────────────────────────────────
-- g.material_style = "palenight"

require('material').setup({

    contrast = {
        terminal = false,            -- Enable contrast for the built-in terminal
        sidebars = false,            -- Enable contrast for sidebar-like windows ( for example Nvim-Tree )
        floating_windows = false,    -- Enable contrast for floating windows
        cursor_line = true,          -- Enable darker background for the cursor line
        lsp_virtual_text = false,    -- Enable contrasted background for lsp virtual text
        non_current_windows = false, -- Enable contrasted background for non-current windows
        filetypes = {},              -- Specify which filetypes get the contrasted (darker) background
    },

    styles = { -- Give comments style such as bold, italic, underline etc.
        comments = { --[[ italic = true ]] },
        strings = { --[[ bold = true ]] },
        keywords = { --[[ underline = true ]] },
        functions = { --[[ bold = true, undercurl = true ]] },
        variables = {},
        operators = {},
        types = {},
    },

    plugins = { -- Uncomment the plugins that you use to highlight them
        -- Available plugins:
        -- "coc",
        -- "colorful-winsep",
        -- "dap",
        -- "dashboard",
        -- "eyeliner",
        -- "fidget",
        -- "flash",
        -- "gitsigns",
        -- "harpoon",
        -- "hop",
        -- "illuminate",
        -- "indent-blankline",
        -- "lspsaga",
        -- "mini",
        -- "neogit",
        -- "neotest",
        "neo-tree",
        -- "neorg",
        -- "noice",
        -- "nvim-cmp",
        -- "nvim-navic",
        -- "nvim-tree",
        -- "nvim-web-devicons",
        -- "rainbow-delimiters",
        -- "sneak",
        -- "telescope",
        -- "trouble",
        -- "which-key",
        -- "nvim-notify",
    },

    disable = {
        -- true: don't let material change the cursor shape (it forces a block in
        -- normal mode on every :colorscheme material); ours is in core/commands/auto_commands.lua
        colored_cursor = true,
        borders = false,        -- Disable borders between vertically split windows
        background = true,      -- Transparent: use the terminal's (iTerm2 blurred) background
        term_colors = false,    -- Prevent the theme from setting terminal colors
        eob_lines = false       -- Hide the end-of-buffer lines
    },

    high_visibility = {
        lighter = false, -- Enable higher contrast text for lighter style
        darker = false   -- Enable higher contrast text for darker style
    },

    -- lualine_style = "stealth", -- Lualine style ( can be 'stealth' or 'default' )

    async_loading = true, -- Load parts of the theme asynchronously for faster startup (turned on by default)

    custom_colors = function()
        local colors = require('material.colors')
        -- colors.editor.bg = "#252525"
        -- colors.main.purple = "#6b0000"
        colors.editor.line_numbers = "#a6f7eb"
        -- colors.lsp.error = "#SOME_COLOR"
    end,                    -- If you want to override the default colors, set this to a function

    -- Overwrite highlights with your own. Grey search matches (uia/themes/common.lua):
    -- must be here, material sets its own search colours after the theme switch
    custom_highlights = require("uia.themes.common").search_highlights,
})

