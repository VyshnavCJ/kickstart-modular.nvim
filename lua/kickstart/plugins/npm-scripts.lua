---@module 'lazy'
---@type LazySpec
return {
  'antonk52/npm_scripts.nvim',
  ft = 'json',
  keys = {
    { '<leader>nr', function() require('npm_scripts').run_buffer_script() end, desc = 'npm: run buffer script' },
    { '<leader>nw', function() require('npm_scripts').run_workspace_script() end, desc = 'npm: run workspace script' },
    { '<leader>na', function() require('npm_scripts').run_from_all() end, desc = 'npm: run script from all projects' },
  },
}
