-- @module feed
local feed = {}
--
local lume = require 'satelito.lib.lume.lume'
local file = require 'satelito.file'
local list = require 'satelito.list'
local model = require 'satelito.model'
local site = require 'satelito.site'
local template = require 'satelito.template'

function feed.build(filepath)
  local config = assert(site.set_config(filepath), "Sorry, the site configuration can't be set")
  local relpath = assert(file.get_relpath(filepath, site.get_root(filepath) .. '/' .. config.paths.content))
  local feed_parameters = assert(model.get(filepath))
  local feed_entries = { children = assert(file.is_index(filepath) and list.build(filepath) or {}) }
  local feed_template = assert(template.set_feed(filepath))
  local feed_xml = feed_template(lume.extend({}, feed_parameters, feed_entries))
  local feed_xml_path = assert(
      site.get_root(filepath)
        .. '/'
        .. config.paths.public_html
        .. relpath:match('(.+)%..*') .. '.xml'
  )

  return feed_xml, feed_xml_path
end

function feed.export(feedpath, feedxml)
  file.mkdir(file.get_dirname(feedpath))

  return file.write(feedpath, feedxml)
end


return feed
