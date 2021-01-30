local page = {}
--
local markdown = require 'discount' -- lua-discount
local lume = require 'satelito.lib.lume.lume'
local file = require 'satelito.file'
local list = require 'satelito.list'
local model = require 'satelito.model'
local site = require 'satelito.site'
local template = require 'satelito.template'

--- Build a page from markdown/lua to HTML
-- @name page.build
-- @param filepath a pathname to a markdown file
-- @return a string that is an HTML code block
function page.build(filepath)
  if file.is_markdown(filepath) then
    local config = assert(site.set_config(filepath), "Sorry, the site configuration can't be set")
    -- Post
    local post_content = { content = assert(markdown(file.read(filepath))) }
    local post_parameters = assert(model.get(filepath))
    local post_children = { children = (file.is_index(filepath) and list.build(filepath)) }
    local post_template = assert(template.set_post(post_parameters, filepath))
    local post_html

    if post_children then
      post_html = post_template(lume.extend({}, post_content, post_parameters, post_children))
    else
      post_html = post_template(lume.extend({}, post_content, post_parameters))
    end

    -- Head
    local head_template = assert(template.set_head(filepath))
    local head_html = head_template(lume.extend({}, post_parameters))

    -- Navigation
    local navigation_template = assert(template.set_navigation(filepath))
    local navigation_html = navigation_template(lume.extend({}, post_parameters))

    -- Page
    local page_layout = assert(template.set_layout(post_parameters, filepath))
    local page_html = page_layout(
      lume.extend({},
        config,
        post_parameters,
        {head = head_html},
        {navigation = navigation_html},
        {post = post_html}
      )
    )
    local page_html_path = assert(
      site.get_root(filepath) .. '/' .. config.paths.public_html .. post_parameters.relpath:match('(.+)%..*') .. '.html'
    )

    return page_html, page_html_path
  else
    return print("Sorry i have nothing to do ...")
  end
end

--- Export an HTML file to a specific location
-- @name page.export
-- @param htmlpath a pathname to the HTML file
-- @param html a string that is an HTML code block
-- @return a file.write function
function page.export(htmlpath, html)
  file.mkdir(file.get_dirname(htmlpath))

  return file.write(htmlpath, html)
end

return page
