return {
  "nvim-java/nvim-java",
  config = function()
    require("java").setup({
      spring_boot_tools = {
        enable = true,
        auto_install = true,
      },
    })
    vim.lsp.enable("jdtls")
  end,
}
