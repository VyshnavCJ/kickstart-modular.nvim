---@module 'lazy'
---@type LazySpec
return {
  'catgoose/nvim-colorizer.lua',
  event = 'BufReadPre',
  opts = {
    options = {
      parsers = {
        css = true,
        css_fn = true,
        names = { enable = false },
        tailwind = { enable = true },
      },
    },
    filetypes = {
      '*',
    },
  },
}
