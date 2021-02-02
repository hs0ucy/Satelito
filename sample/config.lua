
--[[
  Satelito website configuration file.
  <https://soucy.cc/git/satelito/file/README.md.html>
]]

return {
  domainname = "luvgoude.tld",
  url = "https://luvgoude.tld",
  language = "en",

  metas = {
    generator = "Satelito",
  },

  author = {
    name = "Lua Luvgoude"
  },

  -- Main paths
  paths = {
    content = 'content/', -- where are the source files
    css = 'public_html/css/',
    images = 'public_html/images/',
    public_html = 'public_html/',
    templates = 'templates/',
  },

  -- Accepted mime types of the non-textual content
  mimetypes = {
    'image/svg+xml',
    'image/gif',
    'image/jpeg',
    'image/png',
    'application/pdf',
  },
}
