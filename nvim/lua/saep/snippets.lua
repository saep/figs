local marker = "lua/saep/snippets.lua"
local here = vim.api.nvim_get_runtime_file(marker, true)[1]
if here then
  local base = here:sub(1, #here - #marker)
  require("luasnip.loaders.from_lua").load({ paths = { base .. "snippets" } })
end
