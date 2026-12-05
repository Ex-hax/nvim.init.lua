-- ───────────────────────────────────────────────────────────
-- 🔄 Plugin update alert (replaces lazy.nvim's own startup list)
--
--   lazy.nvim checks for plugin updates in the background (core/plugins.lua),
--   but its own report is a multi-line list that opens a "Press ENTER" prompt
--   (under the login box that froze Neovim). Instead:
--     • one short line, e.g.  🔄 3 plugin updates available: gitsigns.nvim, … — :Lazy update
--       (one line never needs "Press ENTER"; shown again only when NEW updates appear;
--        waits while the login box is open; also kept in :messages)
--     • the status line shows the count (lazy.status, in uia/themes/material.lua)
-- ───────────────────────────────────────────────────────────

local alerted = {} -- plugin names already announced this session

local function login_open()
    local ok, auth = pcall(require, "core.session.authenticate")
    return ok and auth.is_active and auth.is_active()
end

local function check()
    if login_open() then return end -- try again on the next tick
    local ok, checker = pcall(require, "lazy.manage.checker")
    if not ok then return end
    local new = vim.tbl_filter(function(name) return not alerted[name] end, checker.updated)
    if #new == 0 then return end
    for _, name in ipairs(new) do alerted[name] = true end

    local total = #checker.updated
    local text = ("🔄 %d plugin update%s available: %s — :Lazy update"):format(
        total, total == 1 and "" or "s", table.concat(checker.updated, ", "))
    local room = math.max(vim.v.echospace - 1, 20)
    if vim.fn.strdisplaywidth(text) > room then
        -- shorten the plugin list, keep the ":Lazy update" hint at the end
        local tail = "… — :Lazy update"
        text = vim.fn.strcharpart(text, 0, room - vim.fn.strdisplaywidth(tail)) .. tail
    end
    vim.api.nvim_echo({ { text, "DiagnosticInfo" } }, true, {})
end

local timer = vim.uv.new_timer()
-- Look every 5 s (just reads lazy's list, no network; lazy itself re-checks hourly),
-- so the alert shows within seconds of logging in or of lazy finding updates
timer:start(5000, 5000, vim.schedule_wrap(check))
