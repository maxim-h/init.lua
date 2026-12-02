local ts_langs = { "vimdoc", "javascript", "typescript", "c", "lua", "r", "rust",
                   "python", "bash", "ocaml", "markdown", "markdown_inline" }

return {
    {
        'nvim-telescope/telescope.nvim',
        version = '*',            -- latest release tag (v0.2.x); 0.1.x uses the old nvim-treesitter API
        cmd = 'Telescope',
        dependencies = { 'nvim-lua/plenary.nvim' }
    },

    {
        "ellisonleao/gruvbox.nvim",
        priority = 1000,
    },
    {
        "tpope/vim-surround"
    },
    {
        'nvim-treesitter/nvim-treesitter',
        branch = 'main',
        lazy = false,
        -- parsers are installed/updated here instead of being checked on every startup
        build = function()
            require('nvim-treesitter').install(ts_langs):wait(300000)
            require('nvim-treesitter').update():wait(300000)
        end,
    },
    {
        'nvim-treesitter/nvim-treesitter-textobjects',
        branch = 'main',
        lazy = true,
        main = 'nvim-treesitter-textobjects',
        opts = {
            select = { lookahead = true },
            move = { set_jumps = true },
        },
    },
    {"theprimeagen/harpoon", lazy = true},
    {"mbbill/undotree", cmd = 'UndotreeToggle'},
    {"tpope/vim-fugitive", cmd = { 'G', 'Git', 'Gdiffsplit', 'Gvdiffsplit', 'Gread', 'Gwrite' }},
    {
        "lewis6991/gitsigns.nvim",
        event = 'BufReadPre',
        opts = {
            on_attach = function(bufnr)
                local gitsigns = require('gitsigns')

                local function map(mode, l, r, opts)
                    opts = opts or {}
                    opts.buffer = bufnr
                    vim.keymap.set(mode, l, r, opts)
                end

                -- Navigation
                map('n', ']c', function()
                    if vim.wo.diff then
                        vim.cmd.normal({']c', bang = true})
                    else
                        gitsigns.nav_hunk('next')
                    end
                end)

                map('n', '[c', function()
                    if vim.wo.diff then
                        vim.cmd.normal({'[c', bang = true})
                    else
                        gitsigns.nav_hunk('prev')
                    end
                end)

                -- Actions
                map('n', '<leader>hs', gitsigns.stage_hunk)
                map('n', '<leader>hr', gitsigns.reset_hunk)
                map('v', '<leader>hs', function() gitsigns.stage_hunk {vim.fn.line('.'), vim.fn.line('v')} end)
                map('v', '<leader>hr', function() gitsigns.reset_hunk {vim.fn.line('.'), vim.fn.line('v')} end)
                map('n', '<leader>hS', gitsigns.stage_buffer)
                map('n', '<leader>hu', gitsigns.undo_stage_hunk)
                map('n', '<leader>hR', gitsigns.reset_buffer)
                map('n', '<leader>hp', gitsigns.preview_hunk)
                map('n', '<leader>hb', function() gitsigns.blame_line{full=true} end)
                map('n', '<leader>tb', gitsigns.toggle_current_line_blame)
                map('n', '<leader>hd', gitsigns.diffthis)
                map('n', '<leader>hD', function() gitsigns.diffthis('~') end)
                map('n', '<leader>td', gitsigns.toggle_deleted)

                -- Text object
                map({'o', 'x'}, 'ih', ':<C-U>Gitsigns select_hunk<CR>')
            end
        },
    },
    {
        "nvim-treesitter/nvim-treesitter-context",
        event = 'BufReadPost',
        config = function ()
            require('treesitter-context').setup {
                max_lines = 4,
                trim_scope = 'inner',
                separator= '$',
            }
        end
    },

    {
        'VonHeikemen/lsp-zero.nvim',
        branch = 'v3.x',
        event = { 'BufReadPre', 'BufNewFile' },
        config = function() require('theprimeagen.lsp') end,
        dependencies = {
            -- LSP Support
            {'neovim/nvim-lspconfig',
            dependencies = {
                { -- nice loading notifications
                    'j-hui/fidget.nvim',
                    enabled = true,
                    opts = {},
                },
            }
        },
        {'williamboman/mason.nvim', cmd = 'Mason', opts = {}},
        {'williamboman/mason-lspconfig.nvim'},

        -- Autocompletion
        {'hrsh7th/nvim-cmp'},
        {'hrsh7th/cmp-buffer'},
        {'hrsh7th/cmp-path'},
        {'hrsh7th/cmp-nvim-lsp'},

        -- Snippets (lsp-zero expands LSP snippets with it)
        {
            'L3MON4D3/LuaSnip',
            version = "v2.*",
        },
    }
    },

    {
        "folke/zen-mode.nvim",
        lazy = true,
        dependencies = {
            {"folke/twilight.nvim"},
        }
    },
    {
        'snakemake/snakemake',
        config = function(plugin)
            vim.opt.rtp:append(plugin.dir .. "/misc/vim")
        end,
        ft = 'snakemake'
    },
    {
        "quarto-dev/quarto-nvim",
        ft = { 'quarto', 'markdown' },
        config = function()
            require('quarto').setup{
                debug = false,
                closePreviewOnExit = true,
                lspFeatures = {
                    enabled = true,
                    chunks = "curly",
                    languages = { "r", "python", "julia", "bash", "html" },
                    diagnostics = {
                        enabled = true,
                        triggers = { "BufWritePost" },
                    },
                    completion = {
                        enabled = true,
                    },
                },
                codeRunner = {
                    enabled = true,
                    default_method = "slime", -- "molten", "slime", "iron" or <function>
                    ft_runners = {}, -- filetype to runner, ie. `{ python = "molten" }`.
                    -- Takes precedence over `default_method`
                    never_run = { 'yaml' }, -- filetypes which are never sent to a code runner
                },
            }

            local runner = require("quarto.runner")
            vim.keymap.set("n", "<leader>rc", runner.run_cell,  { desc = "run cell", silent = true })
            vim.keymap.set("n", "<leader>ra", runner.run_above, { desc = "run cell and above", silent = true })
            vim.keymap.set("n", "<leader>rA", runner.run_all,   { desc = "run all cells", silent = true })
            vim.keymap.set("n", "<leader>rl", runner.run_line,  { desc = "run line", silent = true })
            vim.keymap.set("v", "<leader>r",  runner.run_range, { desc = "run visual range", silent = true })
            vim.keymap.set("n", "<leader>RA", function()
                runner.run_all(true)
            end, { desc = "run all cells of all languages", silent = true })
        end,
        dependencies = {
            "jmbuhr/otter.nvim",
            "nvim-treesitter/nvim-treesitter",
            { -- send code from python/r/qmd documets to a terminal or REPL
                -- like ipython, R, bash
                'jpalardy/vim-slime',
                dev = false,
                init = function()
                    vim.b['quarto_is_python_chunk'] = false
                    Quarto_is_in_python_chunk = function()
                        require('otter.tools.functions').is_otter_language_context 'python'
                    end

                    vim.cmd [[
                    let g:slime_dispatch_ipython_pause = 100
                    function SlimeOverride_EscapeText_quarto(text)
                        call v:lua.Quarto_is_in_python_chunk()
                        if exists('g:slime_python_ipython') && len(split(a:text,"\n")) > 1 && b:quarto_is_python_chunk && !(exists('b:quarto_is_r_mode') && b:quarto_is_r_mode)
                            return ["%cpaste -q\n", g:slime_dispatch_ipython_pause, a:text, "--", "\n"]
                        else
                            if exists('b:quarto_is_r_mode') && b:quarto_is_r_mode && b:quarto_is_python_chunk
                                return [a:text, "\n"]
                            else
                                return [a:text]
                            end
                        end
                        endfunction
                        ]]

                        vim.g.slime_target = 'neovim'
                        vim.g.slime_no_mappings = true
                        vim.g.slime_python_ipython = 1
                    end,
                    config = function()
                        vim.g.slime_input_pid = false
                        vim.g.slime_suggest_default = true
                        vim.g.slime_menu_config = false
                        vim.g.slime_neovim_ignore_unlisted = true

                        local function mark_terminal()
                            local job_id = vim.b.terminal_job_id
                            vim.print('job_id: ' .. job_id)
                        end

                        local function set_terminal()
                            vim.fn.call('slime#config', {})
                        end
                        vim.keymap.set('n', '<leader>cm', mark_terminal, { desc = '[m]ark terminal' })
                        vim.keymap.set('n', '<leader>cs', set_terminal, { desc = '[s]et terminal' })
                    end,
                },
            },
        },
}
