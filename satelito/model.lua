-- @module model
local model = {}
--
local lfs = require 'lfs' -- luafilesystem
local lume = require 'satelito.lib.lume.lume'
local dirtree = require 'satelito.dirtree'
local file = require 'satelito.file'
local site = require 'satelito.site'
local inspect = require 'inspect'
local markdown = require 'discount' -- lua-discount

function model.set(filepath, config, contentdir)
  local pagemeta = file.get_metafile(filepath) or {}
  local time_created = (pagemeta.date..pagemeta.datetime):gsub('%W','')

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

  -- Path properties
  pagemeta.relpath = file.get_relpath(filepath, contentdir)

  -- Link properties
  pagemeta.rellink = file.get_rellink(filepath, contentdir)
  pagemeta.permalink = file.get_permalink(filepath, contentdir, config.url)
  pagemeta.exportlink = file.get_exportlink(filepath, contentdir, config.paths.public_html)
  pagemeta.dirlink = file.get_permalink(filepath, contentdir, config.url):match("(.*/)")

  -- Time properties
  pagemeta.time_created = time_created
  pagemeta.time_modification = lfs.attributes(filepath).modification
  pagemeta.time_modified_child = file.get_lastmodified(lume.array(dirtree.get(file.get_dirname(filepath))))

  -- Unique page ID for the Atom feed
  pagemeta.id = 'tag:' .. config.domainname .. ',' .. pagemeta.date .. ':' .. pagemeta.rellink

  -- HTML content
  pagemeta.content = markdown(file.read(filepath))

  -- List
  if file.is_index(filepath) and pagemeta.list ~= false then
    pagemeta.list = file.get_collection(filepath, contentdir)
  end

  -- Templates
  pagemeta.template = pagemeta.template or pagemeta.posttype or 'default'
  pagemeta.layout = pagemeta.layout or 'layout'
  pagemeta.head = pagemeta.head or 'head'
  pagemeta.nav = pagemeta.nav or 'navigation'

  return lume.extend({}, pagemeta, config)
end

function model.get(filepath, siteconfig)
  -- The site config.lua file
  local config = (siteconfig or site.set_config(filepath))
  local contentdir = assert(site.get_root(filepath) .. '/' .. config.paths.content)
  local metafile = file.get_metafile(filepath)
  local rellink = file.get_rellink(filepath, contentdir)
  local id = assert('tag:' .. config.domainname .. ',' .. metafile.date .. ':' .. rellink)

  -- If there's no parameter file for the markdown
  -- Then set the minimum from the markdown file itself
  if next(metafile) == nil then
    print(filepath:match('(.+)%..*') .. '.lua' .. ' is missing.')
    print('You should create it to be able to add metadata.')

    metafile['title'] = file.get_basename(filepath):match('(.+)%..*')
    metafile['date'] = os.date('%Y-%m-%d', lfs.attributes(filepath).change)
    metafile['datetime'] = os.date('%H:%M:%S', lfs.attributes(filepath).change)
  end


  return lume.extend({},
    config,
    metafile,
    {relpath = file.get_relpath(filepath, contentdir)},
    {rellink = file.get_rellink(filepath, contentdir)},
    {permalink = file.get_permalink(filepath, contentdir, config.url)},
    {dirlink = file.get_permalink(filepath, contentdir, config.url):match("(.*/)")},
    {time_created = (metafile.date..metafile.datetime):gsub('%W','')},
    {time_modification = lfs.attributes(filepath).modification},
    {time_modified_child = file.get_lastmodified(lume.array(dirtree.get(file.get_dirname(filepath))))},
    {id = id}
  )
end

return model
