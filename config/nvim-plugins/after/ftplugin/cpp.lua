vim.opt_local.makeprg = "mkdir -p '%:~:h/bin' && g++ '%:~' -o '%:~:h/bin/%:t:r'"
vim.opt_local.formatprg = "clang-format"
