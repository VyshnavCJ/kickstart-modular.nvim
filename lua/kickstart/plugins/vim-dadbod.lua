---@module 'lazy'
---@type LazySpec
return {
  {
    'kristijanhusak/vim-dadbod-ui',
    dependencies = {
      { 'tpope/vim-dadbod', lazy = true },
      {
        'kristijanhusak/vim-dadbod-completion',
        lazy = true,
        ft = { 'sql', 'mysql', 'plsql' },
      },
    },
    cmd = {
      'DBUI',
      'DBUIToggle',
      'DBUIAddConnection',
      'DBUIFindBuffer',
    },
    keys = {
      { '<leader>Du', '<cmd>DBUIToggle<cr>', desc = 'Toggle [D]atabase [u]I' },
      { '<leader>Da', '<cmd>DBUIAddConnection<cr>', desc = '[A]dd database connection' },
    },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
    end,
  },
}
