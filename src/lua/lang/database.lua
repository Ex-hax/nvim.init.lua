-- ───────────────────────────────────────────────────────────
-- 🛢  Database: table / column names while writing SQL
--     (vim-dadbod + vim-dadbod-ui + vim-dadbod-completion)
--
--   Databases: DWS (via psql), MSSQL (via sqlcmd), MySQL (via mysql)
--
--   Autocomplete   in .sql files: type  schema.  →  tables,  table. / alias.  →  columns
--   <leader>db     toggle the database sidebar (connections → schemas → tables → columns)
--   <leader>dc     show the columns of the table under the cursor (popup)
--   :DBUIFindBuffer  choose the connection for this file by hand
--   :DBCompletionClearCache  re-read table / column names (after someone adds a table)
--
--   Connections are added in the sidebar (press A) and saved in
--     /root/.local/share/nvim/db_ui/connections.json   (Docker volume nvim_data, not git)
--   URL format:
--     DWS     postgresql://user:password@host:8000/dbname
--     MSSQL   sqlserver://user:password@host:1433/dbname
--     MySQL   mysql://user:password@host:3306/dbname
--
--   Which file uses which connection: lang/db_folders.lua (not in git, see
--   db_folders.example.lua) maps project folders to connection names.
--   The connection of the current file shows in the status line (🛢 name).
-- ───────────────────────────────────────────────────────────

local M = {}

local SQL_FILETYPES = { "sql", "mysql", "plsql" }

-- Keep connections and saved queries in the nvim_data volume (survives rebuilds).
-- The plugin's default (~/.local/share/db_ui) is outside the volume → lost on recreate.
vim.g.db_ui_save_location = vim.fn.stdpath("data") .. "/db_ui"
vim.g.db_ui_execute_on_save = 0      -- saving a query file must NOT run it (lookup only)
vim.g.db_ui_use_postgres_views = 0   -- DWS has no pg_matviews; the sidebar query would fail
vim.g.db_ui_use_nerd_fonts = 1
vim.g.db_ui_show_database_icon = 1
vim.g.db_ui_win_position = "right"   -- left side is neo-tree
vim.g.db_ui_winwidth = 40
vim.g.db_ui_force_echo_notifications = 1

-- Give up connecting after 5 s (e.g. VPN off). Reading table names blocks
-- Neovim while it connects, so a long network timeout would freeze it.
--   (MySQL: connect-timeout in /etc/mysql/conf.d/client-timeout.cnf, see Dockerfile)
vim.env.PGCONNECT_TIMEOUT = "5"
vim.env.SQLCMDLOGINTIMEOUT = "5"

-- ── Connections by name ───────────────────────────────────
-- name → url, from the sidebar's saved connections and g:dbs
local function connections()
    local list = {}
    local file = vim.g.db_ui_save_location .. "/connections.json"
    if vim.fn.filereadable(file) == 1 then
        local ok, saved = pcall(vim.json.decode, table.concat(vim.fn.readfile(file), "\n"))
        if ok and type(saved) == "table" then
            for _, c in ipairs(saved) do list[c.name] = c.url end
        end
    end
    local g = vim.g.dbs
    if type(g) == "table" then
        for k, v in pairs(g) do
            if type(k) == "number" then list[v.name] = v.url else list[k] = v end
        end
    end
    return list
end

-- ── Folder rules: which connection a file uses ────────────
local function folder_rules()
    package.loaded["lang.db_folders"] = nil -- re-read after edits
    local ok, rules = pcall(require, "lang.db_folders")
    return (ok and type(rules) == "table") and rules or {}
end

-- Connection name for a file path: the rule with the longest matching folder
local function rule_for(path)
    local best, best_len = nil, -1
    for folder, name in pairs(folder_rules()) do
        folder = vim.fs.normalize(vim.fn.expand(folder)):gsub("/$", "")
        if (path == folder or vim.startswith(path, folder .. "/")) and #folder > best_len then
            best, best_len = name, #folder
        end
    end
    return best
end

-- Connections that failed this session: don't retry (and freeze) on every file. :DBRefresh retries.
local failed = {}

local function report_failure(name, err)
    -- keep the DB's own message, e.g. "Access denied" / "timeout expired"
    local msg = tostring(err):match("DB exec error: (.*)") or tostring(err)
    msg = vim.trim((msg:gsub("[^\n]*Using a password on the command line[^\n]*\n?", ""))):match("[^\n]*")
    vim.notify("🛢 Can't connect to " .. name .. ": " .. msg .. "  (VPN? then :DBRefresh)",
        vim.log.levels.WARN)
