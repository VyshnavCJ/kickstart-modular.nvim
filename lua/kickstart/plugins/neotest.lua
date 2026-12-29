---@module 'lazy'
---@type LazySpec
return {
  'nvim-neotest/neotest',
  dependencies = {
    'nvim-neotest/nvim-nio',
    'antoinemadec/FixCursorHold.nvim',
    'nvim-neotest/neotest-jest',
    'marilari88/neotest-vitest',
  },
  keys = {
    { '<leader>tn', function() require('neotest').run.run() end, desc = 'Test: run nearest' },
    { '<leader>tf', function() require('neotest').run.run(vim.fn.expand '%:p') end, desc = 'Test: run file' },
    { '<leader>ta', function() require('neotest').run.run(vim.fn.getcwd()) end, desc = 'Test: run all' },
    { '<leader>ts', function() require('neotest').summary.toggle() end, desc = 'Test: toggle summary' },
    { '<leader>to', function() require('neotest').output.open { enter = true } end, desc = 'Test: open output' },
    { '<leader>td', function() require('neotest').run.run { strategy = 'dap' } end, desc = 'Test: debug nearest' },
    { '<leader>tx', function() require('neotest').run.stop() end, desc = 'Test: stop' },
  },
  config = function()
    require('neotest').setup {
      adapters = {
        require 'neotest-jest',
        require 'neotest-vitest',
      },
    }
  end,
}
