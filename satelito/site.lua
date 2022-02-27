-- @module site
local site = {}
--
local lfs = require 'lfs'
--
local assets = require 'satelito.assets'
local feed = require 'satelito.feed'
local file = require 'satelito.file'
local list = require 'satelito.list'
local lume = require 'satelito.lib.lume.lume'
local page = require 'satelito.page'
local inspect = require 'inspect'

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

-- Make the site
function site.make(sitemap, templates, export, timestart)
  for i = 1, #sitemap do
    local html, html_path
    local feed_xml, feed_xml_path
    local paginated

    sitemap[i].children = list.get_children(sitemap[i].list, sitemap, sitemap[i].asc)
    sitemap[i].collection = list.get_collection(sitemap[i].collection, sitemap, sitemap[i].asc)

    -- If a pagination is requested
    if sitemap[i].pagination and file.is_index(sitemap[i].relpath) then
      paginated = list.set_pagination(sitemap[i].children, sitemap[i].pagination)

      for p = 1, #paginated do
        print(sitemap[i].title ..' PGE ' .. p)
        --print(inspect(paginated[p]))
        sitemap[i].children = paginated[p]

        -- Make the page
        html, html_path = page.make(sitemap[i], templates, sitemap[i].exportlink:match("(.*/)")..'pg'..p..'.html')

        -- Export the page
        if export then
          file.export(html_path, html)
        else
          print(html)
        end
      end
    else
    -- Make the page
    html, html_path = page.make(sitemap[i], templates)

    -- Export the page
    if export then
      file.export(html_path, html)
    else
      print(html)
    end
    end

    -- Feed
    if file.is_index(sitemap[i].relpath) and export then
      feed_xml, feed_xml_path = feed.make(sitemap[i], templates)
      file.export(feed_xml_path, feed_xml)
    end

    -- Copy assets to the public_html/ folder
    if export then
      assets.export(sitemap[i])
    end
  end

  print('--------------------------------------------------------------------------')
  print('Satelito built ' .. lume.count(sitemap) .. ' HTML page(s) in approximately ' .. os.difftime(os.time(), timestart) .. ' second(s).')
end

return site
