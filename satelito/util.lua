-- @module util
local util = {}

function util.array(...)
  local t = {}
  for x in ... do t[#t+1] = x end
  return t
end

return util
