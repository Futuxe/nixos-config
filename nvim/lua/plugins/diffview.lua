---@module "lazy"
---@type LazySpec
return {
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    keys = {
      {
        "<leader>gv",
        function()
          -- One key both ways: DiffviewOpen again would stack a second tab.
          if next(require("diffview.lib").views) then
            vim.cmd("DiffviewClose")
          else
            vim.cmd("DiffviewOpen")
          end
        end,
        desc = "Diffview (toggle)",
      },
      { "<leader>gV", "<cmd>DiffviewFileHistory %<cr>", desc = "File History (Diffview)" },
    },
    opts = {},
  },
}
