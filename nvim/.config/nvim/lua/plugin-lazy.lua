return {
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup()
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    keys = { -- telescope only loads on first use
      { "<leader>ff", function() require("telescope.builtin").find_files() end, desc = "Find Files" },
      { "<leader>fg", function() require("telescope.builtin").live_grep() end, desc = "Live Grep" },
      { "<leader>fb", function() require("telescope.builtin").buffers() end, desc = "Find Buffers" },
    },
  },

  -- File explorer (`nvim .` opens it, e.g. in the "code" window from tmuxdaily)
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    lazy = false, -- neo-tree lazy-loads itself; needed for `nvim +'Neotree show'` and `nvim .`
    keys = {
      { "<leader>e", "<cmd>Neotree toggle<cr>", desc = "Toggle Neo-tree" },
      { "<leader>o", "<cmd>Neotree focus<cr>", desc = "Focus Neo-tree" },
    },
    opts = {
      close_if_last_window = true, -- :q on the last file also closes the tree
      window = { width = 32 },
      filesystem = {
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true, -- refresh when files change outside nvim
        hijack_netrw_behavior = "open_current", -- `nvim .` opens neo-tree
        filtered_items = {
          hide_dotfiles = false, -- show .gitlab-ci.yml, .ansible-lint, etc.
          hide_gitignored = true,
        },
      },
    },
  },

  {
    "andrewferrier/debugprint.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-mini/mini.hipatterns",
    },
    opts = {
      keymaps = {
        normal = {
          plain_below = "gp",
          plain_above = "gP",
          variable_below = "gpv",
          variable_above = "gPv",
        },
      },
      filetypes = {
        ["markdown"] = {
          left = "<!-- ",
          left_var = "<!-- ",
          right = " -->",
          mid_var = ": ",
          right_var = " -->",
        },
      },
    },
  },
  {
    -- Needed by debugprint.nvim above to actually highlight inserted lines.
    "nvim-mini/mini.hipatterns",
    config = function()
      require("mini.hipatterns").setup()
    end,
  },

  -- Completion
  {
    "saghen/blink.cmp",
    dependencies = { "rafamadriz/friendly-snippets" },
    version = "1.*",
    init = function()
      vim.g.completion_enabled = true
      vim.keymap.set("n", "<leader>uc", function()
        vim.g.completion_enabled = not vim.g.completion_enabled
        vim.notify("Completion " .. (vim.g.completion_enabled and "enabled" or "disabled"))
      end, { desc = "Toggle completion" })
    end,
    opts = {
      enabled = function()
        return vim.g.completion_enabled ~= false
          and vim.bo.buftype ~= "prompt"
          and vim.b.completion ~= false
      end,
      keymap = {
        preset = "default",
        -- <C-space> (preset "show") is the tmux prefix and never reaches nvim.
        -- With auto_show = false that left no way to open the menu inside tmux,
        -- so C-n / C-p now open it too (like vim's built-in completion).
        ["<C-n>"] = { "show", "select_next", "fallback_to_mappings" },
        ["<C-p>"] = { "show", "select_prev", "fallback_to_mappings" },
      },
      appearance = { nerd_font_variant = "mono" },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
      completion = {
        menu = { auto_show = false },
      },
    },
  },

  -- Git gutter signs, hunk navigation, inline blame
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      current_line_blame = true,
      current_line_blame_opts = { delay = 300 },
    },
  },

  -- Format on save (stylua for Lua, yamlfmt for YAML, prettier for markdown)
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    opts = {
      format_on_save = { timeout_ms = 1000, lsp_format = "fallback" }, -- lsp_fallback is deprecated
      formatters_by_ft = {
        lua = { "stylua" },
        yaml = { "yamlfmt" },
        markdown = { "prettier" },
      },
    },
  },

  -- Colorscheme
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("tokyonight")
    end,
  },

  -- Popup showing available keymaps as you type <leader>/g/etc.
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {},
  },

  -- Indentation guides -- especially useful for YAML/Ansible
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    opts = {},
  },

  -- C-h/j/k/l between nvim splits AND tmux panes (pairs with the tmux plugin)
  {
    "christoomey/vim-tmux-navigator",
    lazy = false,
  },
  -- Nicer cmdline, messages and popups
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = {
      "MunifTanjim/nui.nvim",
      "rcarriga/nvim-notify", -- notification view (fixes the checkhealth warning)
    },
    opts = {
      lsp = {
        -- let Noice render LSP hover/signature docs with markdown
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
        },
      },
      presets = {
        bottom_search = true,         -- classic bottom bar for / and ?
        command_palette = true,       -- cmdline + popupmenu together
        long_message_to_split = true, -- long messages go to a split
        lsp_doc_border = true,        -- border around hover docs (K)
      },
    },
  },

  -- Embed the Neovim statusline (lualine) into the tmux status bar
-- {
--   "vimpostor/vim-tpipeline",
--   lazy = false,
--   init = function()
--      -- must be set BEFORE the plugin loads, so `init` instead of `config`
--      vim.g.tpipeline_autoembed = 1
-- #      vim.g.tpipeline_restore = 1
-- #      vim.g.tpipeline_clearstl = 1
--    end,
-- },

{
  "vimpostor/vim-tpipeline",
  enabled = false,  -- breaks on Neovim 0.13: hard-coded fillchar U+0378 is rejected
},

---@type LazySpec
  {
  "mikavilpas/yazi.nvim",
  version = "*", -- use the latest stable version
  event = "VeryLazy",
  dependencies = {
    { "nvim-lua/plenary.nvim", lazy = true },
  },
  keys = {
    -- 👇 in this section, choose your own keymappings!
    {
      "<leader>-",
      mode = { "n", "v" },
      "<cmd>Yazi<cr>",
      desc = "Open yazi at the current file",
    },
    {
      -- Open in the current working directory
      "<leader>cw",
      "<cmd>Yazi cwd<cr>",
      desc = "Open the file manager in nvim's working directory",
    },
    {
      "<c-up>",
      "<cmd>Yazi toggle<cr>",
      desc = "Resume the last yazi session",
    },
  },
  ---@type YaziConfig | {}
  opts = {
    -- if you want to open yazi instead of netrw, see below for more info
    open_for_directories = false,
    keymaps = {
      show_help = "<f1>",
    },
  },
  -- 👇 if you use `open_for_directories=true`, this is recommended
  init = function()
    -- mark netrw as loaded so it's not loaded at all.
    --
    -- More details: https://github.com/mikavilpas/yazi.nvim/issues/802
    vim.g.loaded_netrwPlugin = 1
  end,
}

}
