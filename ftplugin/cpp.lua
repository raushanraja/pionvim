-- C/C++ settings for .ino files
vim.opt_local.shiftwidth = 2
vim.opt_local.tabstop = 2
vim.opt_local.expandtab = true
vim.opt_local.commentstring = "// %s"

-- Arduino snippets
local keymap = vim.keymap.set

local function insert_arduino_setup()
    local lines = {
        "void setup() {",
        "    Serial.begin(115200);",
        "    ",
        "}"
    }
    vim.api.nvim_put(lines, "l", false, true)
end

local function insert_arduino_loop()
    local lines = {
        "void loop() {",
        "    ",
        "}"
    }
    vim.api.nvim_put(lines, "l", false, true)
end

keymap("n", "<leader>as", insert_arduino_setup, { desc = "Insert Arduino setup()", buffer = true })
keymap("n", "<leader>al", insert_arduino_loop, { desc = "Insert Arduino loop()", buffer = true })

-- Quick includes
keymap("n", "<leader>ia", "i#include <Arduino.h><Esc>", { desc = "Include Arduino.h", buffer = true })
