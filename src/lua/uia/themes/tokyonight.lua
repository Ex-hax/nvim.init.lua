-- ───────────────────────────────────────────────────────────
-- 🎨 tokyonight theme settings (same look-and-feel choices as material)
--   Applied automatically right before tokyonight loads (uia/themes/common.lua):
--     try it live:     :colorscheme tokyonight
--     make it default: init.lua → require("uia.themes.common").use("tokyonight")
-- ───────────────────────────────────────────────────────────

require("tokyonight").setup({
    style = "night", -- "storm", "moon", "night" or "day"

    -- Transparent: use the terminal's (iTerm2 blurred) background
    transparent = true,
    styles = {
        -- Plain text like material (tokyonight makes comments/keywords italic by default)
        comments = { italic = false },
        keywords = { italic = false },
        functions = {},
        variables = {},
        sidebars = "transparent", -- file tree, help, …
        floats = "transparent",   -- popups (hints, :Lazy, …) too, like material
    },

    on_highlights = function(hl, c)
        -- Same line-number colour as material (colors.editor.line_numbers)
        hl.LineNr = { fg = "#a6f7eb" }
        -- Darker background for the cursor line (material: contrast.cursor_line)
        hl.CursorLine = { bg = c.bg_highlight }
    end,
})
