-- vim:foldmethod=marker:foldlevel=0
-- Plugin management with the builtin `vim.pack` (Neovim 0.12+).
-- Update plugins: `:lua vim.pack.update()`; lockfile: nvim-pack-lock.json

local gh = function(repo) return "https://github.com/" .. repo end

local shell
if vim.fn.has("win32") == 1 then
    shell = "powershell.exe"
elseif vim.fn.executable("zsh") == 1 then
    shell = "zsh"
else
    shell = "bash"
end

-- '/usr/bin/nvim-linux-x86_64.appimage --cmd "let g:ai_enabled = v:true"'
local ai_enabled = vim.g.ai_enabled == true

-- {{{ Build hooks (must be registered before vim.pack.add)
vim.api.nvim_create_autocmd("PackChanged", {
    callback = function(ev)
        local name, kind = ev.data.spec.name, ev.data.kind
        if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
            if not ev.data.active then vim.cmd.packadd("nvim-treesitter") end
            pcall(vim.cmd, "TSUpdate")
        end
    end,
})
-- }}}

-- Globals read by plugins at load time
vim.g.vimtex_view_general_options = '-reuse-instance @pdf'

-- {{{ Plugin list
local specs = {
    { src = gh("catppuccin/nvim"), name = "catppuccin" },

    { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
    gh("nvim-treesitter/nvim-treesitter-context"),
    gh("nvim-lualine/lualine.nvim"),
    gh("nvim-tree/nvim-web-devicons"),
    gh("lukas-reineke/indent-blankline.nvim"),

    gh("nvim-lua/plenary.nvim"),
    gh("nvim-telescope/telescope.nvim"),
    { src = gh("nvim-telescope/telescope-live-grep-args.nvim"), version = vim.version.range("^1.0.0") },
    { src = gh("akinsho/toggleterm.nvim"), version = vim.version.range("*") },
    { src = gh("nvim-tree/nvim-tree.lua"), version = vim.version.range("*") },

    gh("terrortylor/nvim-comment"),
    gh("windwp/nvim-autopairs"),
    gh("folke/snacks.nvim"),

    gh("hrsh7th/nvim-cmp"),
    gh("saadparwaiz1/cmp_luasnip"),
    gh("hrsh7th/cmp-nvim-lsp"),
    gh("hrsh7th/cmp-buffer"),
    gh("hrsh7th/cmp-path"),
    gh("hrsh7th/cmp-cmdline"),
    gh("rafamadriz/friendly-snippets"),
    gh("L3MON4D3/LuaSnip"),
    gh("onsails/lspkind.nvim"),
    gh("williamboman/mason.nvim"),
    gh("williamboman/mason-lspconfig.nvim"),
    gh("neovim/nvim-lspconfig"),

    gh("stevearc/conform.nvim"),
    gh("lewis6991/gitsigns.nvim"),
    gh("lervag/vimtex"),

    gh("echasnovski/mini.nvim"),
    gh("MeanderingProgrammer/render-markdown.nvim"),
    gh("selimacerbas/live-server.nvim"),
    gh("selimacerbas/markdown-preview.nvim"),

    gh("kdheepak/lazygit.nvim"),
}

if ai_enabled then
    table.insert(specs, gh("zbirenbaum/copilot.lua"))
end

vim.pack.add(specs, { confirm = false })
-- }}}

-- Colorschemes --
-- {{{ Catppuccin
require("catppuccin").load("frappe")
-- }}}

-- HUD --
-- {{{ Treesitter
require("nvim-treesitter").setup({
    highlight = { enable = true },
    indent = { enable = true },
})
vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
        pcall(vim.treesitter.start, args.buf)
    end,
})
-- }}}
-- {{{ Treesitter_Context
require("treesitter-context").setup({
    enable = true,
    max_lines = 4,
    trim_scope = "outer",
    min_window_height = 0,
    patterns = {
        default = {
            "class", "function", "method", "for", "while", "if",
            "switch", "case", "interface", "struct", "enum",
        },
        tex = { "chapter", "section", "subsection", "subsubsection" },
        haskell = { "adt" },
        rust = { "impl_item" },
        terraform = { "block", "object_elem", "attribute" },
        scala = { "object_definition" },
        vhdl = { "process_statement", "architecture_body", "entity_declaration" },
        markdown = { "section" },
        elixir = {
            "anonymous_function", "arguments", "do_block", "list",
            "map", "tuple", "quoted_content",
        },
        json = { "pair" },
        typescript = { "export_statement" },
        yaml = { "block_mapping_pair" },
    },
    exact_patterns = {},
    zindex = 20,
    mode = "cursor",
    separator = nil,
})
-- }}}
-- {{{ Nvim_Devicons
require("nvim-web-devicons").setup({
    override = {
        zsh = {
            icon = "",
            name = "Zsh",
        },
    },
    color_icons = true,
    default = true,
})
-- }}}
-- {{{ Lualine
require("lualine").setup({
    options = {
        disabled_filetypes = { statusline = {'packer','NvimTree', "Avante", "AvanteInput", "AvanteSelectedFiles"} },
        icons_enabled = true,
        theme = 'auto',
        component_separators = { left = '', right = ''},
        section_separators = { left = '', right = ''},
        always_divide_middle = true,
        globalstatus = false,
        refresh = {
            statusline = 100,
            tabline = 100,
            winbar = 100,
        }
    },
    sections = {
        lualine_a = {'mode'},
        lualine_b = {'branch', 'diff', 'diagnostics'},
        lualine_c = {'filename'},
        lualine_x = {'encoding', 'fileformat', {'filetype', colored = false}},
        lualine_y = {'progress'},
        lualine_z = {'location'}
    },
    inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = {'filename'},
        lualine_x = {'location'},
        lualine_y = {},
        lualine_z = {}
    },
    tabline = {
        lualine_a = {{
            'buffers',
            show_filename_only = true,
            hide_filename_extension = false,
            show_modified_status = true,
            mode = 4, -- 0: name, 1: index, 2: name + index, 3: number, 4: name + number
            max_length = vim.o.columns * 2 / 3,
            filetype_names = {
                TelescopePrompt = 'Telescope',
                dashboard = 'Dashboard',
                packer = 'Packer',
                fzf = 'FZF',
                alpha = 'Alpha'
            },
            symbols = {
                modified = ' ●',
                alternate_file = '',
                directory =  '',
            },
        }},
        lualine_b = {},
        lualine_c = {},
        lualine_x = {},
        lualine_y = {},
        lualine_z = {'tabs'}
    },
    winbar = {},
    inactive_winbar = {},
    extensions = {},
})
-- }}}
-- {{{ indent-blankline
require("ibl").setup({
    scope = {
        show_start = false,
        show_end = false,
        highlight = { "Function", "Label"},
    },
    whitespace = {
        remove_blankline_trail = false,
    },
    exclude = { filetypes = { "txt" } },
})
-- }}}

