local M = {}

local STATUS_LINE = "^([ ACDIMRX?!~][ MC][ L][ +][ SX][ KOTB][ C]) (.+)$"

local file_hl = {
  A = "Added",
  D = "Removed",
  M = "Changed",
  R = "Changed",
  ["!"] = "DiagnosticWarn",
  ["~"] = "DiagnosticWarn",
}

local labels = {
  { 1, "C", "content conflict", "DiagnosticError" },
  { 2, "C", "property conflict", "DiagnosticError" },
  { 7, "C", "tree conflict", "DiagnosticError" },
  { 2, "M", "properties", "Changed" },
  { 3, "L", "working-copy lock" },
  { 4, "+", "with history" },
  { 5, "S", "switched" },
  { 5, "X", "file external" },
  { 6, "K", "lock token" },
  { 1, "X", "external" },
  { 1, "I", "ignored" },
  { 1, "~", "obstructed", "DiagnosticWarn" },
  { 1, "!", "missing/incomplete", "DiagnosticWarn" },
}

local function finder(opts, ctx)
  local args = { "status", "--non-interactive" }
  if not opts.include_externals then
    args[#args + 1] = "--ignore-externals"
  end
  if opts.show_ignored then
    args[#args + 1] = "--no-ignore"
  end
  return require("snacks.picker.source.proc").proc(ctx:opts({
    cmd = "svn",
    cwd = opts.cwd,
    args = args,
    transform = function(item)
      local status, file = item.text:match(STATUS_LINE)
      if not status or status == "       " then
        return false
      end
      item.cwd, item.file, item.svn_status = opts.cwd, file, status
      item.text = file
      item.conflict_rank = status:find("C", 1, true) and 1 or 0
    end,
  }), ctx)
end

local function format(item, picker)
  local status = item.svn_status
  local hl = item.conflict_rank == 1 and "DiagnosticError" or file_hl[status:sub(1, 1)] or "Comment"
  local ret = { { status .. " ", hl } }
  vim.list_extend(ret, require("snacks.picker.format").file(item, picker))
  for _, label in ipairs(labels) do
    if status:sub(label[1], label[1]) == label[2] then
      ret[#ret + 1] = { " [" .. label[3] .. "]", label[4] or "Comment" }
    end
  end
  return ret
end

local function preview(ctx)
  local p = require("snacks.picker.preview")
  local item = ctx.item
  local state = item.svn_status:sub(1, 1)
  if item.svn_status:sub(7, 7) == "C" then
    local target = vim.fs.joinpath(item.cwd, item.file)
    if target:find("@", 1, true) then
      target = target .. "@"
    end
    return p.cmd({ "svn", "info", "--non-interactive", "--", target }, ctx, { term = false })
  elseif state == "?" or state == "I" or state == "X"
    or (state == " " and item.svn_status:sub(2, 2) == " " and item.svn_status:sub(5, 5) == "X") then
    return p.file(ctx)
  elseif state == "!" then
    return ctx.preview:notify("Missing or incomplete in the working copy")
  elseif state == "~" then
    return ctx.preview:notify("Obstructed: the working-copy node has the wrong kind")
  end
  return p.cmd({
    "svn", "diff", "--non-interactive", "--internal-diff", "--depth", "empty", "--", item.file,
  }, ctx, { ft = "diff" })
end

M.source = {
  title = "SVN Status",
  finder = finder,
  format = format,
  preview = preview,
  confirm = "jump",
  matcher = { sort_empty = true },
  sort = { fields = { "score:desc", "conflict_rank:desc", "text" } },
  previewers = { diff = { style = "syntax" } },
}

function M.open()
  if vim.fn.executable("svn") ~= 1 then
    return Snacks.notify.warn("svn executable not found", { title = "SVN Status" })
  end
  local root = vim.fs.root(0, ".svn") or vim.fs.root(vim.fn.getcwd(), ".svn")
  if not root then
    return Snacks.notify.warn("Not in an SVN working copy", { title = "SVN Status" })
  end
  return Snacks.picker.pick("svn_status", { cwd = root })
end

return M
