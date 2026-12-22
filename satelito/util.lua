-- @module util
local util = {}

local absindex = function(len, i)
  return i < 0 and (len + i + 1) or i
end

function util.array(...)
  local t = {}
  for x in ... do t[#t + 1] = x end
  return t
end

function util.extend(t, ...)
  local n = select('#', ...)
  for i = 1, n do
    local src = select(i, ...)
    if src ~= nil then
      for k, v in pairs(src) do
        t[k] = v
      end
    end
  end
  return t
end

function util.any(t, fn)
  for i = 1, #t do
    local v = t[i]
    if fn(v) then return true end
  end
  return false
end

function util.slice(t, i, j)
  i = i and absindex(#t, i) or 1
  j = j and absindex(#t, j) or #t
  local rtn = {}
  for x = i < 1 and 1 or i, j > #t and #t or j do
    rtn[#rtn + 1] = t[x]
  end
  return rtn
end

function util.concat(...)
  local rtn = {}
  for i = 1, select("#", ...) do
    local t = select(i, ...)

    if t ~= nil then
      for _, v in ipairs(t) do
        rtn[#rtn + 1] = v
      end
    end
  end
  return rtn
end

function util.map(t, fn)
  local rtn = {}
  for i, v in ipairs(t) do
    rtn[i] = fn(v)
  end
  return rtn
end

function util.find(t, value)
  for i, v in ipairs(t) do
    if v == value then
      return i
    end
  end
  return nil
end

function util.match(t, fn)
  for k, v in ipairs(t) do
    if fn(v) then
      return v, k
    end
  end

  return nil
end

function util.invert(t)
  local rtn = {}
  for k, v in pairs(t) do rtn[v] = k end

  return rtn
end

function util.unique(t)
  local rtn = {}
  for k in pairs(util.invert(t)) do
    rtn[#rtn + 1] = k
  end

  return rtn
end

return util
