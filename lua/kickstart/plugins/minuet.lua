return {
  {
    'milanglacier/minuet-ai.nvim',
    config = function()
      require('minuet').setup {
        provider = 'codestral',
        provider_options = {
          codestral = {
            model = 'codestral-latest',
            end_point = 'https://codestral.mistral.ai/v1/fim/completions',
            -- Name of the environment variable holding the key.
            -- Set it in your shell: export CODESTRAL_API_KEY=...
            api_key = 'CODESTRAL_API_KEY',
            stream = true,
            optional = {
              max_tokens = 256,
              stop = { '\n\n' },
            },
          },
        },
        -- Used by the blink.cmp source (see blink-cmp.lua)
        blink = {
          enable_auto_complete = true,
        },
      }
    end,
  },
}
-- vim: ts=2 sts=2 sw=2 et
