---@type LazySpec
return {
  "goolord/alpha-nvim",
  event = "VimEnter",
  config = function()
    local alpha = require("alpha")
    local dashboard = require("alpha.themes.dashboard")

    dashboard.section.header.val = {
      "██████▄    ██                       ██         ",
      "██   ██                                        ",
      "██   ██    ██   ▄████▄  ██     ██   ██   ▄█████",
      "██████▀    ██  ██▄▄▄▄██ ██  █  ██   ██   ▀█▄▄▄ ",
      "██  ▀█▄    ██  ██       ██ ███ ██   ██      ▀██",
      "██   ██    ██   ▀████▀   ▀██▀██▀    ██   █████▀",
      "        ▄  ██                                  ",
      "        ▀███▀                                  ",
    }

    dashboard.section.buttons.val = {
      dashboard.button("n", "  New file", ":ene <BAR> startinsert<CR>"),
      dashboard.button("f", "󰈞  Find file", ":lua require('snacks').picker.files()<CR>"),
      dashboard.button("g", "󰈬  Find text", ":lua require('snacks').picker.grep()<CR>"),
      dashboard.button("r", "  Recent files", ":lua require('snacks').picker.recent()<CR>"),
      dashboard.button("a", "  Astral CDI", ":cd ~/Projects/astral-cdi<CR>:Neotree filesystem reveal left<CR>"),
      dashboard.button("d", "  DLL Forge", ":cd ~/Projects/dllforge<CR>:Neotree filesystem reveal left<CR>"),
      dashboard.button("s", "󰁯  Restore session", ":lua require('persistence').load()<CR>"),
      dashboard.button("c", "  Config", ":e ~/.config/nvim/init.lua<CR>"),
      dashboard.button("x", "  Lazy Extras", ":LazyExtras<CR>"),
      dashboard.button("q", "󰅚  Quit Neovim", ":qa<CR>"),
    }

    dashboard.section.header.opts.hl = "AlphaHeader"
    dashboard.section.footer.val = "Futuxe  •  ACWA"
    dashboard.section.footer.opts.hl = "AlphaFooter"
    alpha.setup(dashboard.config)
  end,
}