end

-- Read the table / column names for a buffer (once per connection; cached by the plugin).
-- The plugin's own "on FileType" loader is removed (core/plugins.lua) so this is the
-- only place it happens: after the file is shown, and errors become one short message.
local function load_completion(buf)
    vim.schedule(function()
        -- (the plugin's flag, not exists('*...#fetch'): that's 0 until its autoload file is read)
        if not vim.api.nvim_buf_is_valid(buf) or vim.g.vim_dadbod_completion_loaded == nil then
            return
        end
        local name, url = vim.b[buf].db_name, vim.b[buf].db
        if failed[url] then return end
        vim.api.nvim_echo({ { "🛢 Connecting to " .. name .. "...", "DiagnosticInfo" } }, false, {})
        vim.cmd("redraw")
        local ok, err = pcall(vim.fn["vim_dadbod_completion#fetch"], buf)
        if ok then
            vim.api.nvim_echo({ { "" } }, false, {})
        else
            failed[url] = true
            report_failure(name, err)
        end
    end)
end

local warned = {} -- missing connection names already reported

-- Give a SQL buffer its connection from the folder rules. Runs on open and every
-- time you enter the buffer, so edits to db_folders.lua or to a connection's URL
-- apply to files that are already open. A connection chosen by hand
-- (:DBUIFindBuffer, or a b:db set yourself) is left alone.
local function attach(buf)
    local b = vim.b[buf]
    if b.dbui_db_key_name or (b.db and not b.db_name) then return end
    local path = vim.api.nvim_buf_get_name(buf)
    if path == "" then return end
    local name = rule_for(vim.fs.normalize(path))
    local url = name and connections()[name]
    if name and not url and not warned[name] then
        warned[name] = true
        vim.notify("🛢 db_folders.lua: no connection named '" .. name .. "' (add it in :DBUI)",
            vim.log.levels.WARN)
    end
    if url == b.db then return end -- unchanged (or still none)
    b.db = url
    b.db_name = url and name or nil
    if url then load_completion(buf) end -- reads the table / column names (once per connection)
end

local group = vim.api.nvim_create_augroup("db_folders", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = SQL_FILETYPES,
    callback = function(ev) attach(ev.buf) end,
})
vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function(ev)
        if vim.tbl_contains(SQL_FILETYPES, vim.bo[ev.buf].filetype) then attach(ev.buf) end
    end,
})

-- Connection of a buffer: its key for `failed` and a display name (nil, nil if none)
local function buffer_conn(buf)
    local b = vim.b[buf]
    if b.db then return b.db, b.db_name or "custom" end
    if b.dbui_db_key_name then
        return b.dbui_db_key_name, (b.dbui_db_key_name:gsub("_[^_]+$", "")) -- "dws-prod_file" → "dws-prod"
    end
end

-- Guard the autocomplete source (called when the plugin loads, core/plugins.lua).
-- Without this, the plugin reconnects on every keystroke while a connection is
-- down, each time showing a long error.
function M.setup_completion()
    pcall(vim.api.nvim_del_augroup_by_name, "vim_dadbod_completion") -- its own connect-on-open
    local src = require("vim_dadbod_completion").nvim_cmp_source
    local complete = src.complete
    function src:is_available()
        local key = buffer_conn(0)
        return key ~= nil and not failed[key]
    end
    function src:complete(params, callback)
        local ok, err = pcall(complete, self, params, callback)
        if not ok then
            local key, name = buffer_conn(0)
            if key then failed[key] = true end
            report_failure(name or "database", err)
            callback({ items = {}, isIncomplete = false })
        end
    end
end

-- Retry failed connections and re-read table / column names (e.g. after a new table)
vim.api.nvim_create_user_command("DBRefresh", function()
    failed = {}
    warned = {}
    attach(vim.api.nvim_get_current_buf()) -- pick up edited rules / connection URLs
    if vim.g.vim_dadbod_completion_loaded == nil then return end
    -- clears the cache and reconnects the current SQL buffer
    local ok, err = pcall(vim.fn["vim_dadbod_completion#clear_cache"])
    if ok then
        vim.notify("🛢 Table / column names reloaded")
    else
        local key, name = buffer_conn(0)
        failed[key or ""] = true
        report_failure(name or "database", err)
    end
end, { desc = "Reconnect + re-read database table/column names" })

