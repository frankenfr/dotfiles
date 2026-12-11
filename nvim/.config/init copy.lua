-- # use 'nvim-lua/printer.nvim'
-- ========================================================================== --
-- 1. SNELHEID & BASISINSTELLINGEN                                           --
-- ========================================================================== --
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.opt.termguicolors = true

vim.opt.number = true         -- Regelnummers aan
vim.opt.relativenumber = true -- Relatieve regelnummers (handig voor navigeren)
vim.opt.shiftwidth = 2        -- Standaard 2 spaties voor YAML/Ansible
vim.opt.tabstop = 2
vim.opt.expandtab = true      -- Gebruik altijd spaties, geen tabs

-- ========================================================================== --
-- 1b. FILETYPE DETECTIE (yaml.ansible / docker-compose / gitlab / helm)      --
-- ========================================================================== --
-- Zonder dit blijft het filetype gewoon "yaml" en pikken ansiblels/yamlls
-- de juiste sub-filetype configuratie nooit op (vandaar de "Unknown filetype"
-- waarschuwingen in checkhealth). Pas de patterns hieronder aan je eigen
-- mappenstructuur aan indien nodig.
vim.filetype.add({
  extension = {
    mdx = "markdown.mdx",
  },
  pattern = {
    [".*/tasks/.*%.ya?ml"] = "yaml.ansible",
    [".*/roles/.*%.ya?ml"] = "yaml.ansible",
    ["playbook.*%.ya?ml"] = "yaml.ansible",
    ["docker%-compose.*%.ya?ml"] = "yaml.docker-compose",
    ["compose.*%.ya?ml"] = "yaml.docker-compose",
    [".*%.gitlab%-ci%.ya?ml"] = "yaml.gitlab",
    [".*/values.*%.ya?ml"] = "yaml.helm-values",
  },
})

-- ========================================================================== --
-- 2. BOOTSTRAP LAZY.NVIM                                                     --
-- ========================================================================== --
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

-- ========================================================================== --
-- 3. MINIMALE PLUGIN SET-UP (Treesitter, LSP & Markdown)                     --
-- ========================================================================== --
require("lazy").setup({

  -- Treesitter: Alleen voor de noodzakelijke talen (nieuwe API, main-branch rewrite)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    config = function()
      local ts_languages = { "yaml", "lua", "vim", "vimdoc", "markdown", "markdown_inline", "json", "bash", "python", "dockerfile", "fish" }

      local treesitter = require("nvim-treesitter")
      treesitter.setup()
      treesitter.install(ts_languages)

      -- Samengestelde filetypes (yaml.ansible, yaml.gitlab, ...) expliciet aan
      -- de juiste parser koppelen, anders zoekt treesitter naar een parser
      -- genaamd "yaml.ansible" die niet bestaat.
      vim.treesitter.language.register("yaml", { "yaml.ansible", "yaml.docker-compose", "yaml.gitlab", "yaml.helm-values" })
      vim.treesitter.language.register("markdown", { "markdown.mdx" })
      vim.treesitter.language.register("bash", { "sh" })

      -- Let op: Ansible heeft geen eigen treesitter-parser; Ansible-bestanden
      -- zijn gewoon YAML, dus de "yaml"-parser regelt hier de syntax highlighting.
      -- Ansible-playbooks krijgen vaak filetype "yaml.ansible" (vandaar hieronder).
      -- De ansiblels LSP hieronder voegt Ansible-specifieke intelligentie toe.
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "yaml", "yaml.ansible", "yaml.docker-compose", "yaml.gitlab", "yaml.helm-values", "lua", "vim", "vimdoc", "markdown", "markdown.mdx", "json", "sh", "bash", "python", "dockerfile", "fish" },
        callback = function()
          -- pcall: geen foutmelding als een parser (nog) niet geïnstalleerd is
          if not pcall(vim.treesitter.start) then return end
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },

  -- Ingebouwde LSP Configureren
  {
    "neovim/nvim-lspconfig",
    config = function()
      -- Nieuwe Neovim 0.11+ API (vervangt het verouderde require('lspconfig').xxx.setup())

      -- Activeer YAML LSP (met automatische Kubernetes/Ansible detectie)
      vim.lsp.config("yamlls", {})
      vim.lsp.enable("yamlls")

      -- Activeer de Ansible LSP (voor auto-complete van modules, playbooks etc.)
      vim.lsp.config("ansiblels", {
        settings = {
          ansible = {
            ansible = { path = "ansible" },
            executionEnvironment = { containerEngine = "docker" }, -- of "docker", indien van toepassing
            validation = {
              lint = { enabled = true, path = "ansible-lint" }, -- Gebruikt de geïnstalleerde linter
            },
          },
        },
      })
      vim.lsp.enable("ansiblels")

      -- Markdown LSP: links/headings completion + diagnostics
      vim.lsp.config("marksman", {})
      vim.lsp.enable("marksman")
    end,
  },
  -- Markdown rendering direct in de buffer (geen externe browser nodig)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = "markdown",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = {},
  },

  -- Extra plugins uit lua/plugin-lazy.lua (voorheen nooit geladen!)
  { import = "plugin-lazy" },
}, {
  rocks = { enabled = false }, -- geen luarocks nodig voor onze huidige plugins
})

-- ========================================================================== --
-- 4. HANDIGE MINIMALE KEYMAPS VOOR PROGRAMMEREN                              --
-- ========================================================================== --
-- Druk op 'gd' op een woord om naar de definitie te springen
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to Definition" })

-- Druk op 'K' om documentatie te tonen van een Ansible-module onder de cursor
vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "Show Documentation" })

-- Druk op '[d' of ']d' om naar de vorige of volgende Ansible/YAML fout te springen
-- (goto_prev/goto_next zijn deprecated sinds Neovim 0.11 -> vim.diagnostic.jump)
vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Previous Diagnostic" })
vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next Diagnostic" })

-- Telescope: zonder deze keymaps kun je het commando nergens mee aanroepen
-- (functie-wrapper zorgt dat telescope pas geladen wordt op het moment dat je de keymap gebruikt)
vim.keymap.set("n", "<leader>ff", function() require("telescope.builtin").find_files() end, { desc = "Find Files" })
vim.keymap.set("n", "<leader>fg", function() require("telescope.builtin").live_grep() end, { desc = "Live Grep" })
vim.keymap.set("n", "<leader>fb", function() require("telescope.builtin").buffers() end, { desc = "Find Buffers" })
