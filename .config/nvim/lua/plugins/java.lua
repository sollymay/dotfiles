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
    init = function()
        vim.api.nvim_create_user_command("JavaRunCurrent", function()
            require("java-runner").run_current()
        end, { desc = "Compile and run the current Java main class" })
    end,
}
