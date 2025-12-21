vim.g.mapleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.wrap = false
vim.opt.sidescrolloff = 100
vim.opt.scrolloff = 5

vim.opt.winborder = "rounded"
vim.opt.winblend = 15
vim.opt.signcolumn = "yes"

vim.opt.undofile = true
vim.opt.pumheight = 10
-- vim.opt.conceallevel = 0

vim.opt.path = ".,,,**"
vim.opt.virtualedit = "block"

vim.opt.foldmethod = "indent"
vim.opt.foldexpr = "nvim_treesitter#foldexpr()"
vim.opt.foldlevel = 99

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4

vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.smarttab = true
vim.opt.smartcase = true
vim.opt.ignorecase = true

vim.opt.list = true

vim.opt.listchars = {
    tab = '» ',
    lead = '·',
    trail = '•',
    nbsp = '␣',
    extends = '⟩',
    precedes = '⟨',
    eol = '↲',
}

vim.opt.fillchars = {
    fold = ' ',
    foldopen = '▾',
    foldclose = '▸',
}

vim.cmd([[set noswapfile]])
-- vim.cmd([[set path+=**]])

vim.cmd [[set completeopt=menu,popup,menuone]]

vim.lsp.enable(
	{
        "lua_ls",
        "clangd",
        "tinymist",
	}
)

vim.api.nvim_create_autocmd('LspAttach', {
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client:supports_method('textDocument/completion') then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = false })
			vim.keymap.set("i", "<c-space>", "<c-x><c-o>")
		end
	end,
})

vim.diagnostic.config({
	virtual_lines = {
		current_line = true,
	}
})

local map = vim.keymap.set
map("n", "<leader>w", ":write<cr>")
map("n", "<leader>s", ":update<cr>:source<cr>")
map("n", "<leader>h", ":h ")
map("n", "<leader>c", ":edit $MYVIMRC<cr>")
map("n", "<leader>bb", ":edit #<cr>")
-- map("n", "<leader>cd", ":cd %:h<cr>")
map("n", "<leader>bd", ":bdelete")
map("n", "<leader>bn", ":bnext<CR>", { desc = "Next buffer" })
map("n", "<leader>bp", ":bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader>be", ":b ", { desc = "Edit buffer" })

vim.keymap.set('i', '<Tab>', function()
    return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true })

vim.keymap.set("n", "<C-Up>", ":resize +2<CR>", { desc = "Increase window height" })
vim.keymap.set("n", "<C-Down>", ":resize -2<CR>", { desc = "Decrease window height" })
vim.keymap.set("n", "<C-Left>", ":vertical resize -2<CR>", { desc = "Decrease window width" })
vim.keymap.set("n", "<C-Right>", ":vertical resize +2<CR>", { desc = "Increase window width" })

vim.keymap.set("n", "<A-j>", ":m .+1<CR>==", { desc = "Move line down" })
vim.keymap.set("n", "<A-k>", ":m .-2<CR>==", { desc = "Move line up" })
vim.keymap.set("v", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
vim.keymap.set("v", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- For snippet babyyy =====================================
vim.keymap.set({ 'i', 's' }, '<c-j>', function()
  if vim.snippet.active({ direction = 1 }) then
    return '<cmd>lua vim.snippet.jump(1)<cr>'
  else
    return '<Tab>'
  end
end, { expr = true })

vim.keymap.set({ 'i', 's' }, '<c-k>', function()
  if vim.snippet.active({ direction = -1 }) then
    return '<cmd>lua vim.snippet.jump(1)<cr>'
  else
    return '<Tab>'
  end
end, { expr = true })

-- vim.keymap.set({ 'i', 's' }, '<S-Tab>', function()
--   if vim.snippet.active({ direction = -1 }) then
--     return '<cmd>lua vim.snippet.jump(-1)<cr>'
--   else
--     return '<Tab>'
--   end
-- end, { expr = true })
-- ========================================================

map("n", "<leader>ls", ":ls<cr>")

map("n", "<leader>tls", ":!ls<cr>")

map("n", "<leader>qa", ":qa<cr>")
map("n", "<leader>qs", ":mksession")
map("n", "<leader>ql", ":source Session.vim")
map("n", "<leader>qd", ":cd ")
map("n", "<leader>e", ":e ")

map("x", "<leader>p", '"_dP', { desc = "Paste without yanking" })
map({ "n", "v" }, "<leader>d", '"_d', { desc = "Delete without yanking" })
map({ "n", "v" }, "<leader>C", '"_C', { desc = "Change till end without yanking" })
map({ "v" }, "<leader>c", '"_c', { desc = "Change  without yanking" })

map("n", "<leader>ow", ":set wrap<C-Left>")

map({ 'n', 'v' }, '<leader>n', ':norm ')

-- USEFUL FUNCTIONS
--
-- Copy Full File-Path
vim.keymap.set("n", "<leader>pa", function()
	local path = vim.fn.expand("%:p")
	vim.fn.setreg("+", path)
	print("file:", path)
end)

-- Basic autocommands
local augroup = vim.api.nvim_create_augroup("UserConfig", {})

-- Highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  callback = function()
    vim.highlight.on_yank()
  end,
})

-- Return to last edit position when opening files
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Set filetype-specific settings
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "lua", "python" },
  callback = function()
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "markdown", "text" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- Disable line numbers in terminal
vim.api.nvim_create_autocmd("TermOpen", {
  group = augroup,
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
  end,
})

-- Create directories when saving files
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup,
  callback = function()
    local dir = vim.fn.expand('<afile>:p:h')
    if vim.fn.isdirectory(dir) == 0 then
      vim.fn.mkdir(dir, 'p')
    end
  end,
})
