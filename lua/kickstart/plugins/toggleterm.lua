local lazy_nuget

local function hide_other_terminals(active)
  local terminal = require 'toggleterm.terminal'
  for _, item in ipairs(terminal.get_all()) do
    if item ~= active and item:is_open() then item:close() end
  end
end

local function switch_terminal(current, step)
  local terminal = require 'toggleterm.terminal'
  local terminals = terminal.get_all()
  if #terminals < 2 then return end

  local current_index
  for index, item in ipairs(terminals) do
    if item.id == current.id then
      current_index = index
      break
    end
  end
  if not current_index then return end

  local next_index = (current_index - 1 + step) % #terminals + 1
  local next_terminal = terminals[next_index]
  hide_other_terminals(next_terminal)
  if next_terminal:is_open() then
    next_terminal:focus()
  else
    next_terminal:open()
  end
end

local function set_terminal_mappings(term)
  local mappings = {
    ['<Tab>'] = function() switch_terminal(term, 1) end,
    ['<S-Tab>'] = function() switch_terminal(term, -1) end,
    ['+'] = function()
      hide_other_terminals()
      local terminal = require 'toggleterm.terminal'
      terminal.Terminal:new():open()
    end,
    X = function()
      hide_other_terminals(term)
      term:shutdown()
    end,
    q = function()
      hide_other_terminals(term)
      term:close()
    end,
  }

  for lhs, callback in pairs(mappings) do
    for _, mode in ipairs { 'n', 't' } do
      vim.keymap.set(mode, lhs, callback, { buffer = term.bufnr, desc = 'ToggleTerm: ' .. lhs })
    end
  end
end

return {
  'akinsho/toggleterm.nvim',
  version = '*',
  cmd = 'ToggleTerm',
  opts = {
    direction = 'horizontal',
    on_open = set_terminal_mappings,
  },
  keys = {
    {
      '<leader>np',
      function()
        if not lazy_nuget then
          lazy_nuget = require('toggleterm.terminal').Terminal:new {
            cmd = 'lazynuget',
            direction = 'float',
          }
        end
        lazy_nuget:toggle()
      end,
      desc = 'Open LazyNuGet popup',
    },
  },
}
