return {
  {
    "mhinz/vim-signify",
    event = { "BufReadPre", "BufNewFile" },
    init = function()
      vim.g.signify_vcs_list = { "git", "svn" }
    end,
    config = function()
      local function set_highlights()
        vim.api.nvim_set_hl(0, "SignifySignAdd", {
          fg = "#00E676",
          bg = "#173D2D",
        })

        vim.api.nvim_set_hl(0, "SignifySignChange", {
          fg = "#FFB300",
          bg = "#493817",
        })

        vim.api.nvim_set_hl(0, "SignifySignDelete", {
          fg = "#FF5252",
          bg = "#481F27",
        })

        vim.api.nvim_set_hl(0, "SignifySignChangeDelete", {
          fg = "#FFB300",
          bg = "#493817",
        })
      end

      set_highlights()

      vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })
    end,
    keys = require("config.keymaps").plugins["vim-signify"],
  },
}
