#!/usr/bin/env lua
--[[
  *satelito* is a static site generator in lua. Even the [meta]data are in lua table.
  - You can pipe (stdin) filepaths to it or you can pass a filepath as an argument or you can call it as a module.
  - It's standalone, so you don't have to install anything to your computer.
  The couple dependencies are in the `lib/` folder.
  - But some conventions prevails
  -- Page who's listed other pages must be named index.md.
  -- The path of Templates folder must be in the config.lua
  - satelito don't deal with any preprocessing static content like Sass but you can do it:
  -- with SassC et entr in a simple shell script ... or pick your favorite libSass flavor.

  It's a only lua and markdown
  * Site Metadatas => lua
  * Page HTML
  ** Content in markdown => HTML
  ** Metadatas in lua only
  ** Template with etlua
--]]

--
package.path = package.path .. ';'.. arg[0]:match("(.*/)") ..'/?.lua'
--

local argparse = require 'argparse'
local assets = require 'drferron.assets'
local feed = require 'drferron.feed'
local file = require 'drferron.file'
local inspect = require 'inspect'
local page = require 'drferron.page'

local parser = argparse()
  :name 'satelito'
  :description '*satelito* is a static site generator in lua script.'
  :epilog 'For more info, see https://soucy.cc/git/satelito/file/README.org.html'

parser:argument('markdown filepath', 'The filepath to a markdown file'):args '?'
parser:flag('-e --export', 'Export the outputed HTML in your *public_html/* folder.')
--parser:flag('-s --site', 'Explicitly process the content in site mode instead of the default page mode.')


local args = parser:parse()

if args['markdown filepath'] and file.is_markdown(args['markdown filepath']) then
  local html, html_path = page.build(args['markdown filepath'])

  if args['export'] then
    return page.export(html_path, html)
  else
    return print(html)
  end
else
  for filepath in (io.lines()) do
    if file.is_markdown(filepath) then
      local html, html_path = page.build(filepath)
      local feed_xml, feed_xml_path

      if args['export'] then
        page.export(html_path, html)

        -- If filepath is an index
        -- Then build and export his feed
        if file.is_index(filepath) then
          feed_xml, feed_xml_path = feed.build(filepath)
          feed.export(feed_xml_path, feed_xml)
        end

        -- Copy assets to the public_html/ folder
        assets.export(filepath)

        return
      else
        return print(html)
      end
    else
      print("Wrong data type!")
      os.exit()
    end
  end
end
