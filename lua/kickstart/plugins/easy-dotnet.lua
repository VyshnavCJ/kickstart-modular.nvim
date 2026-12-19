return {
  'GustavEikaas/easy-dotnet.nvim',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'mfussenegger/nvim-dap',
    'nvim-telescope/telescope.nvim',
  },
  ft = { 'cs', 'csproj', 'fs', 'fsproj' },
  config = function()
    local dotnet_tools = vim.fn.expand '~/.dotnet/tools'
    if vim.fn.isdirectory(dotnet_tools) == 1 and not vim.env.PATH:find(dotnet_tools, 1, true) then
      local path_separator = vim.fn.has 'win32' == 1 and ';' or ':'
      vim.env.PATH = dotnet_tools .. path_separator .. vim.env.PATH
    end

    local dotnet_binary = vim.fn.exepath 'dotnet'
    if dotnet_binary ~= '' then
      local dotnet_root = vim.fn.fnamemodify(dotnet_binary, ':h')
      if vim.fn.isdirectory(dotnet_root) == 1 then
        vim.env.DOTNET_ROOT = dotnet_root
      end
    end

    local dotnet = require 'easy-dotnet'

    dotnet.setup {
      picker = 'telescope',
      managed_terminal = {
        auto_hide = true,
        auto_hide_delay = 1000,
        mappings = {
          next_tab = { lhs = '<Tab>', desc = 'Next terminal tab' },
          prev_tab = { lhs = '<S-Tab>', desc = 'Previous terminal tab' },
          new_terminal = { lhs = '+', desc = 'New user terminal' },
          close_terminal = { lhs = 'X', desc = 'Close current terminal tab' },
          hide_panel = { lhs = 'q', desc = 'Hide terminal panel' },
        },
      },
      projx_lsp = {
        enabled = true,
      },
      lsp = {
        enabled = true,
        preload_roslyn = true,
        restart_roslyn_on_branch_change = true,
      },
      debugger = {
        engine = 'netcoredbg',
        console = 'externalTerminal',
        auto_register_dap = true,
      },
      external_terminal = vim.fn.has 'win32' == 1 and {
        command = 'wt',
        args = { '-w', '0', 'nt', '--' },
      } or {
        command = 'osascript',
        args = {
          '-e',
          [[
            on run argv
              set commandLine to ""
              repeat with argument in argv
                set commandLine to commandLine & quoted form of (contents of argument) & " "
              end repeat
              set commandLine to "/bin/zsh -lc " & quoted form of (commandLine & "; status=$?; echo; echo 'Process exited with status ' $status '. Press Enter to close.'; read -r; exit $status")
              tell application "iTerm2"
                create window with default profile command commandLine
              end tell
            end run
          ]],
        },
      },
      test_runner = {
        auto_start_testrunner = true,
        neotest_integration = false,
      },
      auto_bootstrap_namespace = {
        type = 'file_scoped',
        enabled = true,
      },
    }

    vim.api.nvim_create_autocmd('FileType', {
      pattern = { 'csproj', 'fsproj' },
      callback = function(args)
        vim.keymap.set('n', '<leader>ar', function()
          require('easy-dotnet.csproj-mappings').add_project_reference(vim.api.nvim_buf_get_name(args.buf))
        end, { buffer = args.buf, silent = true, noremap = true, desc = 'Add project reference' })
      end,
    })

    local createfile_templates = {
      { value = 'buildprops', display = 'MSBuild Directory.Build.props File', type = 'MSBuild/props', predefined_file_name = 'Directory.Build.props' },
      { value = 'packagesprops', display = 'MSBuild Directory.Packages.props File', type = 'MSBuild/props', predefined_file_name = 'Directory.Packages.props' },
      { value = 'buildtargets', display = 'MSBuild Directory.Build.targets File', type = 'MSBuild/props', predefined_file_name = 'Directory.Build.targets' },
      { value = 'apicontroller', display = 'Api Controller', type = 'Code', extension = '.cs' },
      { value = 'interface', display = 'Interface', type = 'Code', extension = '.cs' },
      { value = 'class', display = 'Class', type = 'Code', extension = '.cs' },
      { value = 'record', display = 'Record', type = 'Code', extension = '.cs' },
      { value = 'struct', display = 'Struct', type = 'Code', extension = '.cs' },
      { value = 'enum', display = 'Enum', type = 'Code', extension = '.cs' },
      { value = 'mvccontroller', display = 'MVC Controller', type = 'Code', extension = '.cs' },
      { value = 'viewimports', display = 'MVC ViewImports', type = 'Code', extension = '.cshtml' },
      { value = 'viewstart', display = 'MVC ViewStart', type = 'Code', extension = '.cshtml' },
      { value = 'razorcomponent', display = 'Razor Component', type = 'Code', extension = '.razor' },
      { value = 'page', display = 'Razor Page', type = 'Code', extension = '.cshtml' },
      { value = 'view', display = 'Razor View', type = 'Code', extension = '.cshtml' },
      { value = 'nunit-test', display = 'NUnit 3 Test Item', type = 'Test/NUnit', extension = '.cs' },
      { value = 'gitignore', display = 'Dotnet Gitignore File', type = 'Config', predefined_file_name = '.gitignore' },
      { value = 'tool-manifest', display = 'Dotnet Local Tool Manifest File', type = 'Config', predefined_file_name = 'dotnet-tools.json' },
      { value = 'editorconfig', display = 'EditorConfig File', type = 'Config', predefined_file_name = '.editorconfig' },
      { value = 'globaljson', display = 'Global.json File', type = 'Config', predefined_file_name = 'global.json' },
      { value = 'nugetconfig', display = 'NuGet Config', type = 'Config', predefined_file_name = 'nuget.config' },
      { value = 'webconfig', display = 'Web Config', type = 'Config', predefined_file_name = 'web.config' },
      { value = 'solution', display = 'Solution', type = 'Config', extension = '.sln' },
    }

    vim.keymap.set('n', '<leader>an', function()
      local current_file = vim.api.nvim_buf_get_name(0)
      local project_path
      if current_file:match('%.csproj$') then
        project_path = current_file
      else
        local start_dir = current_file ~= '' and vim.fn.fnamemodify(current_file, ':h') or vim.fn.getcwd()
        project_path = vim.fs.find(function(name)
          return name:match('%.csproj$') ~= nil
        end, { path = start_dir, upward = true })[1]
      end

      if project_path then project_path = vim.fs.normalize(vim.fn.fnamemodify(project_path, ':p')) end
      local working_dir = project_path and vim.fs.dirname(project_path) or vim.fn.getcwd()
      local root_namespace = 'MyApp.Namespace'
      if project_path then
        local project_xml = table.concat(vim.fn.readfile(project_path), '\n')
        root_namespace = project_xml:match('<RootNamespace>%s*(.-)%s*</RootNamespace>')
          or vim.fn.fnamemodify(project_path, ':t:r')
      end

      require('easy-dotnet.picker').picker(nil, createfile_templates, function(template)
        local function create_file(name, output_dir, namespace)
          local args = { 'dotnet', 'new', template.value, '--output', output_dir }
          if name then vim.list_extend(args, { '--name', name }) end
          if namespace then vim.list_extend(args, { '--namespace', namespace }) end
          if project_path then vim.list_extend(args, { '--project', project_path }) end

          local absolute_output_dir
          if output_dir:match('^[/\\]') or output_dir:match('^%a:[/\\]') then
            absolute_output_dir = vim.fs.normalize(output_dir)
          else
            absolute_output_dir = vim.fs.normalize(vim.fs.joinpath(working_dir, output_dir))
          end

          local stdout, stderr = {}, {}
          vim.fn.jobstart(args, {
            cwd = working_dir,
            on_stdout = function(_, data)
              if data then vim.list_extend(stdout, data) end
            end,
            on_stderr = function(_, data)
              if data then vim.list_extend(stderr, data) end
            end,
            on_exit = function(_, code)
              vim.schedule(function()
                if code ~= 0 then
                  local message = table.concat(stderr, '\n')
                  if message == '' then message = table.concat(stdout, '\n') end
                  vim.notify(message ~= '' and message or 'File creation failed', vim.log.levels.ERROR)
                  return
                end

                local file_name = template.predefined_file_name or (name .. template.extension)
                local file_path = vim.fs.joinpath(absolute_output_dir, file_name)
                vim.notify('Created ' .. file_path)
                if vim.fn.filereadable(file_path) == 1 then
                  vim.cmd('edit ' .. vim.fn.fnameescape(file_path))
                end
              end)
            end,
          })
        end

        local function prompt_for_namespace(name, output_dir)
          local absolute_output_dir
          if output_dir:match('^[/\\]') or output_dir:match('^%a:[/\\]') then
            absolute_output_dir = vim.fs.normalize(output_dir)
          else
            absolute_output_dir = vim.fs.normalize(vim.fs.joinpath(working_dir, output_dir))
          end

          local separator = package.config:sub(1, 1)
          local working_prefix = working_dir:gsub('[\\/]+$', '') .. separator
          local relative_output_dir = ''
          if absolute_output_dir:sub(1, #working_prefix) == working_prefix then
            relative_output_dir = absolute_output_dir:sub(#working_prefix + 1)
          end

          local namespace_parts = {}
          for part in relative_output_dir:gsub('\\', '/'):gmatch('[^/]+') do
            if part ~= '.' and part ~= '..' then
              part = part:gsub('[^%w_]', '_')
              if part:match('^%d') then part = '_' .. part end
              table.insert(namespace_parts, part)
            end
          end

          local default_namespace = root_namespace
          if #namespace_parts > 0 then
            default_namespace = default_namespace .. '.' .. table.concat(namespace_parts, '.')
          end

          vim.ui.input({ prompt = 'Namespace: ', default = default_namespace }, function(namespace)
            if not namespace then return end
            if namespace:match('^%s*$') then
              vim.notify('Namespace cannot be empty', vim.log.levels.ERROR)
              return
            end
            create_file(name, output_dir, namespace)
          end)
        end

        local function prompt_for_output(name)
          local default_output_dir = template.value == 'page' and 'Pages' or '.'
          vim.ui.input({ prompt = 'Output directory: ', default = default_output_dir }, function(output_dir)
            if not output_dir then return end
            if output_dir:match('^%s*$') then
              vim.notify('Output directory cannot be empty', vim.log.levels.ERROR)
              return
            end

            local help = vim.system({ 'dotnet', 'new', template.value, '--help' }, { cwd = working_dir, text = true }):wait()
            local supports_namespace = ((help.stdout or '') .. (help.stderr or '')):find('--namespace', 1, true) ~= nil
            if supports_namespace then
              prompt_for_namespace(name, output_dir)
            else
              create_file(name, output_dir)
            end
          end)
        end

        if template.predefined_file_name then
          prompt_for_output(nil)
        else
          vim.ui.input({ prompt = 'Name (without extension): ' }, function(name)
            if not name then return end
            if name:match('^%s*$') then
              vim.notify('Name cannot be empty', vim.log.levels.ERROR)
              return
            end
            prompt_for_output(name)
          end)
        end
      end, 'Type')
    end, { desc = 'Create .NET file with namespace' })

    vim.keymap.set('n', '<A-t>', '<cmd>Dotnet testrunner<CR>', { nowait = true, desc = 'Toggle .NET test runner' })
    vim.keymap.set('n', '<C-A-p>', '<cmd>Dotnet debug profile default<CR>', { nowait = true, desc = 'Debug .NET default profile' })
    vim.keymap.set('n', '<C-p>', '<cmd>Dotnet run profile default<CR>', { nowait = true, desc = 'Run .NET default profile' })
    vim.keymap.set('n', '<C-b>', dotnet.build_default_quickfix, { nowait = true, desc = 'Build .NET default project' })
    vim.keymap.set({ 'n', 't' }, '<A-i>', '<cmd>Dotnet terminal toggle<CR>', {
      noremap = true,
      silent = true,
      desc = 'Toggle .NET terminal',
    })
  end,
}
