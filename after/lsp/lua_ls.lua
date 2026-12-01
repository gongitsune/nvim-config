-- Library paths of plugins installed by vim.pack (their `lua/` dirs give types)
local function plugin_libraries()
    local pack_dir = vim.fn.stdpath("data") .. "/site/pack/core/opt"
    local libs = { vim.env.VIMRUNTIME, "${3rd}/luv/library" }
    vim.list_extend(libs, vim.fn.glob(pack_dir .. "/*/lua", false, true))
    return libs
end

return {
    on_init = function(client)
        -- Respect project-local settings if they exist
        local root = client.workspace_folders and client.workspace_folders[1] and client.workspace_folders[1].name
        if root and (vim.uv.fs_stat(root .. "/.luarc.json") or vim.uv.fs_stat(root .. "/.luarc.jsonc")) then
            return
        end

        client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua or {}, {
            -- Use 'LuaJIT', as it is built into Neovim
            runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
            workspace = {
                checkThirdParty = false,
                -- Neovim runtime + installed plugins
                library = plugin_libraries(),
            },
        })
    end,
    settings = {
        Lua = {
            workspace = {
                -- Don't analyze code from submodules
                ignoreSubmodules = true,
            },
        },
    },
}