-- ── Status line: 🛢 connection of this file (⚠ = can't connect) ──
function M.statusline()
    local key, name = buffer_conn(0)
    if not key then return "" end
    return "🛢 " .. name .. (failed[key] and " ⚠" or "")
end

-- ── Columns of the table under the cursor ─────────────────
local function buffer_url()
    if vim.b.db then return vim.b.db end
    if vim.b.dbui_db_key_name then
        local info = vim.fn["db_ui#get_conn_info"](vim.b.dbui_db_key_name)
        return info.url
    end
end

-- Query in a form each client prints as plain "a<TAB>b" rows
local function query_argv(url, sql)
    local scheme = url:match("^(%w+):")
    local argv = vim.fn["db#adapter#call"](url, "interactive", { url }, {})
    if scheme == "postgresql" or scheme == "postgres" then
        return vim.list_extend(argv, { "--no-psqlrc", "-tA", "-F", "\t", "-c", sql })
    elseif scheme == "sqlserver" then
        return vim.list_extend(argv, { "-h", "-1", "-W", "-s", "\t", "-Q", "SET NOCOUNT ON; " .. sql })
    elseif scheme == "mysql" or scheme == "mariadb" then
        return vim.list_extend(argv, { "-N", "-B", "-e", sql })
    end
end

function M.peek_columns()
    local url = buffer_url()
    if not url then
        vim.notify("🛢 This file has no database connection (:DBUIFindBuffer or db_folders.lua)",
            vim.log.levels.WARN)
        return
    end
    -- word under cursor, with an optional schema: dwh.orders / "dwh"."orders" / [dbo].[orders]
    local word = vim.fn.expand("<cWORD>"):gsub('[%"`%[%]]', ""):match("[%w_]+%.?[%w_]*")
    if not word then return end
    local schema, tbl = word:match("^([%w_]+)%.([%w_]+)$")
    tbl = tbl or word:gsub("%.$", "")
    local function lit(s) return "'" .. s:gsub("'", "''") .. "'" end
    local sql = "SELECT column_name, data_type FROM information_schema.columns WHERE table_name = "
        .. lit(tbl) .. (schema and (" AND table_schema = " .. lit(schema)) or "")
        .. " ORDER BY table_schema, ordinal_position"
    local argv = query_argv(url, sql)
    if not argv then
        vim.notify("🛢 Column popup not supported for this database type", vim.log.levels.WARN)
        return
    end
    vim.api.nvim_echo({ { "🛢 Columns of " .. word .. "...", "DiagnosticInfo" } }, false, {})
    vim.system(argv, { text = true }, vim.schedule_wrap(function(res)
        vim.api.nvim_echo({ { "" } }, false, {})
        if res.code ~= 0 then
            vim.notify("🛢 " .. vim.trim(res.stderr ~= "" and res.stderr or res.stdout), vim.log.levels.ERROR)
            return
        end
        local rows = {}
        for line in res.stdout:gmatch("[^\r\n]+") do
            local col, typ = line:match("^%s*([^\t]-)%s*\t%s*(.-)%s*$")
            if col and col ~= "" then table.insert(rows, { col, typ }) end
        end
        if #rows == 0 then
            vim.notify("🛢 No table '" .. word .. "' found (or no permission)", vim.log.levels.WARN)
            return
        end
        local w = 0
        for _, r in ipairs(rows) do w = math.max(w, vim.fn.strdisplaywidth(r[1])) end
        local lines = {}
        for _, r in ipairs(rows) do
            table.insert(lines, r[1] .. string.rep(" ", w - vim.fn.strdisplaywidth(r[1]) + 2) .. r[2])
        end
        vim.lsp.util.open_floating_preview(lines, "text", {
            border = "rounded", title = " 🛢 " .. word .. " ", title_pos = "center",
            max_height = 25, focus_id = "db_columns",
        })
    end))
end

-- ── Keys ──────────────────────────────────────────────────
vim.keymap.set("n", "<leader>db", "<Cmd>DBUIToggle<CR>", { desc = "Database sidebar" })
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("db_keys", { clear = true }),
    pattern = SQL_FILETYPES,
    callback = function(ev)
        vim.keymap.set("n", "<leader>dc", M.peek_columns, { buffer = ev.buf, desc = "Columns of table under cursor" })
    end,
})

return M
