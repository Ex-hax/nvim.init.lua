local cmp = require("cmp")
cmp.setup({
    mapping = {
        ["<C-Space>"] = cmp.mapping.complete(),
        ["<CR>"] = cmp.mapping.confirm({ behavior = cmp.ConfirmBehavior.Insert, select = true }),
        ["<C-g>"] = cmp.mapping.select_next_item { behavior = cmp.SelectBehavior.Insert },
        ["<C-t>"] = cmp.mapping.select_prev_item { behavior = cmp.SelectBehavior.Insert },
        ["<C-e>"] = cmp.mapping.abort(),
    },
    sources = {
        { name = "nvim_lsp" },
        { name = "buffer" },
        { name = "path" },
    },
})

-- Command line hints: a list pops up while you type after ":" (commands, then
-- their arguments: file paths, session names, …) and after "/" "?" (words in the file).
--   Ctrl-g / Ctrl-t   next / previous hint (fills it in; same keys as in insert mode)
--   Tab / Shift-Tab   same           Ctrl-n / Ctrl-p   same
--   Ctrl-e            close the list
--   Enter             runs the command line as it is
local function cmdline_move(select)
    return cmp.mapping(function(fallback)
        if cmp.visible() then select({ behavior = cmp.SelectBehavior.Insert }) else fallback() end
    end, { "c" })
end
cmp.setup.cmdline(":", {
    mapping = cmp.mapping.preset.cmdline({
        ["<C-g>"] = cmdline_move(cmp.select_next_item),
        ["<C-t>"] = cmdline_move(cmp.select_prev_item),
    }),
    sources = cmp.config.sources({ { name = "path" } }, { { name = "cmdline" } }),
    matching = { disallow_symbol_nonprefix_matching = false },
})

-- SQL: table / column names from the file's database first (lang/database.lua)
cmp.setup.filetype({ "sql", "mysql", "plsql" }, {
    sources = {
        { name = "vim-dadbod-completion" },
        { name = "nvim_lsp" },
        { name = "buffer" },
    },
})
