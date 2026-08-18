-- @module app

local inspect = require('inspect')
local lfs = require('lfs')
---
local lume = require 'satelito.lib.lume.lume'
local util = require 'satelito.util'
local dirtree = require 'satelito.dirtree'
local file = require 'satelito.file'

local app = {}

app.args = arg

app.time = {
  start = os.time(),
}

app.config = dofile(file.get_config(lfs.currentdir()..'/'))

app.paths = {
  input = {
    content = lfs.currentdir()..'/'..app.config.paths.content,
    templates = lfs.currentdir()..'/'..app.config.paths.templates,
  },

  output = lfs.currentdir()..'/'..app.config.paths.public_html
}

app.templates = lume.array(dirtree.get(app.paths.input.templates))

return app
