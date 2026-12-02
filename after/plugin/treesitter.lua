local langs = { "vimdoc", "javascript", "typescript", "c", "lua", "r", "rust",
                "python", "bash", "ocaml", "markdown", "markdown_inline" }
require('nvim-treesitter').install(langs)   -- async, no-op once installed

vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

require('nvim-treesitter-textobjects').setup {
  select = { lookahead = true },
  move = { set_jumps = true },
}
local sel = require('nvim-treesitter-textobjects.select')
for k, q in pairs({ af = '@function.outer', ['if'] = '@function.inner',
                    ac = '@class.outer', ic = '@class.inner' }) do
  vim.keymap.set({ 'x', 'o' }, k, function() sel.select_textobject(q, 'textobjects') end)
end
local mv = require('nvim-treesitter-textobjects.move')
local moves = {
  goto_next_start     = { [']m'] = '@function.outer', [']]'] = '@class.inner' },
  goto_next_end       = { [']M'] = '@function.outer', [']['] = '@class.outer' },
  goto_previous_start = { ['[m'] = '@function.outer', ['[['] = '@class.inner' },
  goto_previous_end   = { ['[M'] = '@function.outer', ['[]'] = '@class.outer' },
}
for fn, maps in pairs(moves) do
  for k, q in pairs(maps) do
    vim.keymap.set({ 'n', 'x', 'o' }, k, function() mv[fn](q, 'textobjects') end)
  end
end
