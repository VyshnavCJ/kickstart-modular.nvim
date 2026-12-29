---@module 'lazy'
---@type LazySpec
return {
  {
    'stevearc/oil.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      vim.uri = vim.uri or {}
      vim.uri.from_fname = vim.uri.from_fname or vim.uri_from_fname
      vim.uri.to_fname = vim.uri.to_fname or vim.uri_to_fname
      vim.uri.to_buf = vim.uri.to_buf or vim.uri_to_bufnr

      CustomOilBar = function()
        local path = vim.fn.expand '%'
        path = path:gsub('oil://', '')

        return '  ' .. vim.fn.fnamemodify(path, ':.')
      end

      require('oil').setup {
        columns = { 'icon' },
        keymaps = {
          ['<C-h>'] = false,
          ['<C-l>'] = false,
          ['<C-k>'] = false,
          ['<C-j>'] = false,
          ['<C-p>'] = {
            callback = function()
              local oil = require 'oil'
              local util = require 'oil.util'
              local entry = oil.get_cursor_entry()
              local preview_win = util.get_preview_win()

              if preview_win and entry and vim.w[preview_win].oil_entry_id == entry.id then
                require('oil.actions').preview.callback {}
                return
              end

              local source_width = vim.api.nvim_win_get_width(0)
              oil.open_preview({}, function(err)
                if err then return end
                local win = util.get_preview_win()
                if win and vim.api.nvim_win_get_config(win).relative == '' then vim.api.nvim_win_set_width(win, math.floor(source_width * 0.85)) end
              end)
            end,
            desc = 'Preview entry at 80% width',
            mode = 'n',
          },
          ['<M-h>'] = 'actions.select_split',
        },
        win_options = {
          winbar = '%{v:lua.CustomOilBar()}',
        },
        view_options = {
          show_hidden = true,
          is_always_hidden = function(name, _)
            local folder_skip = { 'dev-tools.locks', 'dune.lock', '_build' }
            return vim.tbl_contains(folder_skip, name)
          end,
        },
      }

      -- Open parent directory in current window
      vim.keymap.set('n', '-', '<CMD>Oil<CR>', { desc = 'Open parent directory' })

      -- Open parent directory in floating window
      vim.keymap.set('n', '<space>-', require('oil').toggle_float)
    end,
  },
}
