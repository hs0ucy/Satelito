-- @module list
local list = {}
--
local inspect = require 'inspect'
local dirtree = require 'satelito.dirtree'
local file = require 'satelito.file'
local lume = require 'satelito.lib.lume.lume'
local markdown = require 'discount' -- lua-discount
local model = require 'satelito.model'

function list.build(filepath)
    local _list = {}

    do
        if file.is_index(filepath) then
            local dirname = file.get_dirname(filepath)

            for child in dirtree.get(dirname) do
                if child
                    and file.is_markdown(child)
                    and not file.is_index(child)
                then
                    local child_content = { content = assert(markdown(file.read(child))) }
                    local child_parameters = assert(model.get(child))

                    table.insert(_list, lume.extend({}, child_content, child_parameters))
                end
            end
        end
    end

    return _list
end

return list
