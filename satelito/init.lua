#!/usr/bin/env lua
--
local model = require 'satelito.model'
local argparse = require 'argparse'
local inspect = require 'inspect'
local lfs = require 'lfs'
local lume = require 'satelito.lib.lume.lume'
local assets = require 'satelito.assets'
local dirtree = require 'satelito.dirtree'
local feed = require 'satelito.feed'
local file = require 'satelito.file'
local page = require 'satelito.page'
local parser = argparse()
  :require_command(false)
  :name 'satelito'
  :description 'Satelito is a static site generator in lua script.'
  :epilog 'For more info, see https://soucy.cc/git/satelito/file/README.md.html'
local init
local make
local args

parser:mutex(
  parser:option('-f --file', 'Input a markdown filepath.'),
  parser:flag('-p --pipeline', 'Input one or more markdown files through the pipeline.')
)
parser:flag('-e --export', 'Export the outputed HTML in the *paths.public_html* folder.')

init = parser:command('init', 'Init the sample website in your $HOME folder.')
make = parser:command('make', 'Explicitly process the content in site mode instead of the default page mode.')

args = parser:parse()

if args['init'] then
  os.execute('mkdir ~/satelito-sample')
  os.execute('git clone git://soucy.cc/satelito-sample.git ~/satelito-sample')
  print('--------------------------------------------------------------------------------------------')
  os.execute('rm -Rf ~/satelito-sample/.git')
  os.execute('ls -la ~/satelito-sample')
  print('--------------------------------------------------------------------------------------------')
  print('You shoul rename `~/satelito-sample` and edit `~/sample/config.lua` according to your needs.')
  print('--------------------------------------------------------------------------------------------')

  return
end

if args['file'] and file.is_markdown(args['file']) then
  local html, html_path = page.build(args['file'], model.get(args['file']))

  if args['export'] then
    page.export(html_path, html)
  else
    print(html)
  end

  return
end

if args['pipeline'] then
  -- print('Enter a filepath:')
  --
  for filepath in (io.lines()) do
    if file.is_markdown(filepath) then
      local filemeta = model.get(filepath)
      local html, html_path = page.build(filepath, filemeta)
      local feed_xml, feed_xml_path

      if args['export'] then
        page.export(html_path, html)

        -- If filepath is an index
        -- Then build and export his feed
        if file.is_index(filepath) then
          feed_xml, feed_xml_path = feed.build(filepath, filemeta)
          feed.export(feed_xml_path, feed_xml)
        end

        -- Copy assets to the public_html/ folder
        assets.export(filepath)
      else
        print(html)
      end
    else
      print("Wrong data type!")
      os.exit()
    end
  end

  return
end

if args['make'] then
  local config
  local content

  if file.exists('config.lua') then
    -- Add the currentdir to the package.path
    package.path = package.path .. ';'.. lfs.currentdir() ..'/?.lua'
    -- Set config.lua in a table
    config = require 'config'
    -- Absolute path to the content directory
    contentdir = lfs.currentdir() .. '/' .. config.paths.content

    for filepath in dirtree.get(contentdir) do
      if file.is_markdown(filepath) then
        local filemeta = model.get(filepath, config)
        local html, html_path = page.build(filepath, filemeta)
        local feed_xml, feed_xml_path

        if args['export'] then
          page.export(html_path, html)

          -- If filepath is an index
          -- Then build and export his feed
          if file.is_index(filepath) then
            feed_xml, feed_xml_path = feed.build(filepath, filemeta)
            feed.export(feed_xml_path, feed_xml)
          end

          -- Copy assets to the public_html/ folder
          assets.export(filepath)
        end
      end
    end
  else
    print('There is no "config.lua" here.')
    os.exit()
  end
end
