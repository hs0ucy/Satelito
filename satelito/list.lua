-- @module list
local list = {}
--
local lume = require 'satelito.lib.lume.lume'

function list.get_children(children_list, sitemap, asc)
  local children

  if children_list then
    -- Sorting ASC if list have asc set to true
    if asc then
      table.sort(
        children_list,
        function(a , b) return tonumber(sitemap[a].time_created) < tonumber(sitemap[b].time_created) end
      )
      -- Otherwise it's DESC
    else
      table.sort(
        children_list,
        function(a , b) return tonumber(sitemap[a].time_created) > tonumber(sitemap[b].time_created) end
      )
    end

    children = lume.map(children_list, function(item) return sitemap[item] end)
  end

  return children
end

return list
