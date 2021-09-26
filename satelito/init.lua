#!/usr/bin/env lua
--
local argparse = require 'argparse'
local lfs = require 'lfs'
local inspect = require 'inspect'
--
local lume = require 'satelito.lib.lume.lume'
local model = require 'satelito.model'
local assets = require 'satelito.assets'
local dirtree = require 'satelito.dirtree'
local feed = require 'satelito.feed'
local file = require 'satelito.file'
local list = require 'satelito.list'
local site = require 'satelito.site'
local page = require 'satelito.page'
--
local init
local pipe
local make

local parser = argparse()
  :name 'satelito'
  :description 'Satelito is a static site generator in lua script.'
  :epilog 'For more info, see https://soucy.cc/git/satelito/file/README.md.html'
local args

-- Set 'init' command
init = parser:command('init', 'Init the sample website in your $HOME folder.')
-- Set 'pipe' command
pipe = parser:command('pipe', 'Build the site by inputing one or more markdown files through the pipeline.')
pipe:flag('-e --export', 'Export the outputed HTML in the *config.paths.public_html* folder.')
-- Set 'make' command
make = parser:command('make', 'Build the site from his directory.')
make:flag('-e --export', 'Export the outputed HTML in the *config.paths.public_html* folder.')

args = parser:parse()

-- Example '$ satelito init'
if args['init'] then
  os.execute('mkdir ~/satelito-sample')
  os.execute('git clone git://soucy.cc/satelito-sample.git ~/satelito-sample')
  print('--------------------------------------------------------------------------------------------')
  os.execute('rm -Rf ~/satelito-sample/.git')
  os.execute('ls -la ~/satelito-sample')
  print('--------------------------------------------------------------------------------------------')
  print('You should rename `~/satelito-sample` and edit `~/satelito-sample/config.lua` according to your needs.')
  print('--------------------------------------------------------------------------------------------')

  return
end

-- Example: '$ find site/content/ -name "*.md" | satelito pipe'
if args['pipe'] then
  local timestart = os.time()
  local config
  local templates
  local sitemap = {}

  for filepath in (io.lines()) do
    if file.is_markdown(filepath) or file.is_html(filepath) then
      -- Get the site configuration's path
      local configpath = site.get_config(filepath)

      -- Change the current directory to the config's directory
      lfs.chdir(file.get_dirname(configpath))

      -- If the site configuration file exists
      if file.exists(configpath) then
        -- Add the currentdir to the package.path
        package.path = package.path .. ';'.. lfs.currentdir() ..'/?.lua'

        -- Set config.lua in a table
        config = require 'config'

        -- Absolute path to the 'content/' directory
        local contentdir = lfs.currentdir() .. '/' .. config.paths.content

        -- Get the meta of the file
        local meta = model.set(filepath, config, contentdir)

        -- Add the meta of the file into the sitemap table
        sitemap[meta.relpath] = lume.extend({}, meta)
      end
    end
  end

  -- Array of templates
  templates = lume.array(dirtree.get(lfs.currentdir() .. '/' .. config.paths.templates))

  -- Loop through the sitemap to create and export the HTML page
  for k, v in pairs(sitemap) do
    local html, html_path
    local feed_xml, feed_xml_path

    v.root = sitemap
    v.children = list.get_children(v.list, sitemap, v.asc)

    -- Make the page
    html, html_path = page.make(v, templates)

    if args['export'] then
      file.export(html_path, html)
    else
      print(html)
    end

    if file.is_index(k) and args['export'] then
      feed_xml, feed_xml_path = feed.make(v, templates)

      file.export(feed_xml_path, feed_xml)
    end

    -- Copy assets to the public_html/ folder
    if args['export'] then
      assets.export(v)
    end
  end

  print('Satelito built ' .. lume.count(sitemap) .. ' HTML page(s) in approximately ' .. os.difftime(os.time(), timestart) .. ' second(s).')
  return
end

-- Example: '$ satelito make --export'
if args['make'] then
  local config

  if file.exists('config.lua') then
    -- Add the currentdir to the package.path
    package.path = package.path .. ';'.. lfs.currentdir() ..'/?.lua'

    local timestart = os.time()
    local sitemap = {}

    -- Set config.lua in a table
    config = require 'config'

    -- Absolute path to the 'content/' directory
    local contentdir = lfs.currentdir() .. '/' .. config.paths.content

    -- Array of templates
    local templates = lume.array(dirtree.get(lfs.currentdir() .. '/' .. config.paths.templates))

    --
    for filepath in dirtree.get(contentdir) do
      if file.is_markdown(filepath) or file.is_html(filepath) then
        local meta = model.set(filepath, config, contentdir)

        sitemap[meta.relpath] = lume.extend({}, meta)
      end
    end

    --
    for k, v in pairs(sitemap) do
      local html, html_path
      local feed_xml, feed_xml_path

      v.root = sitemap
      v.children = list.get_children(v.list, sitemap, v.asc)

      -- Make the page
      html, html_path = page.make(v, templates)

      -- Export the page
      if args['export'] then
        file.export(html_path, html)
      else
        print(html)
      end

      if file.is_index(k) and args['export'] then
        feed_xml, feed_xml_path = feed.make(v, templates)

        file.export(feed_xml_path, feed_xml)
      end

      -- Copy assets to the public_html/ folder
      if args['export'] then
        assets.export(v)
      end
    end

    print('Satelito built ' .. lume.count(sitemap) .. ' HTML page(s) in approximately ' .. os.difftime(os.time(), timestart) .. ' second(s).')
  else
    print('There is no "config.lua" here.')
    os.exit()
  end
end
