-- @module assets
local assets = {}
--
local file = require 'satelito.file'
local util = require 'satelito.util'
--
local lfs = require 'lfs' -- luafilesystem
local mimetypes = require 'mimetypes'
local inspect = require 'inspect'

function assets.export(filemeta)
  local mtypes = filemeta.mimetypes
  local siblings = util.array(lfs.dir(file.get_dirname(filemeta.paths.content..filemeta.relpath)))
  local function is_in_mimetypes(f)
    return util.any(mtypes, function(mtype) return mtype == mimetypes.guess(f) end)
  end

  for i = 1, #siblings do
    if is_in_mimetypes(siblings[i]) then
      local source = file.get_dirname(filemeta.paths.content..filemeta.relpath)..siblings[i]
      local target = file.get_dirname(filemeta.exportlink)..siblings[i]

      if not lfs.attributes(target)
        or lfs.attributes(source).modification > lfs.attributes(target).modification
      then
        print('=> Moving assets ...')
        print('====> '..source..' => '..target)

        os.execute('cp ' .. source ..  ' ' .. target)
      end
    end
  end

  return
end

return assets
