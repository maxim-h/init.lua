vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- requires inside callbacks so textobjects loads on first use
for k, q in pairs({ af = '@function.outer', ['if'] = '@function.inner',
                    ac = '@class.outer', ic = '@class.inner' }) do
  vim.keymap.set({ 'x', 'o' }, k, function()
    require('nvim-treesitter-textobjects.select').select_textobject(q, 'textobjects')
  end)
end
local moves = {
  goto_next_start     = { [']m'] = '@function.outer', [']]'] = '@class.inner' },
  goto_next_end       = { [']M'] = '@function.outer', [']['] = '@class.outer' },
  goto_previous_start = { ['[m'] = '@function.outer', ['[['] = '@class.inner' },
  goto_previous_end   = { ['[M'] = '@function.outer', ['[]'] = '@class.outer' },
}
for fn, maps in pairs(moves) do
  for k, q in pairs(maps) do
    vim.keymap.set({ 'n', 'x', 'o' }, k, function()
      require('nvim-treesitter-textobjects.move')[fn](q, 'textobjects')
    end)
  end
end
