---@module 'lazy'
---@type LazySpec
return {
  {
    'rest-nvim/rest.nvim',
    ft = { 'http' },
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    init = function()
      vim.filetype.add { extension = { http = 'http' } }
    end,
    keys = {
      { '<leader>R', '<cmd>Rest run<cr>', desc = 'Run HTTP request' },
    },
  },
}
