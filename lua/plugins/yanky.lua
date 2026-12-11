return {
  "gbprod/yanky.nvim",
  dependencies = { "folke/snacks.nvim" },
  event = "TextYankPost",
  opts = {},
  keys = require("config.keymaps").plugins["yanky.nvim"],
}
