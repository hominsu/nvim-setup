local M = {}

local function textobject(lhs, capture, desc)
  return {
    lhs,
    function()
      require("nvim-treesitter-textobjects.select").select_textobject(capture, "textobjects")
      -- No match leaves the operator pending; cancel it before it can clear a register.
      if vim.api.nvim_get_mode().mode:sub(1, 2) == "no" then
        vim.api.nvim_feedkeys("\27", "nxi", false)
      end
    end,
    mode = { "x", "o" },
    desc = desc,
  }
end

M.defaults = {
  n = {
    ["："] = { ":", { desc = "Fullwidth colon -> command-line mode" } },
    ["？"] = { "?", { desc = "Fullwidth question mark -> backward search" } },

    ["<leader>wh"] = { "<C-W>h", { desc = "Focus left window" } },
    ["<leader>wj"] = { "<C-W>j", { desc = "Focus lower window" } },
    ["<leader>wk"] = { "<C-W>k", { desc = "Focus upper window" } },
    ["<leader>wl"] = { "<C-W>l", { desc = "Focus right window" } },

    ["<leader>sv"] = { "<C-w>v", { desc = "Split window vertically" } },
    ["<leader>sh"] = { "<C-w>s", { desc = "Split window horizontally" } },
    ["<leader>se"] = { "<C-w>=", { desc = "Equalize split sizes" } },
    ["<leader>sx"] = { ":close<Return>", { desc = "Close current split" } },

    ["<C-S-Up>"] = { ":resize +2<Return>", { desc = "Increase window height" } },
    ["<C-S-Down>"] = { ":resize -2<Return>", { desc = "Decrease window height" } },
    ["<C-S-Left>"] = { ":vertical resize -2<Return>", { desc = "Decrease window width" } },
    ["<C-S-Right>"] = { ":vertical resize +2<Return>", { desc = "Increase window width" } },

    ["<leader>to"] = {
      function()
        vim.cmd "tabnew"
        vim.cmd("tcd " .. vim.fn.fnameescape(vim.fn.getcwd()))
      end,
      { desc = "Open a new tab in cwd" },
    },
    ["<leader>tx"] = { ":tabclose<Return>", { desc = "Close current tab" } },
  },
  i = {},
  v = {},
  x = {},
  c = {},
  t = {
    ["<C-j>"] = { "<C-\\><C-N><C-w>j", { desc = "Move to lower window" } },
    ["<C-k>"] = { "<C-\\><C-N><C-w>k", { desc = "Move to upper window" } },
  },
}

M.plugins = {
  ["snacks.nvim"] = {
    -- search
    { "<leader>ff", function() Snacks.picker.files() end, desc = "Find Files" },
    { "<leader>fs", function() Snacks.picker.grep() end, desc = "Grep Text" },
    { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent Files" },
    { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Find Buffers" },
    { "<leader>fp", function() Snacks.picker.projects() end, desc = "Projects" },
    { "<leader><space>", function() Snacks.picker.smart() end, desc = "Smart Find Files" },
    -- vcs
    { "<leader>gst", function() Snacks.picker.git_status() end, desc = "Git Status" },
    { "<leader>sst", function() require("pickers.svn_status").open() end, desc = "SVN Status" },
    -- lsp
    { "gO", function() Snacks.picker.lsp_symbols() end, desc = "Document Symbols" },
    { "gd", function() Snacks.picker.lsp_definitions() end, desc = "Goto Definition" },
    { "gD", function() Snacks.picker.lsp_declarations() end, desc = "Goto Declaration" },
    { "gri", function() Snacks.picker.lsp_implementations() end, desc = "Goto Implementation" },
    { "grr", function() Snacks.picker.lsp_references() end, desc = "References" },
    { "grt", function() Snacks.picker.lsp_type_definitions() end, desc = "Goto Type Definition" },
    { "gai", function() Snacks.picker.lsp_incoming_calls() end, desc = "Calls Incoming" },
    { "gao", function() Snacks.picker.lsp_outgoing_calls() end, desc = "Calls Outgoing" },
    -- utils
    { "<leader>hs", function() Snacks.notifier.show_history() end, desc = "Notification History" },
    { "<leader>nd", function() Snacks.notifier.hide() end, desc = "Dismiss All Notifications" },
    { "<leader>tt", function() Snacks.terminal(nil, { count = 1, win = { position = "float", border = "rounded" } }) end, desc = "Toggle Terminal (Float)" },
    { "<leader>tj", function() Snacks.terminal(nil, { count = 2, win = { position = "bottom" } }) end, desc = "Toggle Terminal (Bottom)" },
    { "<leader>tk", function() Snacks.terminal(nil, { count = 3, win = { position = "top" } }) end, desc = "Toggle Terminal (Top)" },
    { "<leader>th", function() Snacks.terminal(nil, { count = 4, win = { position = "left" } }) end, desc = "Toggle Terminal (Left)" },
    { "<leader>tl", function() Snacks.terminal(nil, { count = 5, win = { position = "right" } }) end, desc = "Toggle Terminal (Right)" },
    { "<leader>z", function() Snacks.zen() end, desc = "Toggle Zen Mode" },
  },
  ["yanky.nvim"] = {
    { "<leader>fy", function() Snacks.picker.yanky() end, desc = "Yank History" },
  },
  ["oil.nvim"] = {
    { "-", "<cmd>Oil<cr>", desc = "Open Parent Directory (Oil)" },
  },
  ["blink.cmp"] = {
    preset = "default",
    ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
    ["<C-j>"] = { "select_next", "fallback" },
    ["<C-k>"] = { "select_prev", "fallback" },
    ["<C-b>"] = { "scroll_documentation_up", "fallback" },
    ["<C-f>"] = { "scroll_documentation_down", "fallback" },
    ["<C-u>"] = { "scroll_signature_up", "fallback" },
    ["<C-d>"] = { "scroll_signature_down", "fallback" },
    ["<C-e>"] = { "cancel", "fallback" },
    ["<CR>"] = { "select_and_accept", "fallback" },
    ["<Tab>"] = { "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "snippet_backward", "fallback" },
  },
  ["vim-signify"] = {
    { "<leader>gd", "<cmd>SignifyDiff<cr>", desc = "Diff Current File" },
    { "<leader>gp", "<cmd>SignifyHunkDiff<cr>", desc = "Preview Current Hunk" },
  },
  ["nvim-treesitter-textobjects"] = {
    textobject("af", "@function.outer", "Around Function"),
    textobject("if", "@function.inner", "Inside Function"),
    textobject("ac", "@class.outer", "Around Class"),
    textobject("ic", "@class.inner", "Inside Class"),
    textobject("aa", "@parameter.outer", "Around Argument"),
    textobject("ia", "@parameter.inner", "Inside Argument"),
  },
  ["nvim-spider"] = {
    { "w", "<cmd>lua require('spider').motion('w')<cr>", mode = { "n", "x", "o" }, desc = "Next Subword" },
    { "e", "<cmd>lua require('spider').motion('e')<cr>", mode = { "n", "x", "o" }, desc = "End of Subword" },
    { "b", "<cmd>lua require('spider').motion('b')<cr>", mode = { "n", "x", "o" }, desc = "Previous Subword" },
  },
  ["conform.nvim"] = {
    { "<leader>cf", function() require("conform").format { async = true } end, mode = { "n", "x" }, desc = "Format Code" },
  },
}

function M.load_defaults()
  for mode, mappings in pairs(M.defaults) do
    for lhs, mapping in pairs(mappings) do
      vim.keymap.set(mode, lhs, mapping[1], mapping[2] or {})
    end
  end
end

return M