-- Navigation --
-- {{{ Telescope
do
    local telescope = require("telescope")
    local telescopeConfig = require("telescope.config")

    -- Clona a configuração padrão do ripgrep
    local vimgrep_arguments = { unpack(telescopeConfig.values.vimgrep_arguments) }

    -- Não respeita .gitignore
    table.insert(vimgrep_arguments, "--no-ignore")

    -- Busca em arquivos ocultos/dotfiles
    table.insert(vimgrep_arguments, "--hidden")

    -- Exclui diretórios específicos
    table.insert(vimgrep_arguments, "--glob")
    table.insert(vimgrep_arguments, "!**/.git/*")
    table.insert(vimgrep_arguments, "--glob")
    table.insert(vimgrep_arguments, "!**/venv/*")
    table.insert(vimgrep_arguments, "--glob")
    table.insert(vimgrep_arguments, "!**/.venv/*")

    -- Segue links simbólicos
    table.insert(vimgrep_arguments, "-L")

    telescope.setup({
        defaults = {
            vimgrep_arguments = vimgrep_arguments,
            file_ignore_patterns = {},

            path_display = function(opts, path)
                -- Remove o diretório de busca do path (mostra relativo)
                local cwd = vim.fn.getcwd()
                local relative_path = path:gsub("^" .. cwd .. "/", "")

                local parts = vim.split(relative_path, "/")

                -- Se o path for curto, mostra completo
                if #parts <= 3 then
                    return relative_path
                end

                -- Mostra: primeiro_dir/.../ultimo_dir/arquivo
                local first = parts[1]
                local last_dir = parts[#parts - 1]
                local file = parts[#parts]

                return first .. "/.../" .. last_dir .. "/" .. file
            end,
        },
        pickers = {
            find_files = {
                find_command = { "rg", "--files", "--no-ignore", "--hidden", "--glob", "!**/.git/*", "--glob", "!**/venv/*", "--glob", "!**/.venv/*", "-L" },
            },
        },
    })

    telescope.load_extension("live_grep_args")
end
-- }}}
-- {{{ toggleterm
require("toggleterm").setup({
    direction = "float",
    float_opts = {
        border = "single",
    },
    shell = shell,
})
-- }}}
-- {{{ Nvim_Tree
require("nvim-tree").setup({
    log = {
        enable = false,
    },
    sort_by = "case_sensitive",
    actions = {
        open_file = {
            quit_on_open = true,
        },
    },
    update_focused_file = {
        enable = false,
        update_cwd = false,
    },
    view = {
        adaptive_size = true,
    },
    filters = {
        custom = { "^.git$", "^node_modules$" },
    },
    git = {
        enable = false,
    },
    renderer = {
        symlink_destination = false,
        icons = {
            glyphs = {
                symlink = "",
                folder = {
                    symlink = "",
                    symlink_open = "",
                },
            },
        },
    },
    diagnostics = {
        enable = true,
        show_on_dirs = false,
        debounce_delay = 50,
        icons = {
            hint = "│",
            info = "│",
            warning = "│",
            error = "│",
        },
    },
})
--}}}

-- Auto actions --
-- {{{ nvim-comment
require('nvim_comment').setup({
    comment_empty = false,
})
-- }}}
-- {{{ autopairs
require("nvim-autopairs").setup()
-- }}}

-- QoL
-- {{{ Snacks
require("snacks").setup({
    bigfile = { enabled = true },
    quickfile = { enabled = true },
    words = { enabled = true },
})
-- }}}

-- Autocompletion --
-- {{{ copilot
if ai_enabled then
    require("copilot").setup({
        panel = {
            enabled = false,
        },

        suggestion = {
            enabled = true,
            auto_trigger = true,

            hide_during_completion = false,

            keymap = {
                accept = "<A-m>",
                accept_word = "<A-M>",
                accept_line = "<A-l>",
                next = "<A-.>",
                prev = "<A-,>",
                dismiss = "<A-n>",
            },
        },
    })
end
-- }}}

-- Git ---
-- {{{ gitsigns
require('gitsigns').setup {
    signs = {
        add          = { text = '┃' },
        change       = { text = '┃' },
        delete       = { text = '_' },
        topdelete    = { text = '‾' },
        changedelete = { text = '~' },
        untracked    = { text = '┆' },
    },
    signs_staged = {
        add          = { text = '┃' },
        change       = { text = '┃' },
        delete       = { text = '_' },
        topdelete    = { text = '‾' },
        changedelete = { text = '~' },
        untracked    = { text = '┆' },
    },
    signs_staged_enable = true,
    signcolumn = true,
    numhl      = false,
    linehl     = false,
    word_diff  = false,
    watch_gitdir = {
        follow_files = true
    },
    auto_attach = true,
    attach_to_untracked = false,
    current_line_blame = false,
    current_line_blame_opts = {
        virt_text = true,
        virt_text_pos = 'eol',
        delay = 1000,
        ignore_whitespace = false,
        virt_text_priority = 100,
        use_focus = true,
    },
    current_line_blame_formatter = '<author>, <author_time:%R> - <summary>',
    sign_priority = 6,
    update_debounce = 100,
    status_formatter = nil,
    max_file_length = 40000,
    preview_config = {
        style = 'minimal',
        relative = 'cursor',
        row = 0,
        col = 1
    },
}
-- }}}

-- Markdown --
-- {{{ render-markdown
require('render-markdown').setup({})
-- }}}
-- {{{ markdown-preview (preview on browser)
require("mdkite").setup({
    instance_mode = "takeover",  -- "takeover" (one tab) or "multi" (tab per instance)
    port = 0,                    -- 0 = auto (8421 for takeover, OS-assigned for multi)
    open_browser = true,
    default_theme = "dark",
    debounce_ms = 300,
})
-- }}}

-- Formatting --
-- {{{ Conform
require("conform").setup({
    formatters_by_ft = {
        lua = { "stylua" },
        python = { "black", "isort" },
        javascript = { { "prettierd", "prettier" } },
        html = { { "prettierd", "prettier" } },
        css = { { "prettierd", "prettier" } },
        xml = { { "xmlformatter" } },
        c = { { "clangd", "clang-format" } },
    },
})

vim.keymap.set("n", "<F3>", [[<Cmd>lua require("conform").format()<CR>]])
-- }}}
