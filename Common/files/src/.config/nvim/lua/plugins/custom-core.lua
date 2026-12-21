-- Core options, mappings, and the file tree.
return {
  {
    "AstroNvim/astrocore",
    opts = {
      options = {
        opt = {
          relativenumber = false,
          scrolloff = 14,
          mouse = "",
          backup = false,
          swapfile = false,
          writebackup = false,
          tabstop = 4,
          shiftwidth = 4,
          softtabstop = 4,
          expandtab = true,
        },
      },
      mappings = {
        n = {
          ["Y"] = { "y$", desc = "Yank to end of line" },
          ["<C-n>"] = { "<Cmd>cnext<CR>", desc = "Next quickfix item" },
          ["<C-p>"] = { "<Cmd>cprevious<CR>", desc = "Previous quickfix item" },
          ["<C-Left>"] = {
            function() require("smart-splits").move_cursor_left() end,
            desc = "Move to left split",
          },
          ["<C-Down>"] = {
            function() require("smart-splits").move_cursor_down() end,
            desc = "Move to below split",
          },
          ["<C-Up>"] = {
            function() require("smart-splits").move_cursor_up() end,
            desc = "Move to above split",
          },
          ["<C-Right>"] = {
            function() require("smart-splits").move_cursor_right() end,
            desc = "Move to right split",
          },
          ["<C-S-Left>"] = {
            function() require("smart-splits").resize_left() end,
            desc = "Resize split left",
          },
          ["<C-S-Down>"] = {
            function() require("smart-splits").resize_down() end,
            desc = "Resize split down",
          },
          ["<C-S-Up>"] = {
            function() require("smart-splits").resize_up() end,
            desc = "Resize split up",
          },
          ["<C-S-Right>"] = {
            function() require("smart-splits").resize_right() end,
            desc = "Resize split right",
          },
        },
        i = {
          ["jj"] = { "<Esc>", desc = "Exit insert mode" },
        },
      },
    },
  },
  {
    "AstroNvim/astrolsp",
    opts = {
      formatting = {
        format_on_save = { enabled = false },
      },
    },
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = function(_, opts)
      opts.window = opts.window or {}
      opts.window.width = 32
      opts.window.mappings = opts.window.mappings or {}
      opts.window.mappings["<Space>"] = "toggle_node"
      opts.window.mappings["<Left>"] = "parent_or_close"
      opts.window.mappings["<Right>"] = "child_or_open"
      opts.filesystem = opts.filesystem or {}
      -- Open the tree beside the editor instead of replacing the editor window.
      opts.filesystem.hijack_netrw_behavior = "open_default"
      return opts
    end,
  },
}
