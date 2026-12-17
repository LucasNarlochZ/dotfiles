-- Telescope
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })

local opts = { noremap = true, silent = true }

vim.keymap.set("n", "<leader>w", "<cmd>w<CR>")



-- ToggleTerm
vim.keymap.set('t', '<C-x>', '<C-\\><C-n><Cmd>ToggleTerm<CR>', opts)

-- Move lines using Alt
vim.keymap.set("v", "<A-j>", ":m '>+1<CR>gv=gv", opts)
vim.keymap.set("v", "<A-k>", ":m '<-2<CR>gv=gv", opts)

-- Press <leader> for copying to the clipboard
vim.keymap.set("n", "<leader>yG", '"+yG', opts);
vim.keymap.set("n", "<leader>y", '"+y', opts);
vim.keymap.set("n", "<leader>Y", '"+yy', opts);
vim.keymap.set("v", "<leader>y", '"+y', opts);

-- Neovim-Tree
local treeApi = require('nvim-tree.api')
local view = require('nvim-tree.view')

local function get_width()
    if view.is_visible() then
        return vim.api.nvim_win_get_width(view.get_winnr())
    end
    return 0
end

vim.keymap.set('n', '<leader>+', function()
    local width = get_width()
    treeApi.tree.resize({ width = width + 5 })
end)

vim.keymap.set('n', '<leader>-', function()
    local width = get_width()
    treeApi.tree.resize({ width = width - 5 })
end)

vim.keymap.set('n', '<leader>e', treeApi.tree.toggle)
vim.keymap.set('n', '<leader>o', treeApi.tree.open)
vim.keymap.set('n', '<leader>c', treeApi.tree.close)

-- Indent Format
vim.keymap.set("n", "<leader>=", "ggvG=", opts)


vim.keymap.set("n", "<leader>k", vim.lsp.buf.signature_help, {
    desc = "Show function signature",
})

vim.keymap.set("x", "<leader>r", function()
    vim.cmd('normal! "zy')
    local selected = vim.fn.getreg("z")
    local pattern = "\\V" .. vim.fn.escape(selected, [[\/]])
    local replacement = vim.fn.input("Replace with: ")

    if replacement ~= "" then
        vim.cmd(("%s/%s/%s/gc"):format(
            pattern,
            vim.fn.escape(replacement, [[\/&]])
        ))
    end
end, { desc = "Replace visual selection in file" })

vim.keymap.set("n", "<leader>sa", function()
    local old = vim.fn.input("Replace: ")
    local new = vim.fn.input("With: ")
    vim.cmd(("argdo %%s/\\<%s\\>/%s/gce | update"):format(old, new))
end, { desc = "Replace word in argument list" })

vim.keymap.set("n", "<Esc><Esc>", ":noh<CR>")

-- Open error
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float)
vim.keymap.set("n", "<leader>E", function()
  local opts = { focusable = false, close_events = { "CursorMoved", "BufHidden", "InsertEnter" } }
  local line = vim.api.nvim_win_get_cursor(0)[1] - 1
  local diags = vim.diagnostic.get(0, { lnum = line })
  if #diags == 0 then return end
  local messages = {}
  for _, d in ipairs(diags) do
    table.insert(messages, d.message)
  end
  local text = table.concat(messages, "\n")
  vim.fn.setreg("+", text) 
  vim.notify("Error!", vim.log.levels.INFO)
end, { noremap = true, silent = true })

-- Fugitive
vim.keymap.set("n", "<leader>gs", "<cmd>Git<CR>")
vim.keymap.set("n", "<leader>gc", "<cmd>Git commit<CR>")
vim.keymap.set("n", "<leader>gp", "<cmd>Git push<CR>")
