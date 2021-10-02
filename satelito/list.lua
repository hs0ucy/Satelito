-- @module list
local list = {}
--
local dirtree = require 'satelito.dirtree'
local file = require 'satelito.file'
local inspect = require 'inspect'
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

function list.get_archives(contentdir)
  local archives_table = {}

  for filepath in dirtree.get(contentdir) do
    if file.is_markdown(filepath)
      or file.is_html(filepath)
      and file.get_metafile(filepath)
    then
      local metafile = file.get_metafile(filepath)

      if metafile.date ~= '0000-00-00' then
        local year = string.sub(metafile.date, 1, 4)
        local month = string.sub(metafile.date, 6, 7)

        if archives_table[year] then
          archives_table[year][month] = {}
        else
          archives_table[year] = {
            [month] = {}
          }
        end
      end
    end
  end

  for filepath in dirtree.get(contentdir) do
    if file.is_markdown(filepath)
      or file.is_html(filepath)
      and file.get_metafile(filepath)
    then
      local metafile = file.get_metafile(filepath)

      if metafile.date ~= '0000-00-00' then
        local year = string.sub(metafile.date, 1, 4)
        local month = string.sub(metafile.date, 6, 7)
        local day = string.sub(metafile.date, 9, 10)
        local archive_info = {
          day = day,
          rellink = file.get_rellink(filepath, contentdir),
          title = metafile.title
        }

        table.insert(archives_table[year][month], archive_info)
      end
    end
  end

  return archives_table
end

return list
