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
      local ts_languages = { "yaml", "lua", "vim", "vimdoc", "markdown", "markdown_inline", "json", "bash", "python", "dockerfile", "fish",
        "regex" } -- regex: gebruikt door noice.nvim voor cmdline-highlighting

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

      -- De standaardconfiguratie uit nvim-lspconfig is genoeg; vim.lsp.config()
      -- is alleen nodig als je iets wilt afwijken.
      --   yamlls    : YAML (schema's via SchemaStore: compose, gitlab-ci, ...)
      --               -> filetypes yaml, yaml.docker-compose, yaml.gitlab, yaml.helm-values
      --   ansiblels : Ansible (modules, playbooks; ansible-lint staat standaard aan)
      --               -> filetype yaml.ansible
      --   marksman  : Markdown (links/headings completion + diagnostics)
      vim.lsp.enable({ "yamlls", "ansiblels", "marksman" })
    end,
  },
  -- Markdown rendering direct in de buffer (geen externe browser nodig)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "markdown.mdx" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = {},
  },

  -- Extra plugins uit lua/plugin-lazy.lua
  { import = "plugin-lazy" },
}, {
  rocks = { enabled = false }, -- geen luarocks nodig voor onze huidige plugins
})

-- ========================================================================== --
-- 4. HANDIGE MINIMALE KEYMAPS VOOR PROGRAMMEREN                              --
-- ========================================================================== --
-- 'gd' springt naar de definitie, maar alleen in buffers met een LSP-client.
-- Elders blijft de ingebouwde 'gd' (lokale declaratie) werken.
-- 'K' (documentatie, bv. van een Ansible-module) zet Neovim 0.11 zelf al
-- per buffer zodra een LSP koppelt; buiten LSP blijft K gewoon 'man' openen
-- (handig in fish/sh-bestanden).
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = args.buf, desc = "Go to Definition" })
  end,
})

-- Druk op '[d' of ']d' om naar de vorige of volgende Ansible/YAML fout te springen
-- (goto_prev/goto_next zijn deprecated sinds Neovim 0.11 -> vim.diagnostic.jump)
vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Previous Diagnostic" })
vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next Diagnostic" })

-- Telescope-keymaps (<leader>ff/fg/fb) staan nu in de telescope-spec in
-- plugin-lazy.lua, zodat telescope echt pas laadt bij gebruik.

-- Vertaal de geselecteerde regels NL <-> EN en vervang ze.
-- Via de fish-functie `vertaler` (één plek voor de containernaam). Alleen bij
-- succes wordt de tekst vervangen; voorheen kwam een docker-foutmelding
-- ("container not running") gewoon in plaats van je tekst te staan.
vim.keymap.set("x", "<leader>tr", function()
  local first, last = vim.fn.line("v"), vim.fn.line(".")
  if first > last then first, last = last, first end
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false) -- visual mode verlaten

  local lines = vim.api.nvim_buf_get_lines(0, first - 1, last, false)
  vim.notify("Vertalen…")
  vim.cmd.redraw() -- melding tonen vóór het (blokkerende) wachten
  local res = vim.system({ "fish", "-c", "vertaler" }, { stdin = table.concat(lines, "\n") .. "\n", text = true }):wait()

  local out = (res.stdout or ""):gsub("%s+$", "") -- alleen achteraan trimmen: inspringing blijft
  if res.code ~= 0 or out == "" then
    vim.notify("Vertalen mislukt: " .. vim.trim(res.stderr or ""), vim.log.levels.ERROR)
    return
  end
  vim.api.nvim_buf_set_lines(0, first - 1, last, false, vim.split(out, "\n"))
end, { desc = "Vertaal selectie (NL <-> EN)" })
