-- Which project folder uses which database connection (for SQL autocomplete).
-- Copy to db_folders.lua (NOT committed) and edit:
--
--   cp src/lua/lang/db_folders.example.lua src/lua/lang/db_folders.lua
--
--   folder (path inside the container) = connection name (as added in :DBUI)
--
-- A .sql file opened under a folder gets that connection automatically; the
-- most specific (longest) folder wins. For a single file that needs another
-- database, use :DBUIFindBuffer. The current file's connection shows in the
-- status line as 🛢 name.
return {
    -- ["/home/work/dwh-airflow"]          = "dws-prod",
    -- ["/home/work/dwh-airflow/mssql"]    = "erp-mssql",
    -- ["/home/work/web-report"]           = "web-mysql",
}
