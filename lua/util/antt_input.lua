-- Unicode input for AnTT, with lean.nvim's abbreviations. Requiring its module loads the plugin.
local M = {}

local function map_lookup(buf)
  vim.keymap.set("n", "<localleader>\\", function()
    require("lean.abbreviations").show_reverse_lookup()
  end, { buffer = buf, desc = "How to type this symbol" })
end

---Turns it on in the whole buffer.
function M.enable(buf)
  require("lean.abbreviations").init(buf)
  map_lookup(buf)
end

local function in_clause()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local on_closing_brace = vim.api.nvim_get_current_line():sub(col + 1, col + 1) == "}"
  return vim.iter(vim.fn.synstack(row, col + 1)):any(function(id)
    local name = vim.fn.synIDattr(id, "name")
    return name == "rattleClauseText" or (on_closing_brace and name == "rattleClauseBrace")
  end)
end

---Turns it on only while the cursor is in a clause, since elsewhere a `\` is Rattle's, as in "\n".
function M.enable_in_clauses(buf)
  local abbreviations = require("lean.abbreviations")
  map_lookup(buf)

  -- lean.nvim starts an abbreviation at a `\`, so it is enough to choose as that key is pressed.
  vim.keymap.set("i", "\\", function()
    if in_clause() then
      abbreviations.init(buf)
    elseif not abbreviations.abbr_mark then
      pcall(vim.api.nvim_clear_autocmds, { group = "LeanAbbreviations", buffer = buf })
    end
    return "\\"
  end, { buffer = buf, expr = true, desc = "Symbols in clauses" })
end

return M
