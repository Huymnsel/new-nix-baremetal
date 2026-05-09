vim.g.mapleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.wrap = false
vim.opt.sidescrolloff = 100
vim.opt.scrolloff = 20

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
        "pyright",
        "jdtls",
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

-- For snippet babyyy ==========================================================
vim.keymap.set({ 'i', 's' }, '<c-j>', function()
    if vim.snippet.active({ direction = 1 }) then
        return '<cmd>lua vim.snippet.jump(1)<cr>'
    else
        return '<Tab>'
    end
end, { expr = true })

vim.keymap.set({ 'i', 's' }, '<c-k>', function()
    if vim.snippet.active({ direction = -1 }) then
        return '<cmd>lua vim.snippet.jump(-1)<cr>'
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
-- =============================================================================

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

-- INSTALL LAZY ================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out,                            "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end
vim.opt.rtp:prepend(lazypath)
-- =============================================================================

-- PLUGINS SETUP ===============================================================
require("lazy").setup({
    spec = {
        {
            "rebelot/kanagawa.nvim",
            config = function()
                vim.cmd.colorscheme("kanagawa-wave")
            end
        },
        {
            "nvim-treesitter/nvim-treesitter",
            dependencies = "nvim-treesitter/nvim-treesitter-textobjects",
            commit = "42fc28ba918343ebfd5565147a42a26580579482",
            config = function()
                require("nvim-treesitter.configs").setup({
                    auto_install = false,

                    matchup = {
                        enable = true,
                        enable_quotes = true,
                    },
                    incremental_selection = {
                        enable = true,
                        keymaps = {
                            init_selection = "<leader>si",
                            node_incremental = "<leader>sn",
                            node_decremental = "<leader>sm",
                        },
                    },
                    indent = { enable = true },
                    textobjects = {
                        select = {
                            enable = true,
                            lookahead = true,
                            keymaps = {
                                ["ak"] = { query = "@block.outer", desc = "around block" },
                                ["ik"] = { query = "@block.inner", desc = "inside block" },
                                ["ac"] = { query = "@class.outer", desc = "around class" },
                                ["ic"] = { query = "@class.inner", desc = "inside class" },
                                ["a?"] = { query = "@conditional.outer", desc = "around conditional" },
                                ["i?"] = { query = "@conditional.inner", desc = "inside conditional" },
                                ["af"] = { query = "@function.outer", desc = "around function " },
                                ["if"] = { query = "@function.inner", desc = "inside function " },
                                ["al"] = { query = "@loop.outer", desc = "around loop" },
                                ["il"] = { query = "@loop.inner", desc = "inside loop" },
                                ["aa"] = { query = "@parameter.outer", desc = "around argument" },
                                ["ia"] = { query = "@parameter.inner", desc = "inside argument" },
                            },
                        },
                        move = {
                            enable = true,
                            set_jumps = true,
                            goto_next_start = {
                                ["]k"] = { query = "@block.outer", desc = "Next block start" },
                                ["]f"] = { query = "@function.outer", desc = "Next function start" },
                                ["]a"] = { query = "@parameter.inner", desc = "Next parameter start" },
                            },
                            goto_next_end = {
                                ["]K"] = { query = "@block.outer", desc = "Next block end" },
                                ["]F"] = { query = "@function.outer", desc = "Next function end" },
                                ["]A"] = { query = "@parameter.inner", desc = "Next parameter end" },
                            },
                            goto_previous_start = {
                                ["[k"] = { query = "@block.outer", desc = "Previous block start" },
                                ["[f"] = { query = "@function.outer", desc = "Previous function start" },
                                ["[a"] = { query = "@parameter.inner", desc = "Previous parameter start" },
                            },
                            goto_previous_end = {
                                ["[K"] = { query = "@block.outer", desc = "Previous block end" },
                                ["[F"] = { query = "@function.outer", desc = "Previous function end" },
                                ["[A"] = { query = "@parameter.inner", desc = "Previous parameter end" },
                            },
                        },
                        swap = {
                            enable = true,
                            swap_next = {
                                [">K"] = { query = "@block.outer", desc = "Swap next block" },
                                [">F"] = { query = "@function.outer", desc = "Swap next function" },
                                [">A"] = { query = "@parameter.inner", desc = "Swap next parameter" },
                            },
                            swap_previous = {
                                ["<K"] = { query = "@block.outer", desc = "Swap previous block" },
                                ["<F"] = { query = "@function.outer", desc = "Swap previous function" },
                                ["<A"] = { query = "@parameter.inner", desc = "Swap previous parameter" },
                            },
                        },
                    },
                })
            end,
        },
        -- DEBUGGER ================================================================
        {
            "mfussenegger/nvim-dap",
            dependencies = {
              {
                "rcarriga/nvim-dap-ui",
                dependencies = { "nvim-neotest/nvim-nio" },
                keys = {
                  { "<leader>du", function() require("dapui").toggle() end,                                             desc = "Debug: toggle UI", },
                },
                opts = {
                  icons = { expanded = "▾", collapsed = "▸", current_frame = "*" },
                  controls = {
                    icons = {
                      pause = "⏸",
                      play = "▶",
                      step_into = "⏎",
                      step_over = "⏭",
                      step_out = "⏮",
                      step_back = "b",
                      run_last = "▶▶",
                      terminate = "⏹",
                      disconnect = "⏏",
                    },
                  },
                },
                config = function(_, opts)
                  local dap = require("dap")
                  local dapui = require("dapui")
                  dapui.setup(opts)
                  dap.listeners.after.event_initialized["dapui_config"] = function()
                    dapui.open({})
                  end
                  dap.listeners.before.event_terminated["dapui_config"] = function()
                    dapui.close({})
                  end
                  -- dap.listeners.before.event_exited["dapui_config"] = function()
                  --   dapui.close({})
                  -- end
                end,
              },
              { "theHamsta/nvim-dap-virtual-text", opts = {}, },
            },
            keys = {
              { "<leader>dc",  function() require("dap").continue() end,                                             desc = "Debug: start/continue", },
              { "<leader>dsi", function() require("dap").step_into() end,                                            desc = "Debug: step into", },
              { "<leader>db",  function() require("dap").toggle_breakpoint() end,                                    desc = "Debug: breakpoint toggle", },
              { "<leader>dB",  function() require("dap").set_breakpoint(vim.fn.input "Breakpoint condition: ") end,  desc = "Debug: breakpoint conditional", },
              { "<leader>dl",  function() require("dap").run_last() end,                                             desc = "Debug: last configuration", },
            },
            config = function()
              local dap = require('dap')
              local dapui = require('dapui')
              local dap_utils = require("dap.utils")

              local cwd = vim.fn.getcwd()

              local path = vim.fs.joinpath(cwd, "bin")

              local exec_opts = {
                path = path,
                executables = true,
                filter = function(exec)
                  return not exec:match("%.so([.0-9]*)")
                end,
              }

              dap.adapters.gdb = {
                id = "gdb",
                type = "executable",
                command = "gdb",
                args = { "--quiet", "--interpreter=dap", "--eval-command", "set print pretty on" },
              }
              dap.configurations.c = {
                {
                  name = "Run executable (GDB)",
                  type = "gdb",
                  request = "launch",
                  console = "integratedTerminal",
                  program = function()
                    return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
                  end,
                  args = {},
                  sourceFileMap = {
                    ["/"] = cwd,
                  },
                  -- runInTerminal = true,
                  cwd = "${workspaceFolder}",
                  stopAtBeginningOfMainSubprogram = false,
                },
                {
                  name = "Run executable with arguments (GDB)",
                  type = "gdb",
                  request = "launch",
                  program = function()
                    return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
                  end,
                  args = function()
                    local args_str = vim.fn.input({
                      prompt = "Arguments: ",
                    })
                    return vim.split(args_str, " +")
                  end
                },
                {
                  name = "Attach to process (GDB)",
                  type = "gdb",
                  request = "attach",
                  processId = require("dap.utils").pick_process,
                },
              }
              dap.configurations.cpp = dap.configurations.c

              -- dapui.setup({
              --   icons = { expanded = "▾", collapsed = "▸", current_frame = "*" },
              --   controls = {
              --     icons = {
              --       pause = "⏸",
              --       play = "▶",
              --       step_into = "⏎",
              --       step_over = "⏭",
              --       step_out = "⏮",
              --       step_back = "b",
              --       run_last = "▶▶",
              --       terminate = "⏹",
              --       disconnect = "⏏",
              --     },
              --   },
              -- })

              -- dap.listeners.after.event_initialized["dapui_config"] = dapui.open
              -- dap.listeners.before.event_terminated["dapui_config"] = dapui.close
              -- dap.listeners.before.event_exited["dapui_config"] = dapui.close
              -- require("nvim-dap-virtual-text").setup()
            end,
          },
          -- DEBUGGER END ============================================================
        },
        install = { colorscheme = { "habamax" } },
        -- Disable auto check for updates:
        checker = { enabled = false },
      })

      -- =============================================================================
      -- vim: sw=2
