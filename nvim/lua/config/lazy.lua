-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  print("Installing Lazy plugin manager, please don't close nvim...")
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.maplocalleader = "\\"

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    -- import your plugins
    -- { import = "plugins" },
    { "catppuccin/nvim", name = "catppuccin" },
    {
        'nvim-treesitter/nvim-treesitter',
        lazy = false,
        build = ':TSUpdate'
    },
    {
        "nvim-tree/nvim-tree.lua",
        lazy = false,
        dependencies = {
          "nvim-tree/nvim-web-devicons",
        }
    },
    {
        'nanozuki/tabby.nvim',
    },
    {
        'm4xshen/autoclose.nvim',
    },
    {
        'nvim-mini/mini.sessions',
        version='*',
    },
    {
        'nvim-telescope/telescope.nvim', version = '*',
        dependencies = {
            'nvim-lua/plenary.nvim',
            { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
        }
    },
    {
        'jinh0/eyeliner.nvim',
    },
    {
        "jiaoshijie/undotree",
    },
    {
        "lewis6991/gitsigns.nvim",
    },
    {
        "neovim/nvim-lspconfig",
    },
    {
        "mason-org/mason.nvim",
        dependencies = {
            "mason-org/mason-lspconfig.nvim",
            "neovim/nvim-lspconfig"
        }
    },
    {
        "folke/lazydev.nvim",
        ft = "lua", -- only load on lua files
        opts = {
        library = {
            -- Load luvit types when the `vim.uv` word is found
            { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        },
        },
    },
    {
        "mfussenegger/nvim-jdtls",
    },
    {
        "evanleck/vim-svelte"
    },
    {
        "toppair/peek.nvim",
        event = { "VeryLazy" },
        build = "deno task --quiet build:fast",
        config = function()
            require("peek").setup()
            vim.api.nvim_create_user_command("PeekOpen", require("peek").open, {})
            vim.api.nvim_create_user_command("PeekClose", require("peek").close, {})
        end,
    },
    {
        "ThePrimeagen/vim-be-good"
    },
    {
        'goerz/jupytext.nvim',
        version = '0.2.0',
        opts = {},
    },
    {
        'dangooddd/pyrepl.nvim'
    },
    {
        'saghen/blink.cmp', -- Used for autocompletion
        lazy = false,
        dependencies = 'rafamadriz/friendly-snippets', -- Adds lots of pre-made snippets
        version = '*', -- Use a stable release
    },
    {
        "stevearc/vim-arduino"
    },
    {
        "jpalardy/vim-slime",
        lazy = false,
    },
    {
        'jmcada2503/nvim-kiro'
    },
    {
        'blackhat-7/vellum.nvim',
        ft = 'markdown',
        keys = { { '<leader>mp', '<cmd>Vellum<cr>', desc = 'Markdown preview' } },
        opts = {},
    },
    {
        "hat0uma/csvview.nvim",
        ---@module "csvview"
        ---@type CsvView.Options
        opts = {
            parser = {
                comments = { "#", "//" },
                -- No csv entry: auto-detect delimiter (files may use ; instead of ,)
                delimiter = { ft = { tsv = "\t" } },
            },
            view = {
                display_mode = "border",
                header_lnum = 1,
            },
            keymaps = {
            -- Text objects for selecting fields
            textobject_field_inner = { "if", mode = { "o", "x" } },
            textobject_field_outer = { "af", mode = { "o", "x" } },
            -- Excel-like navigation:
            -- Use <Tab> and <S-Tab> to move horizontally between fields.
            -- Use <Enter> and <S-Enter> to move vertically between rows and place the cursor at the end of the field.
            -- Note: In terminals, you may need to enable CSI-u mode to use <S-Tab> and <S-Enter>.
            jump_next_field_end = { "<Tab>", mode = { "n", "v" } },
            jump_prev_field_end = { "<S-Tab>", mode = { "n", "v" } },
            jump_next_row = { "<Enter>", mode = { "n", "v" } },
            jump_prev_row = { "<S-Enter>", mode = { "n", "v" } },
            },
        },
        cmd = { "CsvViewEnable", "CsvViewDisable", "CsvViewToggle" },
    }
  }
})
