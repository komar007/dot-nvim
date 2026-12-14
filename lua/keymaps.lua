vim.keymap.set('n', '<F2>', function() vim.o.cursorcolumn = not vim.o.cursorcolumn end, { expr = true })

-- Remove both the character under the cursor and its match
vim.keymap.set('n', '<leader>x', function()
  local col = vim.api.nvim_win_get_cursor(0)[2]
  local char = string.sub(vim.api.nvim_get_current_line(), col + 1, col + 1)
  if string.find([[ ([< ]], char, 1, true) then
    vim.api.nvim_feedkeys("mm%x`mx", 'n', true)
  elseif string.find([[ )]> ]], char, 1, true) then
    vim.api.nvim_feedkeys("%mm%x`mx", 'n', true)
  end
end)

-- keep conflict region's area under cursor, delete the rest
vim.keymap.set('n', '<leader>gc',
  [[mc?^\([=><\|]\)\1\{6\}<CR>l"_d?^<<<<<<<?0<CR>/^\([=><\|]\)\1\{6\}<CR>"_d/\(^>\)\@<=>>>>>>/0<CR>`c]],
  { noremap = true }
)

local utils = require('utils')

utils.define_text_object_inside_around('/')
utils.define_text_object_inside_around('.')

-- last inline changed
vim.keymap.set({ 'n', 'x', 'o' }, 'gb', ':normal `[v`]<cr>', { noremap = true, silent = true })

-- NOTE: this aliases "gf" - go to file
-- As a result: ygf in quick succession - this mapping, y...gf - (arbitrary yank +) go to file
vim.keymap.set("n", "ygf", function()
  local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":.")
  if path == "" then
    vim.notify("Current buffer has no file path", vim.log.levels.WARN)
    return
  end
  local pos = vim.api.nvim_win_get_cursor(0)
  vim.fn.setreg(vim.v.register, string.format("%s:%d", path, pos[1]))
end, {
  desc = "Yank current buffer's relative path",
})

-- NOTE: this aliases "gb" operator-pending mapping for `[v`]...
-- As a result: ygb in quick succession - this mapping, y...gb - yank previous changed/yanked text
vim.keymap.set("n", "ygb", function()
  vim.go.operatorfunc = "v:lua.yank_gitbrowse_url"
  return "g@l"
end, {
  expr = true,
  desc = "Yank current file's browse URL at cursor position",
})

-- NOTE: this aliases "gp" - paste but keep cursor below pasted text
-- As a result: ygp in quick succession - this mapping, y...gp - nothing
vim.keymap.set("n", "ygp", function()
  vim.go.operatorfunc = "v:lua.yank_gitbrowse_url_permalink"
  return "g@l"
end, {
  expr = true,
  desc = "Yank current file's permalink URL at cursor position",
})

local function yank_gitbrowse_url(what)
  local reg = vim.v.register
  require 'snacks'.gitbrowse.open({
    notify = false,
    what = what,
    open = function(url)
      vim.fn.setreg(reg, url, "v")
    end
  })
end

function _G.yank_gitbrowse_url(_)
  yank_gitbrowse_url(nil)
end

function _G.yank_gitbrowse_url_permalink(_)
  yank_gitbrowse_url("permalink")
end

local nvim_011_new_maps = {
  { k = 'grn', m = 'n' },
  { k = 'grr', m = 'n' },
  { k = 'gri', m = 'n' },
  { k = 'gO',  m = 'n' },
  { k = 'gra', m = { 'n', 'x' } },
}

for _, map in ipairs(nvim_011_new_maps) do
  vim.keymap.del(map.m, map.k);
end
