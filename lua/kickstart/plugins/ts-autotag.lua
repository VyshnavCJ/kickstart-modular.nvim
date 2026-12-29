---@module 'lazy'
---@type LazySpec
return {
  'windwp/nvim-ts-autotag',
  event = 'InsertEnter',
  opts = {
    aliases = {
      cshtml = 'html',
      razor = 'html',
    },
  },
}
