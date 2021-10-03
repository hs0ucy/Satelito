-- @module model
local model = {}
--
local lfs = require 'lfs' -- luafilesystem
local lume = require 'satelito.lib.lume.lume'
local dirtree = require 'satelito.dirtree'
local file = require 'satelito.file'
local list = require 'satelito.list'
local markdown = require 'discount' -- lua-discount

function model.set(filepath, config, contentdir)
  local pagemeta = file.get_metafile(filepath) or {}
  local time_created

  -- If required properties are nil
  if pagemeta.title == nil then
    pagemeta.title = file.get_basename(filepath):match('(.+)%..*')
  end

  if pagemeta.date == nil then
    pagemeta.date = os.date('%Y-%m-%d', lfs.attributes(filepath).change)
  end

  if pagemeta.datetime == nil then
    pagemeta.datetime = os.date('%H:%M:%S', lfs.attributes(filepath).change)
  end
  --
  time_created = (pagemeta.date..pagemeta.datetime):gsub('%W','')

  -- Path properties
  pagemeta.relpath = file.get_relpath(filepath, contentdir)

  -- Link properties
  pagemeta.rellink = file.get_rellink(filepath, contentdir)
  pagemeta.permalink = file.get_permalink(filepath, contentdir, config.siteurl)
  pagemeta.exportlink = file.get_exportlink(filepath, contentdir, config.paths.public_html)
  pagemeta.dirlink = file.get_permalink(filepath, contentdir, config.siteurl):match("(.*/)")

  -- Time properties
  pagemeta.time_created = time_created
  pagemeta.time_modification = lfs.attributes(filepath).modification
  pagemeta.time_modified_child = file.get_lastmodified(lume.array(dirtree.get(file.get_dirname(filepath))))

  -- Unique page ID for the Atom feed
  pagemeta.id = 'tag:' .. config.siteurl:match('^%w+://([^/]+)') .. ',' .. pagemeta.date .. ':' .. pagemeta.rellink

  -- HTML content
  if file.is_markdown(filepath) then
    pagemeta.content = markdown(file.read(filepath))
  elseif file.is_html(filepath) then
    pagemeta.content = file.read(filepath)
  end

  -- List (and Feed)
  if file.is_index(filepath) and pagemeta.list ~= false then
    pagemeta.list = file.get_collection(filepath, contentdir)
  end

  -- Archives
  if pagemeta.archives then
    pagemeta.archives_children = list.get_archives(contentdir)
  end

  -- Tags
  if pagemeta.tags then
    pagemeta.tags_children = list.get_tags(contentdir)
  end

  -- Templates
  pagemeta.template = pagemeta.template or pagemeta.posttype or 'default'
  pagemeta.layout = pagemeta.layout or 'layout'
  pagemeta.head = pagemeta.head or 'head'
  pagemeta.nav = pagemeta.nav or 'navigation'
  pagemeta.footer = pagemeta.footer or 'footer'
  pagemeta.feed = pagemeta.feed or 'feed.xml'

  return lume.extend({}, config, pagemeta)
end

return model
