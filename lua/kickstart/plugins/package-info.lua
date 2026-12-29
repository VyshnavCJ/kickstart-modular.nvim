---@module 'lazy'
---@type LazySpec
return {
  'vuki656/package-info.nvim',
  dependencies = { 'MunifTanjim/nui.nvim' },
  ft = 'json',
  config = function()
    require('package-info').setup {
      autostart = true,
      hide_up_to_date = false,
    }

    vim.keymap.set('n', '<leader>ns', '<cmd>PackageInfoShow<CR>', { desc = 'Package: show versions', silent = true })
    vim.keymap.set('n', '<leader>nu', '<cmd>PackageInfoUpdate<CR>', { desc = 'Package: update dependency', silent = true })
    vim.keymap.set('n', '<leader>nd', '<cmd>PackageInfoDelete<CR>', { desc = 'Package: delete dependency', silent = true })
    vim.keymap.set('n', '<leader>ni', '<cmd>PackageInfoInstall<CR>', { desc = 'Package: install dependency', silent = true })
    vim.keymap.set('n', '<leader>nc', '<cmd>PackageInfoChangeVersion<CR>', { desc = 'Package: change dependency version', silent = true })
  end,
}
