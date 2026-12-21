-- Local checkout of freehold-digital/conductro.
return {
  {
    "freehold-digital/conductro",
    dir = vim.fn.expand "~/git/freehold-digital/conductro",
    name = "conductro",
    lazy = false,
    config = function()
      require("conductro").setup {
        backend = { kind = "acp", agent = "claude" },
        keys = { prefix = "<leader>9", operator = false },
        review = { accept = "ga", reject = "gr", accept_all = "gA", next = "]h", prev = "[h" },
        rules = { files = { "AGENTS.md", "CLAUDE.md", "AGENT.md" }, skill_dirs = { ".agents/skills" } },
        policy = { mode = "ask", deny = { "git push" } },
      }
    end,
  },
}
