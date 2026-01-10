return {
  cmd = { 'clangd', '--background-index', '--fallback-style=Microsoft' },
  root_markers = { 'compile_commands.json', 'compile_flags.txt' },
  filetypes = { 'c', 'cpp' },
}
