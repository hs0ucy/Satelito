#!/usr/bin/env lua
--
local argparse = require 'argparse'
local inspect = require 'inspect'
local lfs = require 'lfs'
--
local lume = require 'satelito.lib.lume.lume'
local model = require 'satelito.model'
local dirtree = require 'satelito.dirtree'
local file = require 'satelito.file'
local sitemapxml = require 'satelito.sitemapxml'
local site = require 'satelito.site'
--
local init
local pipe
local make
local exec
local test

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
-- Set the exec command
exec = parser:command('exec', 'Execute a script frome the bin directory')
exec:argument 'bin name'

test = parser:command('test', '')

args = parser:parse()

-- Started
print('=> Satelito is on ...')

-------------
-- GLOBALS --
-------------

-- Set the Satelito global table
_G.Satelito = {}
_G.Satelito.timestart = os.time()

-- Put config.lua in a table
print('=> Fetching the configuration file content ...')
_G.Satelito.config = dofile(site.get_config(lfs.currentdir()..'/'))

-- Change current directory for the config.lua's directory
print('=> Moving where the site configuration file is located ...')
lfs.chdir(file.get_dirname(site.get_config(lfs.currentdir()..'/')))

-- Then add the current directory to the package.path
package.path = package.path .. ';'.. lfs.currentdir() ..'/?.lua'

-- Get the absolute path for the 'content' directory
_G.Satelito.contentdir = lfs.currentdir()..'/'.._G.Satelito.config.paths.content

-- Get the absolute path for the 'public_html' directory
_G.Satelito.publicdir = lfs.currentdir()..'/'.._G.Satelito.config.paths.public_html

-- Get the list of templates
print('=> Fetching the templates ...')
_G.Satelito.templates = lume.array(dirtree.get(lfs.currentdir() .. '/' .. _G.Satelito.config.paths.templates))


----------
-- EXEC --
----------

if args['exec'] then
  package.path = package.path .. ';'.. lfs.currentdir() ..'/?.lua'

  print(args['bin name'], inspect(lfs.currentdir()))

  if args['bin name'] then
    dofile(lfs.currentdir() .. '/bin/'..args['bin name'])
  end

end

----------
-- INIT --
----------

-- Initialize the satelito sample site in $HOME
-- Example '$ satelito init'
if args['init'] then
  os.execute('mkdir ~/satelito-sample')
  os.execute('git clone git://soucy.cc/satelito-sample.git ~/satelito-sample')
  print('------------------------------------------------------------------------------------------------------')
  os.execute('rm -Rf ~/satelito-sample/.git')
  os.execute('ls -la ~/satelito-sample')
  print('------------------------------------------------------------------------------------------------------')
  print('You should rename `~/satelito-sample` and edit `~/satelito-sample/config.lua` according to your needs.')
  print('------------------------------------------------------------------------------------------------------')

  return
end

print(inspect(Satelito))
print(lfs.currentdir())

----------
-- PIPE --
----------

-- Pipe stdout into satelito
-- Example: '$ find site/content/ | satelito pipe'
if args['pipe'] then
  local config = _G.Satelito.config;
  local contentdir = _G.Satelito.contentdir
  local sitemap = {}
  local templates = _G.Satelito.templates
  local timestart = os.time()

  for filepath in (io.lines()) do
    if file.is_content(filepath) then
      -- Get the meta of the file
      local meta = model.set(filepath, lume.extend(config, {templates = templates}), contentdir)

      -- Collection
      -- Get the files of a collection (only for the pipe command)
      if meta.collection and type(meta.collection) == 'table' then
        for i = 1, #meta.collection do
          if lfs.attributes(contentdir..meta.collection[i]).mode == 'directory' then
            for collectable in dirtree.get(contentdir..meta.collection[i]) do
              if file.is_content(collectable) and file.get_metafile(collectable) then
                sitemap[#sitemap+1] = model.set(collectable, lume.extend(config, {templates = templates}), contentdir)
              end
            end
          else
            if file.is_content(contentdir..meta.collection[i])
              and file.get_metafile(contentdir..meta.collection[i])
            then
              sitemap[#sitemap+1] = model.set(contentdir..meta.collection[i], lume.extend(config, {templates = templates}), contentdir)
            end
          end
        end
      end

      -- Add the meta of the file into the sitemap table
      if lume.count(sitemap) == 0 then
        print('=> Fetching the markdown and HTML content ...')
      end

      sitemap[#sitemap+1] = meta

    end
  end

  print('=> '..lume.count(sitemap)..' content found')

  print('=> Making the web site ...')

  -- Sorting by alphanum
  table.sort(lume.unique(sitemap), function(a, b) return a.idorder > b.idorder end)

  return site.make(sitemap, args['export'], timestart)
end

----------
-- MAKE --
----------

-- Make command
-- Example: '$ satelito make --export'
if args['make'] then
  local config
  local templates
  local timestart = os.time()
  local sitemap = {}

  print('=> Satelito is on ...')

  if file.exists('config.lua') then
    -- Add the currentdir to the package.path
    package.path = package.path .. ';'.. lfs.currentdir() ..'/?.lua'

    -- Set config.lua in a table
    print('=> Fetching the configuration file content ...')
    config = require 'config'

    -- Absolute path to the 'content/' directory
    local contentdir = lfs.currentdir() .. '/' .. config.paths.content

    print('=> Fetching the templates ...')
    templates = lume.array(dirtree.get(lfs.currentdir() .. '/' .. config.paths.templates))

    print('=> Fetching the markdown and HTML content ...')

    for filepath in dirtree.get(contentdir) do
      if file.is_markdown(filepath) or file.is_html(filepath) then
        local meta = model.set(filepath, lume.extend(config, {templates = templates}), contentdir)

        sitemap[#sitemap+1] = meta
      end
    end

    print('=> '..lume.count(sitemap)..' content found')
    print('=> Making the web site ...')

    -- Sort before make the website
    table.sort(lume.unique(sitemap), function(a, b) return a.idorder > b.idorder end)

    site.make(sitemap, args['export'], timestart)

    -- Make and export the sitemap.xml
    if config.sitemapxml and args['export'] then
      local sitemapxml_xml, sitemapxml_xml_path = sitemapxml.make(
        sitemap, templates, config.paths.public_html
      )
      file.export(sitemapxml_xml_path, sitemapxml_xml)
    end

    return
  else
    print('There is no "config.lua" here.')
    os.exit()
  end
end
