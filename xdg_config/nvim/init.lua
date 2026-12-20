-- jedn neovim config

--- Set vim option convenience helper
local function setopt(optname, val)
    vim.opt[optname] = val
    return nil
end

--- Set keymap
local function setkmap(modestr, key, mapping)
    return vim.keymap.set(modestr, key, mapping)
end

--- Set keymap in normal mode
local function setkmap_n(key, mapping)
    return setkmap("n", key, mapping)
end

--- Github URL helper
local function github(name)
    return { src = ("https://github.com/" .. name) }
end

-- Leader key
vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- Some key options
setopt("winborder", "single")
setopt("number", true)
setopt("relativenumber", true)
setopt("signcolumn", "yes")
setopt("cursorline", true)
setopt("termguicolors", true)
setopt("wrap", false)
setopt("clipboard", "unnamedplus")
setopt("scrolloff", 8)
setopt("incsearch", true)
setopt("smartcase", true)
setopt("tabstop", 4)
setopt("expandtab", true)
setopt("shiftwidth", 0)

-- Some general useful keymaps
setkmap_n("<leader>e", function()
    return vim.cmd.edit(vim.fn.expand("%:p:h"))
end)
setkmap_n("<leader>sc", ":nohl<CR>")
setkmap_n("<leader><leader>", "<c-6>")

-- Package selection
vim.pack.add({
    github("nvim-mini/mini.icons"),
    github("nvim-mini/mini.base16"),
    github("nvim-mini/mini.pick"),
    github("stevearc/conform.nvim"),
    github("neovim/nvim-lspconfig"),
    github("romus204/tree-sitter-manager.nvim"),
    github("lukas-reineke/indent-blankline.nvim"),
    github("windwp/nvim-autopairs"),
    github("sainnhe/gruvbox-material"),
    github("catppuccin/nvim"),
    github("rebelot/kanagawa.nvim"),
    github("julienvincent/nvim-paredit"),
    github("olical/conjure"),
})

-- Vim UI2 setup
require("vim._core.ui2").enable({ enable = true, msg = { target = "msg" } })

-- Mini pick setup
local pick = require("mini.pick")
pick.setup({})
setkmap_n("<c-p>", pick.builtin.files)
setkmap_n("<leader>ff", pick.builtin.files)
setkmap_n("<leader>fg", pick.builtin.grep_live)
setkmap_n("<leader>fb", pick.builtin.buffers)

-- LSP setup
vim.lsp.enable({
    "clangd",
    "lua_ls",
    "biome",
    "gopls",
    "html",
    "ruby_lsp",
    "pyright",
    "fennel_ls",
    "zls",
    "fortls",
})

-- Lua language server setup
vim.lsp.config("lua_ls", {
    root_markers = {
        ".nfnl.fnl",
        ".luarc.json",
        ".luarc.jsonc",
        ".luacheckrc",
        ".stylua.toml",
        ".git",
    },
    settings = {
        Lua = {
            diagnostics = { globals = { "vim" } },
            workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
        },
    },
})

-- Diagnostic/LSP remaps
setkmap_n("<leader>d", vim.diagnostic.open_float)
setkmap_n("<leader>lr", ":lsp restart<CR>")

-- Formatting keymap
setkmap_n("<leader>lf", function()
    local conform = require("conform")
    return conform.format({ timeout_ms = 2000 })
end)

-- Formatter setup
local conform = require("conform")
conform.setup({
    formatters = { fprettify = { append_args = { "-i", "4" } } },
    formatters_by_ft = {
        ruby = { "rubocop" },
        eruby = { "erb_format" },
        css = { "biome" },
        html = { "biome" },
        python = { "black" },
        c = { "clang_format" },
        cpp = { "clang_format" },
        lua = { "stylua" },
        fennel = { "fnlfmt" },
        nix = { "alejandra" },
        zig = { "zigfmt" },
        fortran = { "fprettify" },
    },
})

-- Treesitter setup
require("tree-sitter-manager").setup({
    ["ensure-installed"] = { "c", "cpp", "lua", "go", "python", "ruby", "fennel", "zig" },
    highlight = true,
})

-- Autopairs setup
local npairs = require("nvim-autopairs")
local rule = require("nvim-autopairs.rule")
local lisp_fts = { "fennel", "clojure", "scheme", "lisp", "janet" }
npairs.setup({ check_ts = true })
npairs.add_rules({
    rule("(", ")", lisp_fts),
    rule("[", "]", lisp_fts),
    rule("{", "}", lisp_fts),
})

-- IBL Setup
local hooks = require("ibl.hooks")
local ibl = require("ibl")
hooks.register(hooks.type.WHITESPACE, hooks.builtin.hide_first_space_indent_level)
hooks.register(hooks.type.WHITESPACE, hooks.builtin.hide_first_tab_indent_level)
ibl.setup({
    indent = { char = "\226\150\143" },
    scope = { enabled = false },
    exclude = { filetypes = { "fennel", "text" } },
})

-- Conjure setup
vim.g["conjure#mapping#doc_word"] = "gk"
vim.api.nvim_create_autocmd("BufWinEnter", {
    pattern = "conjure-log-*",
    callback = function(ev)
        vim.bo[ev.buf]["buftype"] = "nofile"
        vim.bo[ev.buf]["swapfile"] = false
        vim.bo[ev.buf]["buflisted"] = false
        return nil
    end,
})

local cmd = os.getenv("CONJURE_FENNEL_CMD")
if cmd then
    vim.g["conjure#filetype#fennel"] = "conjure.client.fennel.stdio"
    vim.g["conjure#client#fennel#stdio#command"] = cmd
end

-- Autosave etc
vim.g.zig_fmt_autosave = 0

-- Colourscheme
return vim.cmd.colorscheme("catppuccin-frappe")
