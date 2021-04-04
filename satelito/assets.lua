-- @module assets
local assets = {}
--
local file = require 'satelito.file'
local lfs = require 'lfs' -- luafilesystem
local lume = require 'satelito.lib.lume.lume'
local mimetypes = require 'mimetypes'
local site = require 'satelito.site'

function assets.export(filepath)
  local config = assert(site.set_config(filepath), "Sorry, the site configuration can't be set")
  local mtypes = assert(config.mimetypes)
  local siblings = assert(lume.array(lfs.dir(file.get_dirname(filepath))))
  local function is_in_mimetypes(f)
    return lume.any(mtypes, function(mtype) return mtype == mimetypes.guess(f) end)
  end

  for _, sibling in ipairs(siblings) do
    if is_in_mimetypes(sibling) then
      local content_dir = site.get_root(filepath) .. '/' .. config.paths.content
      local public_dir = site.get_root(filepath) .. '/' .. config.paths.public_html
      local src_dir = file.get_dirname(filepath)
      local src_path = src_dir .. sibling
      local dst_dir = public_dir .. file.get_dirname(file.get_relpath(filepath, content_dir))
      local dst_path = dst_dir .. sibling

      if not lfs.attributes(dst_path)
        or lfs.attributes(src_path).modification > lfs.attributes(dst_path).modification
      then
        print(src_path, dst_path)

        os.execute('cp ' .. src_path ..  ' ' .. dst_path)
      end
    end
  end

  return
end

return assets
