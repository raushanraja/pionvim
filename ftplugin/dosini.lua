-- PlatformIO INI file settings
vim.opt_local.shiftwidth = 2
vim.opt_local.tabstop = 2
vim.opt_local.expandtab = true
vim.opt_local.commentstring = "; %s"

-- Quick sections
local keymap = vim.keymap.set

keymap("n", "<leader>pe", function()
    vim.api.nvim_put({"[env:custom]", "board = ", "framework = "}, "l", false, true)
end, { desc = "Insert environment section", buffer = true })

keymap("n", "<leader>pl", function()
    vim.api.nvim_put({"lib_deps = ", "    "}, "l", false, true)
end, { desc = "Insert lib_deps section", buffer = true })

-- Common PlatformIO configurations
local configs = {
    esp32 = {
        "board = esp32dev",
        "framework = arduino",
        "monitor_speed = 115200"
    },
    esp8266 = {
        "board = nodemcuv2",
        "framework = arduino",
        "monitor_speed = 115200"
    }
}

for name, config in pairs(configs) do
    keymap("n", "<leader>p" .. name:sub(1,1), function()
        local lines = {"[env:" .. name .. "]"}
        for _, line in ipairs(config) do
            table.insert(lines, line)
        end
        vim.api.nvim_put(lines, "l", false, true)
    end, { desc = "Insert " .. name .. " config", buffer = true })
end
