-- @module model
local model = {}
--
local lfs = require 'lfs' -- luafilesystem
local lume = require 'satelito.lib.lume.lume'
local dirtree = require 'satelito.dirtree'
local file = require 'satelito.file'
local site = require 'satelito.site'
local inspect = require 'inspect'

function model.get(filepath, siteconfig)
  -- The site config.lua file
  local config = (siteconfig or site.set_config(filepath))
  -- The metadata file of a filepath
  local parameters_file = lfs.attributes(filepath:match('(.+)%..*') .. '.lua')
    and dofile(filepath:match('(.+)%..*') .. '.lua')
    or {}

  -- If there's no parameter file for the markdown
  -- Then set the minimum from the markdown file itself
  if next(parameters_file) == nil then
    print(filepath:match('(.+)%..*') .. '.lua' .. ' is missing.')
    print('You should create it to be able to add metadata.')

    parameters_file['title'] = file.get_basename(filepath):match('(.+)%..*')
    parameters_file['date'] = os.date('%Y-%m-%d', lfs.attributes(filepath).change)
    parameters_file['datetime'] = os.date('%H:%M:%S', lfs.attributes(filepath).change)
  end

  local contentdir = site.get_root(filepath) .. '/' .. config.paths.content
  local relpath = assert(file.get_relpath(filepath, contentdir))
  local rellink = assert(
    file.is_index(filepath)
    and file.get_dirname(file.get_relpath(filepath, contentdir))
    or '/' .. relpath:match('(.+)%..*') .. '.html'
  )
  local permalink = assert(config.url .. '/' .. relpath:match('(.+)%..*') .. '.html')
  local directory = assert(filepath:match("(.*/)"))
  local time_modified_child = assert(file.get_lastmodified(lume.array(dirtree.get(directory))))
  local id = assert('tag:' .. config.domainname .. ',' .. parameters_file.date .. ':' .. rellink)

  return lume.extend({},
    config,
    parameters_file,
    {directory = directory},
    {directory = directory},
    {path = filepath},
    {relpath = relpath},
    {rellink = rellink},
    {permalink = permalink},
    {dirlink = permalink:match("(.*/)")},
    {time_created = (parameters_file.date..parameters_file.datetime):gsub('%W','')},
    {time_updated = lfs.attributes(filepath).modification},
    {time_change = lfs.attributes(filepath).change},
    {time_modification = lfs.attributes(filepath).modification},
    {time_modified_child = time_modified_child},
    {id = id}
  )
end

return model
