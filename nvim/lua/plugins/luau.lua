-- Roblox Luau. Desktop-only: lazy.nvim skips the spec wherever luau-lsp is not
-- installed, so terminal-only machines see nothing. Rojo is optional on top --
-- without it the server runs, just without the sourcemap that resolves
-- `game.ReplicatedStorage.X` and requires.
-- The plugin starts luau-lsp itself, so it must stay out of lspconfig.lua's
-- server list, or two servers attach.

---@module "lazy"
---@type LazySpec
return {
  {
    "lopi-py/luau-lsp.nvim",
    cond = vim.fn.executable("luau-lsp") == 1,
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      platform = { type = "roblox" },
      types = { roblox_security_level = "PluginSecurity" },
      -- autogenerate runs `rojo sourcemap --watch` in a project with default.project.json
      sourcemap = { enabled = true, autogenerate = vim.fn.executable("rojo") == 1 },
      -- The Studio companion plugin (under Vinegar too) sends the live DataModel on port 3667.
      plugin = { enabled = true },
    },
    config = function(_, opts)
      require("nvim-treesitter").install({ "luau" })
      require("luau-lsp").setup(opts)
    end,
  },
}
