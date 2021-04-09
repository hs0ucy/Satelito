-- @module site
local site = {}
--
local lfs = require 'lfs'

--- From a filepath get the closest 'config.lua' by climbing the
-- directory tree
-- Recursive function
function site.get_config(filepath)
  assert(filepath and filepath ~= '', 'The filepath parameter is missing or empty.')

  local dir = filepath:match("(.*/)")
  local dir_parent = string.sub(dir, 1, -2):match("(.*/)")

  for entry in lfs.dir(dir) do
    if entry and entry == 'config.lua' then
      return dir .. entry
    end
  end

  return site.get_config(dir_parent)
end

return site
