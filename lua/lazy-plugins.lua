-- [[ Configure and install plugins ]]
--
--  To check the current status of your plugins, run
--    :Lazy
--
--  You can press `?` in this menu for help. Use `:q` to close the window
--
--  To update plugins you can run
--    :Lazy update
--
-- NOTE: Here is where you install your plugins.
require('lazy').setup({
  -- NOTE: Plugins can be added via a link or github org/name. To run setup automatically, use `opts = {}`
  { 'NMAC427/guess-indent.nvim', opts = {} },

  -- modular approach: using `require 'path.name'` will
  -- include a plugin definition from file lua/path/name.lua

  require 'kickstart.plugins.gitsigns',

  require 'kickstart.plugins.sidekick',

  -- Disabled inline ghost text; using sidekick.nvim NES instead
  -- require 'kickstart.plugins.copilot',

  require 'kickstart.plugins.treesitter-textobjects',

  require 'kickstart.plugins.nvim-surround',

  require 'kickstart.plugins.trouble',

  require 'kickstart.plugins.none-ls',

  require 'kickstart.plugins.easy-dotnet',

  require 'kickstart.plugins.snippets',

  require 'kickstart.plugins.debug-inline',

  require 'kickstart.plugins.vimobession',

  require 'kickstart.plugins.lazygit',

  require 'kickstart.plugins.toggleterm',

  require 'kickstart.plugins.vim-tmux-navigator',

  require 'kickstart.plugins.which-key',

  require 'kickstart.plugins.telescope',

  require 'kickstart.plugins.lspconfig',

  require 'kickstart.plugins.conform',

  require 'kickstart.plugins.blink-cmp',

  -- Minuet (Codestral) is set up in lua/kickstart/plugins/minuet.lua but disabled
  -- for now; uncomment to switch the blink.cmp source back to minuet.
  -- require 'kickstart.plugins.minuet',

  require 'kickstart.plugins.tokyonight',

  require 'kickstart.plugins.todo-comments',

  require 'kickstart.plugins.mini',

  require 'kickstart.plugins.treesitter',

  require 'kickstart.plugins.render-markdown',

  require 'kickstart.plugins.debug',

  require 'kickstart.plugins.indent_line',

  require 'kickstart.plugins.lint',

  require 'kickstart.plugins.autopairs',

  require 'kickstart.plugins.oil',

  require 'kickstart.plugins.undotree',

  require 'kickstart.plugins.comment',

  require 'kickstart.plugins.harpoon',

  require 'kickstart.plugins.vim-dadbod',

  require 'kickstart.plugins.rest',

  require 'kickstart.plugins.neotest',

  require 'kickstart.plugins.colorizer',

  require 'kickstart.plugins.package-info',

  require 'kickstart.plugins.better-ts-errors',

  require 'kickstart.plugins.npm-scripts',

  require 'kickstart.plugins.ts-autotag',

  require 'kickstart.plugins.ts-comments',

  -- The following comments only work if you have downloaded the kickstart repo, not just copy pasted the
  -- init.lua. If you want these files, they are in the repository, so you can just download them and
  -- place them in the correct locations.

  -- NOTE: Next step on your Neovim journey: Add/Configure additional plugins for Kickstart
  --
  --  Here are some example plugins that I've included in the Kickstart repository.
  --  Uncomment any of the lines below to enable them (you will need to restart nvim).
  --
  -- require 'kickstart.plugins.debug',
  -- require 'kickstart.plugins.indent_line',
  -- require 'kickstart.plugins.lint',
  -- require 'kickstart.plugins.autopairs',
  -- require 'kickstart.plugins.neo-tree',

  -- NOTE: The import below can automatically add your own plugins, configuration, etc from `lua/custom/plugins/*.lua`
  --    This is the easiest way to modularize your config.
  --
  --  Uncomment the following line and add your plugins to `lua/custom/plugins/*.lua` to get going.
  -- { import = 'custom.plugins' },
  --
  -- For additional information with loading, sourcing and examples see `:help lazy.nvim-🔌-plugin-spec`
  -- Or use telescope!
  -- In normal mode type `<space>sh` then write `lazy.nvim-plugin`
  -- you can continue same window with `<space>sr` which resumes last telescope search
}, { ---@diagnostic disable-line: missing-fields
  rocks = {
    hererocks = true,
  },
  ui = {
    -- If you are using a Nerd Font: set icons to an empty table which will use the
    -- default lazy.nvim defined Nerd Font icons, otherwise define a unicode icons table
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

-- vim: ts=2 sts=2 sw=2 et
