local site = {}
local lfs = require 'lfs'

--- From a filepath get the closest 'config.lua' by climbing the
-- directory tree
-- Recursive function
local function find_config(filepath)
    assert(filepath and filepath ~= '', 'The filepath parameter is missing or empty.')

    local dir = filepath:match("(.*/)")
    local dir_parent = string.sub(dir, 1, -2):match("(.*/)")

    for entry in lfs.dir(dir) do
        if entry and entry == 'config.lua' then
            return dir .. entry
        end
    end

    return find_config(dir_parent)
end

function site.get_root(filepath)
    return find_config(filepath):match("(.*/)"):sub(1, -2)
end

function site.set_config(filepath)
    local site_root = site.get_root(filepath)

    package.path = package.path .. ';'.. site_root ..'/?.lua'

    return require 'config'
end

return site
