-- Local bridges for the provisioned machine.
return {
  {
    name = "fynxvim-local",
    dir = vim.fn.stdpath "config",
    lazy = false,
    config = function()
      local clipboard_ok, clipboard = pcall(require, "config.remote_clipboard")
      if clipboard_ok then clipboard.setup() end
      local fynx_ok, fynxvim = pcall(require, "config.fynxvim")
      if fynx_ok then fynxvim.setup() end
    end,
  },
}
