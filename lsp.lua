-- LSP configuration for PlatformIO
-- Requires LSP to be set up in your main config

local function setup_platformio_lsp()
    -- Configure clangd for C/C++
    local lsp_capabilities = vim.lsp.protocol.make_client_capabilities()

    -- clangd setup
    vim.lsp.start({
        name = "clangd",
        cmd = {"clangd"},
        filetypes = {"c", "cpp", "ino"},
        root_dir = vim.fs.dirname(vim.fs.find({
            "platformio.ini",
            "compile_commands.json",
            ".git"
        }, { upward = true })[1]),
        capabilities = lsp_capabilities,
        settings = {
            clangd = {
                arguments = {
                    "--header-insertion=iwyu",
                    "--completion-style=detailed",
                    "--function-arg-placeholders",
                    "--fallback-style=llvm",
                },
            },
        },
    })
end

-- Auto setup LSP when entering C/C++ files
vim.api.nvim_create_autocmd("FileType", {
    pattern = {"c", "cpp"},
    callback = setup_platformio_lsp,
})

-- LSP key mappings (only if LSP is attached)
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("PlatformIOLspConfig", {}),
    callback = function(ev)
        local opts = { buffer = ev.buf }
        local keymap = vim.keymap.set

        keymap("n", "gD", vim.lsp.buf.declaration, opts)
        keymap("n", "gd", vim.lsp.buf.definition, opts)
        keymap("n", "K", vim.lsp.buf.hover, opts)
        keymap("n", "<C-k>", vim.lsp.buf.signature_help, opts)
        keymap("n", "<leader>rn", vim.lsp.buf.rename, opts)
        keymap({"n", "v"}, "<leader>ca", vim.lsp.buf.code_action, opts)
        keymap("n", "gr", vim.lsp.buf.references, opts)
        keymap("n", "<leader>f", function()
            vim.lsp.buf.format { async = true }
        end, opts)
    end,
})
