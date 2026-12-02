local add = vim.pack.add
local now_if_args, later = Config.now_if_args, Config.later

now_if_args(function()
    -- Define hook to update tree-sitter parsers after plugin is updated
    local ts_update = function()
        vim.cmd("TSUpdate")
    end
    Config.on_packchanged("nvim-treesitter", { "update" }, ts_update, ":TSUpdate")

    add({
        "https://github.com/nvim-treesitter/nvim-treesitter",
        "https://github.com/neovim/nvim-lspconfig",
        "https://github.com/stevearc/conform.nvim",
        "https://github.com/saghen/blink.lib",
        "https://github.com/saghen/blink.cmp",
        "https://github.com/zbirenbaum/copilot.lua",
        "https://github.com/copilotlsp-nvim/copilot-lsp",
        "https://github.com/saghen/blink.indent",
    })

    -- Configure tree-sitter (main branch doesn't install parsers automatically).
    -- lua, vim, vimdoc, markdown and query are bundled with Neovim.
    require("nvim-treesitter").install({
        "bash",
        "c",
        "cmake",
        "cpp",
        "javascript",
        "json",
        "python",
        "rust",
        "toml",
        "tsx",
        "typescript",
        "vhdl",
    })

    local ts_start = function(args)
        local ft = vim.bo[args.buf].filetype
        local lang = vim.treesitter.language.get_lang(ft)

        if lang and vim.treesitter.language.add(lang) then
            vim.treesitter.start(args.buf, lang)
        end
    end
    Config.new_autocmd("FileType", nil, ts_start, "Start tree-sitter")

    -- lsp setup
    vim.lsp.enable({
        "lua_ls",
        "clangd",
        "ty",
        "ruff",
        "vhdl_ls",
        "speja",
        "tsc",
        "oxlint",
        "jsonls",
        "goose",
    })

    -- Configure conform for code format
    require("conform").setup({
        default_format_opts = {
            -- Allow formatting from LSP server if no dedicated formatter is available
            lsp_format = "fallback",
        },
        formatters_by_ft = {
            lua = { "stylua" },
            cpp = { "clang-format" },
            c = { "clang-format" },
            typescript = { "oxfmt" },
        },
    })
    Config.new_autocmd("BufWritePre", "*", function(args)
        require("conform").format({ bufnr = args.buf })
    end, "Format on save")

    -- blink.nvim for autocomplete and signature help
    local cmp = require("blink.cmp")
    cmp.build():pwait()
    cmp.setup()

    -- Copilot setup
    require("copilot").setup({
        nes = {
            enabled = true,
            keymap = {
                accept_and_goto = "<Leader>p",
                accept = false,
                dismiss = "<Esc>",
            },
        },
        suggestion = {
            auto_trigger = true,
        },
    })
end)

later(function()
    add({
        "https://github.com/lewis6991/gitsigns.nvim",
        "https://github.com/stevearc/overseer.nvim",
    })

    -- Gitsigns setup
    require("gitsigns").setup()

    -- Overseer setup
    require("overseer").setup()
end)

later(function()
    -- mini-term.nvim (local development plugin): floating terminal + lazygit integration
    local mini_term_path = vim.fn.expand("~/develop/mini-term.nvim")
    if not vim.uv.fs_stat(mini_term_path) then
        return
    end
    vim.opt.runtimepath:append(mini_term_path)
    -- Startup plugin loading is already over, so source the command definitions manually
    vim.cmd.runtime("plugin/mini-term.lua")
    require("mini-term").setup()
end)
