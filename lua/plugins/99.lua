return {
  "ThePrimeagen/99",
  keys = {
    {
      "<leader>9",
      "",
      mode = { "n", "v" },
      desc = "99",
    },
    {
      "<leader>9v",
      function()
        require("99").visual({})
      end,
      mode = "v",
      desc = "99 visual selection",
    },
    {
      "<leader>9o",
      function()
        require("99").open()
      end,
      desc = "99 Open",
    },
    {
      "<leader>9x",
      function()
        require("99").stop_all_requests()
      end,
      mode = "n",
      desc = "99 stop all requests",
    },
    {
      "<leader>9s",
      function()
        require("99").search({})
      end,
      mode = "n",
      desc = "99 search",
    },
    {
      "<leader>9w",
      function()
        require("99").Extensions.Worker.set_work()
      end,
      mode = "n",
      desc = "99 set work item",
    },
    {
      "<leader>9W",
      function()
        require("99").Extensions.Worker.search()
      end,
      mode = "n",
      desc = "99 worker search",
    },
    {
      "<leader>9t",
      function()
        require("99").tutorial({})
      end,
      mode = "n",
      desc = "99 tutorial",
    },
    {
      "<leader>9l",
      function()
        require("99").view_logs()
      end,
      mode = "n",
      desc = "99 view logs",
    },
    {
      "<leader>9V",
      function()
        require("99").vibe()
      end,
      mode = "n",
      desc = "99 worker vibe",
    },
  },
  config = function()
    local _99 = require("99")

    -- For logging that is to a file if you wish to trace through requests
    -- for reporting bugs, i would not rely on this, but instead the provided
    -- logging mechanisms within 99.  This is for more debugging purposes
    local cwd = vim.uv.cwd()
    local basename = vim.fs.basename(cwd)
    -- 99 runs the literal command "claude" with vim.system. That bypasses
    -- the shell, so the zsh alias "claude=claude-allseas" has no effect.
    -- Replace the binary name with the Allseas Foundry wrapper.
    local provider = _99.Providers.ClaudeCodeProvider
    local build_command = provider._build_command
    provider._build_command = function(self, query, context)
      local command = build_command(self, query, context)
      command[1] = "claude-allseas"
      return command
    end

    _99.setup({
      provider = provider,
      -- Match the default model of the claude-allseas wrapper.
      model = "claude-fable-5-1",
      logger = {
        level = _99.DEBUG,
        path = "/tmp/" .. basename .. ".99.debug",
        print_on_error = true,
      },
      -- When setting this to something that is not inside the CWD tools
      -- such as claude code or opencode will have permission issues
      -- and generation will fail refer to tool documentation to resolve
      -- https://opencode.ai/docs/permissions/#external-directories
      -- https://code.claude.com/docs/en/permissions#read-and-edit
      tmp_dir = "./.tmp",

      --- Completions: #rules and @files in the prompt buffer
      completion = {
        -- I am going to disable these until i understand the
        -- problem better.  Inside of cursor rules there is also
        -- application rules, which means i need to apply these
        -- differently
        -- cursor_rules = "<custom path to cursor rules>"

        --- A list of folders where you have your own SKILL.md
        --- Expected format:
        --- /path/to/dir/<skill_name>/SKILL.md
        ---
        --- Example:
        --- Input Path:
        --- "scratch/custom_rules/"
        ---
        --- Output Rules:
        --- {path = "scratch/custom_rules/vim/SKILL.md", name = "vim"},
        --- ... the other rules in that dir ...
        ---
        custom_rules = {
          "scratch/custom_rules/",
        },

        --- Configure @file completion (all fields optional, sensible defaults)
        files = {
          -- enabled = true,
          -- max_file_size = 102400,     -- bytes, skip files larger than this
          -- max_files = 5000,            -- cap on total discovered files
          -- exclude = { ".env", ".env.*", "node_modules", ".git", ... },
        },
        --- File Discovery:
        --- - In git repos: Uses `git ls-files` which automatically respects .gitignore
        --- - Non-git repos: Falls back to filesystem scanning with manual excludes
        --- - Both methods apply the configured `exclude` list on top of gitignore

        --- What autocomplete engine to use. Defaults to native (built-in) if not specified.
        source = "native", -- "native" (default), "cmp", or "blink"
      },

      --- WARNING: if you change cwd then this is likely broken
      --- ill likely fix this in a later change
      ---
      --- md_files is a list of files to look for and auto add based on the location
      --- of the originating request.  That means if you are at /foo/bar/baz.lua
      --- the system will automagically look for:
      --- /foo/bar/AGENT.md
      --- /foo/AGENT.md
      --- assuming that /foo is project root (based on cwd)
      md_files = {
        "AGENT.md",
      },
    })
  end,
}
