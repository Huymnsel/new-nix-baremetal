vim.opt_local.makeprg = "mkdir -p '%:~:h/bin' && g++ '%:~' -g3 -o '%:~:h/bin/%:t:r'"
vim.opt_local.formatprg = "clang-format"
