-- Minimal PlatformIO Neovim Integration
-- Add this to your existing Neovim config

-- File type detection for PlatformIO
vim.filetype.add({
    extension = {
        ino = "cpp",
    },
    filename = {
        ["platformio.ini"] = "dosini",
    },
})

-- Auto commands for PlatformIO projects
local platformio_group = vim.api.nvim_create_augroup("PlatformIO", { clear = true })

vim.api.nvim_create_autocmd("BufEnter", {
    group = platformio_group,
    pattern = "*.ino",
    callback = function()
        vim.bo.filetype = "cpp"
        vim.bo.commentstring = "// %s"
    end,
})

vim.api.nvim_create_autocmd("BufEnter", {
    group = platformio_group,
    pattern = "platformio.ini",
    callback = function()
        vim.bo.filetype = "dosini"
        vim.bo.commentstring = "; %s"
    end,
})

-- PlatformIO commands
vim.api.nvim_create_user_command("PIOBuild", function()
    vim.cmd("!pio run")
end, { desc = "Build PlatformIO project" })

vim.api.nvim_create_user_command("PIOUpload", function()
    vim.cmd("!pio run --target upload")
end, { desc = "Upload PlatformIO project" })

vim.api.nvim_create_user_command("PIOMonitor", function()
    vim.cmd("terminal pio device monitor")
end, { desc = "Start PlatformIO serial monitor" })

vim.api.nvim_create_user_command("PIOClean", function()
    vim.cmd("!pio run --target clean")
end, { desc = "Clean PlatformIO project" })

-- Key mappings (customize leader key as needed)
local keymap = vim.keymap.set
keymap("n", "<leader>pb", ":PIOBuild<CR>", { desc = "PIO Build" })
keymap("n", "<leader>pu", ":PIOUpload<CR>", { desc = "PIO Upload" })
keymap("n", "<leader>pm", ":PIOMonitor<CR>", { desc = "PIO Monitor" })
keymap("n", "<leader>pc", ":PIOClean<CR>", { desc = "PIO Clean" })

print("🚀 PlatformIO Neovim integration loaded!")
