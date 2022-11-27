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

-- Get the arguments
_G.Satelito.args = args

--print(inspect(_G.Satelito))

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

----------
-- PIPE --
----------

-- Pipe stdout into satelito
-- Example: '$ find site/content/ | satelito pipe'
if args['pipe'] then
  local contentdir = _G.Satelito.contentdir
  local sitedata = {}

  for filepath in (io.lines()) do
    if file.is_content(filepath) then
      -- Get the pagedata of the file
      local pagedata = model.set(filepath)

      -- Collection
      -- Get the files of a collection (only for the pipe command)
      if pagedata.collection and type(pagedata.collection) == 'table' then
        for i = 1, #pagedata.collection do
          if lfs.attributes(contentdir..pagedata.collection[i]).mode == 'directory' then
            for collectable in dirtree.get(contentdir..pagedata.collection[i]) do
              if file.is_content(collectable) and file.get_metafile(collectable) then
                sitedata[#sitedata+1] = model.set(collectable)
              end
            end
          else
            if file.is_content(contentdir..pagedata.collection[i])
              and file.get_metafile(contentdir..pagedata.collection[i])
            then
              sitedata[#sitedata+1] = model.set(contentdir..pagedata.collection[i])
            end
          end
        end
      end

      -- Add the pagedata of the file into the sitedata table
      if lume.count(sitedata) == 0 then
        print('=> Fetching the markdown and HTML content ...')
      end

      sitedata[#sitedata+1] = pagedata
    end
  end

  if lume.count(sitedata) == 1 and file.is_index(sitedata[1].path) then
    print([[
      WARNING!

      The only page your about to build is an index page. In this case
      you better to pipe the folder if this page is a list for other
      pages.

      Otherwise some of your content might be missing.
      ]])
  end

  print('=> '..lume.count(sitedata)..' content found')
  print('=> Making the web site ...')

  -- Sorting by alphanum
  table.sort(lume.unique(sitedata), function(a, b) return a.idorder > b.idorder end)

  return site.make(sitedata)
end

----------
-- MAKE --
----------

-- Make command
-- Example: '$ satelito make --export'
if args['make'] then
  local config = _G.Satelito.config;
  local contentdir = _G.Satelito.contentdir
  local templates = _G.Satelito.templates
  local sitedata = {}

  print('=> Fetching the markdown and HTML content ...')

  for filepath in dirtree.get(contentdir) do
    if file.is_content(filepath) then
      local pagedata = model.set(filepath)

      sitedata[#sitedata+1] = pagedata
    end
  end

  print('=> '..lume.count(sitedata)..' content found')
  print('=> Making the web site ...')

  -- Sort before make the website
  table.sort(lume.unique(sitedata), function(a, b) return a.idorder > b.idorder end)

  site.make(sitedata, args['export'])

  -- Make and export the sitemap.xml
  if config.sitemapxml and args['export'] then
    local sitemapxml_xml, sitemapxml_xml_path = sitemapxml.make(
      sitedata, templates, config.paths.public_html
    )

    file.export(sitemapxml_xml_path, sitemapxml_xml)
  end

  return
end
