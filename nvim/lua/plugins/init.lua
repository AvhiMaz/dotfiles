return {
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = function()
      return require "configs.snacks"
    end,
    keys = {
      { "<C-/>", function() Snacks.terminal.toggle() end },
      { "<C-_>", function() Snacks.terminal.toggle() end },
      { "<C-/>", "<cmd>hide<cr>", mode = "t" },
      { "<C-_>", "<cmd>hide<cr>", mode = "t" },
      { "<leader>ft", function() require("configs.terminal-picker").pick() end },
    },
  },

  {
    "ellisonleao/gruvbox.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("gruvbox").setup {
        overrides = {
          Comment = { italic = true, fg = "#928374" },
        },
      }
      vim.o.background = "dark"
      vim.cmd.colorscheme "gruvbox"
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "gruvbox",
        component_separators = "|",
        section_separators = "",
      },
      sections = {
        lualine_x = {
          {
            function() return "󰚩 Copilot" end,
            color = function()
              local ok, client = pcall(function() return require("copilot.client").get() end)
              if ok and client then
                return { fg = "#fabd2f" }
              end
              return { fg = "#665c54" }
            end,
          },
          "encoding",
          "fileformat",
          "filetype",
        },
      },
    },
  },

  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    opts = require "configs.conform",
  },

  {
    "williamboman/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonUninstall" },
    opts = {},
  },

  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    dependencies = { "mason.nvim" },
    opts = {
      ensure_installed = {
        "typescript-language-server",
        "tailwindcss-language-server",
        "eslint-lsp",
        "html-lsp",
        "css-lsp",
        "json-lsp",
        "gopls",
        "clangd",
        "mdx-analyzer",
        "prettier",
        "stylua",
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "mason.nvim" },
    config = function()
      require "configs.lspconfig"
    end,
  },

  {
    "mrcjkb/rustaceanvim",
    version = "^9",
    ft = { "rust" },
    dependencies = "neovim/nvim-lspconfig",
    config = function()
      vim.g.rustaceanvim = require "configs.rustaceanvim"
    end,
  },

  {
    "hrsh7th/nvim-cmp",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-cmdline",
      "dmitmel/cmp-cmdline-history",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      require "configs.cmp"
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup {}

      vim.filetype.add { extension = { mdx = "mdx" } }
      vim.treesitter.language.register("markdown", "mdx")

      local langs = {
        "vim", "lua", "vimdoc", "query",
        "html", "css",
        "rust", "toml",
        "json", "javascript", "typescript", "tsx",
        "markdown", "markdown_inline",
        "c", "cpp", "bash", "yaml",
      }
      local installed = require("nvim-treesitter.config").get_installed "parsers"
      local missing = vim.tbl_filter(function(lang)
        return not vim.tbl_contains(installed, lang)
      end, langs)
      if #missing > 0 then
        require("nvim-treesitter").install(missing, { max_jobs = 1 })
      end

      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          pcall(vim.treesitter.start, args.buf)
        end,
      })
    end,
  },

  {
    "pwntester/octo.nvim",
    cmd = "Octo",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    opts = {},
  },

  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<cr>" },
      {
        "<leader>fF",
        function()
          require("configs.telescope-dir").pick_dir()
        end,
      },
      {
        "<leader>fA",
        function()
          require("configs.telescope-dir").find_files_anywhere()
        end,
      },
      { "<leader>fw", "<cmd>Telescope live_grep<cr>" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>" },
      { "<leader>fo", "<cmd>Telescope oldfiles<cr>" },
      { "<leader>dt", "<cmd>Telescope diagnostics<cr>" },
      { "<leader>fy", "<cmd>Telescope neoclip<cr>" },
    },
  },

  {
    "mbbill/undotree",
    cmd = "UndotreeToggle",
    keys = {
      { "<leader>u", "<cmd>UndotreeToggle<cr>" },
    },
  },

  {
    "AckslD/nvim-neoclip.lua",
    dependencies = { "nvim-telescope/telescope.nvim" },
    event = "VeryLazy",
    config = function()
      require("neoclip").setup()
      require("telescope").load_extension "neoclip"
    end,
  },

  {
    "stevearc/oil.nvim",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
      "refractalize/oil-git-status.nvim",
    },
    lazy = false,
    keys = {
      { "<leader>e", "<cmd>Oil<cr>" },
    },
    config = function()
      local oil = require "oil"
      oil.setup {
        default_file_explorer = true,
        view_options = { show_hidden = true },
        win_options = { signcolumn = "yes:2" },
        preview_win = { update_on_cursor_moved = false, preview_method = "fast_scratch" },
      }
      require("oil-git-status").setup {}

      local util = require "oil.util"
      local opening

      local function auto_preview()
        if vim.bo.filetype ~= "oil" or not vim.b.oil_ready or util.is_visual_mode() then
          return
        end
        if opening and vim.uv.now() - opening < 1000 then
          return
        end
        local entry = oil.get_cursor_entry()
        local dir = oil.get_current_dir()
        if not entry or (dir and not vim.uv.fs_stat(dir .. entry.name)) then
          return
        end
        local preview = util.get_preview_win()
        if preview and vim.w[preview].oil_entry_id == entry.id then
          return
        end
        opening = vim.uv.now()
        oil.open_preview(nil, function()
          opening = nil
          vim.schedule(auto_preview)
        end)
      end

      vim.api.nvim_create_autocmd("User", {
        pattern = "OilEnter",
        callback = vim.schedule_wrap(function(args)
          if vim.api.nvim_get_current_buf() == args.data.buf then
            auto_preview()
          end
        end),
      })

      vim.api.nvim_create_autocmd("BufWinEnter", {
        pattern = "oil://*",
        callback = vim.schedule_wrap(auto_preview),
      })

      vim.api.nvim_create_autocmd("CursorMoved", {
        pattern = "oil://*",
        callback = auto_preview,
      })
    end,
  },

  {
    "ej-shafran/compile-mode.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "m00qek/baleia.nvim" },
    cmd = { "Compile", "Recompile" },
    keys = {
      { "<leader>cc", function() require("configs.compile-mode").compile() end },
      { "<leader>ch", function() require("configs.compile-mode").history() end },
      { "<leader>cr", "<cmd>Recompile<cr>" },
    },
    config = function()
      require("configs.compile-mode").setup()
    end,
  },

  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },

  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>a", function() require("harpoon"):list():add() end },
      { "<C-e>", function() local h = require "harpoon" h.ui:toggle_quick_menu(h:list()) end },
      { "<leader>1", function() require("harpoon"):list():select(1) end },
      { "<leader>2", function() require("harpoon"):list():select(2) end },
      { "<leader>3", function() require("harpoon"):list():select(3) end },
      { "<leader>4", function() require("harpoon"):list():select(4) end },
      { "<leader>hc", function() require("harpoon"):list():clear() end },
    },
    config = function()
      require("harpoon"):setup()
    end,
  },

  {
    "kdheepak/lazygit.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = { "LazyGit", "LazyGitConfig", "LazyGitCurrentFile" },
    keys = {
      { "<leader>gg", "<cmd>LazyGit<cr>" },
    },
  },

  {
    "zbirenbaum/copilot.lua",
    event = "InsertEnter",
    config = function()
      require "configs.copilot"
    end,
  },

  {
    "gelguy/wilder.nvim",
    event = "CmdlineEnter",
    dependencies = { "romgrk/fzy-lua-native" },
    config = function()
      local wilder = require "wilder"
      wilder.setup { modes = { ":", "/", "?" } }
      wilder.set_option("use_python_remote_plugin", 0)
      wilder.set_option("pipeline", {
        wilder.branch(
          wilder.cmdline_pipeline {
            fuzzy = 1,
            fuzzy_filter = wilder.lua_fzy_filter(),
          },
          wilder.search_pipeline()
        ),
      })
      wilder.set_option("renderer", wilder.wildmenu_renderer {
        highlighter = wilder.basic_highlighter(),
      })
    end,
  },

  {
    "tpope/vim-fugitive",
    cmd = {
      "Git", "G", "Gdiffsplit", "Gvdiffsplit", "Ghdiffsplit", "Gedit", "Gsplit", "Gvsplit",
      "Gread", "Gwrite", "Ggrep", "GMove", "GDelete", "GBrowse",
    },
    keys = {
      { "<leader>gs", "<cmd>Git<cr>" },
      { "<leader>gc", "<cmd>Git commit<cr>" },
      { "<leader>gp", "<cmd>Git push<cr>" },
      { "<leader>gl", "<cmd>Git pull<cr>" },
      { "<leader>gd", "<cmd>Gdiffsplit<cr>" },
    },
  },

  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
    ft = { "markdown" },
    build = "cd app && ./install.sh",
    init = function()
      vim.g.mkdp_filetypes = { "markdown" }
      vim.g.mkdp_port = "8090"
      vim.g.mkdp_auto_close = 0
      vim.g.mkdp_theme = "dark"
      if vim.env.SSH_CONNECTION then
        vim.g.mkdp_open_to_the_world = 1
        vim.g.mkdp_open_ip = vim.split(vim.env.SSH_CONNECTION, " ")[3]
        vim.cmd [[
          function! MkdpPrintUrl(url)
            echom "Markdown preview: " . a:url
          endfunction
        ]]
        vim.g.mkdp_browserfunc = "MkdpPrintUrl"
      end
    end,
    keys = {
      { "<leader>mb", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "Markdown preview in browser (toggle)" },
    },
  },

  {
    "Julian/lean.nvim",
    ft = "lean",
    dependencies = { "nvim-lua/plenary.nvim" },
    init = function()
      vim.g.lean_config = { mappings = true, lsp = { enable = vim.fn.executable "lean" == 1 } }
    end,
  },
}
