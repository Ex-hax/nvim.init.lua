-- ───────────────────────────────────────────────────────────
-- 🎨 Shared by every theme (uia/themes/material.lua, uia/themes/tokyonight.lua)
--   • each theme's own settings (transparent, colours) are applied right
--     before it loads — also when switching later with :colorscheme
--   • status line (lualine): full file path, plugin updates, 🛢 database, …
--     no status line under the file tree; re-coloured for the new theme
--   • indent guides
--   • transparent background (the terminal's own, e.g. iTerm2 blur)
--
--   Default theme: init.lua → require("uia.themes.common").use("material")
--   Try another one live:   :colorscheme tokyonight   (or tokyonight-storm, -moon, …)
-- ───────────────────────────────────────────────────────────
local M = {}

-- name prefix → settings file, lualine theme, colour of the "plugin updates" count
local themes = {
    material   = { module = "uia.themes.material", lualine = "material-stealth", accent = "#FFCB6B" },
    tokyonight = { module = "uia.themes.tokyonight", lualine = "tokyonight", accent = "#e0af68" },
}

local function theme_for(colorscheme)
    for prefix, theme in pairs(themes) do
        if colorscheme == prefix or vim.startswith(colorscheme, prefix .. "-") then return theme end
    end
end

-- Backgrounds the themes still paint even in transparent mode
-- (keeps each group's text colour, only removes its background)
local transparent_groups = {
    "Normal", "NormalNC", "SignColumn", "EndOfBuffer", "LineNr", "FoldColumn",
    "NeoTreeNormal", "NeoTreeNormalNC", "NeoTreeEndOfBuffer",
}

local function clear_backgrounds()
    for _, group in ipairs(transparent_groups) do
        local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
        hl.bg, hl.ctermbg = nil, nil
        vim.api.nvim_set_hl(0, group, hl)
    end
end

-- Search matches: white text on grey (same for every theme). material's own
-- is "background colour on white", and with a transparent background that
-- means NO text colour on white: unreadable.
--   Search      every match             dark grey
--   CurSearch   the match under cursor  lighter grey, bold — also while typing /…
-- material also passes these to its custom_highlights (uia/themes/material.lua):
-- it loads some colours a moment AFTER the theme switch, which would undo ours.
local every_match = { fg = "#e5e9f0", bg = "#3e4452" }
local current_match = { fg = "#ffffff", bg = "#646c7d", bold = true }
M.search_highlights = {
    Search = every_match,
    CurSearch = current_match,
    IncSearch = current_match,
    HlSearchNear = current_match,
    HlSearchLensNear = current_match,
}

local function set_search_colors()
    for group, hl in pairs(M.search_highlights) do vim.api.nvim_set_hl(0, group, hl) end
end

local function setup_statusline(theme)
    require('lualine').setup({
        options = {
            theme = theme and theme.lualine or "auto",
            -- No status line under the file tree (only under files)
            disabled_filetypes = { statusline = { "neo-tree" } },
        },
        sections = {
            lualine_c = { { 'filename', path = 2 } }, -- `path = 1` shows relative path
            lualine_x = {
                -- 🔄 number of plugin updates available (only when there are some) → :Lazy update
                {
                    function() return require("lazy.status").updates() end,
                    cond = function() return require("lazy.status").has_updates() end,
                    color = { fg = theme and theme.accent or "#e0af68" },
                },
                -- 🛢 database connection of this SQL file (lang/database.lua)
                function() return require("lang.database").statusline() end,
                'encoding', 'fileformat', 'filetype',
            },
        },
    })
end

local group = vim.api.nvim_create_augroup("theme_common", { clear = true })

-- Before a theme loads: apply its settings (once), e.g. transparent = true
vim.api.nvim_create_autocmd("ColorSchemePre", {
    group = group,
    callback = function(ev)
        local theme = theme_for(ev.match)
        if theme then require(theme.module) end
    end,
})

-- After any theme loads: transparent backgrounds + matching status line colours
vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function(ev)
        clear_backgrounds()
        set_search_colors()
        setup_statusline(theme_for(ev.match))
    end,
})

-- Load the default theme (called from init.lua)
function M.use(colorscheme)
    require("ibl").setup {
        -- indent = { char = "│" }, -- Change to '┆' or '¦' if you prefer
        scope = { enabled = true } -- Enables function-level guides
    }
    vim.cmd.colorscheme(colorscheme)
end

return M
