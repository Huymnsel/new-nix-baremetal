vim.opt_local.expandtab = false

local function expand_sop()
  vim.snippet.expand("System.out.println(\"${1:var} := \" + ${1});$0")
end

vim.keymap.set('i', '<C-l>', expand_sop, { buffer=true, desc = "Insert logging System.out.println" })
vim.api.nvim_buf_create_user_command(0, 'JaOutLogSOP', expand_sop, {})
-- #############################################################################
local function put_sop()
  vim.snippet.expand("System.out.println($0);")
end

-- vim.keymap.set('i', '<C-m>', put_sop, { buffer=true, desc = "Insert System.out.println message" })
vim.api.nvim_buf_create_user_command(0, 'JaOutSOP', put_sop, {})
-- #############################################################################
local function log_variable()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()

  local var = vim.fn.expand('<cword>')
  if var == "" then return end

  local start_col = vim.fn.matchstrpos(line, '\\<' .. var .. '\\>', col - #var)[2]
  local end_col = vim.fn.matchstrpos(line, '\\<' .. var .. '\\>', col - #var)[3]

  vim.api.nvim_buf_set_text(0, row - 1, start_col, row - 1, end_col, {})

  vim.api.nvim_win_set_cursor(0, { row, start_col })

  local snip = [[System.out.println("DEBUG: ]] .. var .. [[ = " + ]] .. var .. [[);$0]]

  vim.snippet.expand(snip)
end

vim.keymap.set("n", "<leader>lv", log_variable, { buffer=true })
-- #############################################################################
local function expand_java_foreach()
  local snip = [[
for (${1:Type} ${2:item} : ${3:collection}) {
	$0
}]]

  vim.snippet.expand(snip)
end

vim.keymap.set("i", "<C-f>", expand_java_foreach, { buffer=true, desc = "Insert for-each loop" })
vim.api.nvim_buf_create_user_command(0, 'JaLoopForEach', expand_sop, {})
-- #############################################################################
local function public_constructor()
  local filename = vim.fn.expand("%:t:r")
  local snip = [[
public ${1:]] .. filename .. [[}($2) {
	super();$0
}]]

  vim.snippet.expand(snip)
end

vim.keymap.set("i", "<C-b>pc", public_constructor, { buffer=true, desc = "Insert Public Constructor" })
vim.api.nvim_buf_create_user_command(0, 'JaSnipPubConstructor', public_constructor, {})
-- #############################################################################
local function public_method()
  local snip = [[
public ${1:method}($2) {
	$0
}]]

  vim.snippet.expand(snip)
end

vim.keymap.set("i", "<C-b>pc", public_method, { buffer=true, desc = "Insert Public Method" })
vim.api.nvim_buf_create_user_command(0, 'JaSnipPubMethod', public_method, {})
-- #############################################################################
local function public_class()
  local snip = [[
public class ${1:name} $2 {
	$0
}]]
  vim.snippet.expand(snip)
end

vim.keymap.set("i", "<C-b>pa", public_class, { buffer=true, desc = "Insert Public Class" })
