# Satelito

<!-- --[[ -->
<!--   *satelito* is a static site generator in lua. Even the [meta]data are in lua table. -->
<!--   - You can pipe (stdin) filepaths to it or you can pass a filepath as an argument or you can call it as a module. -->
<!--   - It's standalone, so you don't have to install anything to your computer. -->
<!--   The couple dependencies are in the `lib/` folder. -->
<!--   - But some conventions prevails -->
<!--   -- Page who's listed other pages must be named index.md. -->
<!--   -- The path of Templates folder must be in the config.lua -->
<!--   - satelito don't deal with any preprocessing static content like Sass but you can do it: -->
<!--   -- with SassC et entr in a simple shell script ... or pick your favorite libSass flavor. -->

<!--   It's a only lua and markdown -->
<!--   * Site Metadatas => lua -->
<!--   * Page HTML -->
<!--   ** Content in markdown => HTML -->
<!--   ** Metadatas in lua only -->
<!--   ** Template with etlua -->
<!-- --]] -->

Satelito is a static site generator (ssg) made with lua script. Even
the metadata use lua file, instead *front matter* in yaml or json
embedded inside the markdown file, often seen in other satic site
generators.

Because Lua data table are pretty simple and allows to execute lambda
function in it.

## Installation

To install Satelito, you must have [Luarocks](https://luarocks.org/)
installed on your computer:
<https://github.com/luarocks/luarocks/wiki/Download#installing>.

  * Then in your terminal `luarocks install --server=https://luarocks.org/dev satelito --local`.

If the installation went successfully you can test Satelito by invoking the help page:

  * `satelito -h`

---

- `find mySiteSrc/ -name '*.md' | satelito --export`
- `ag '' --markdown -l mySitesrc/ | satelito --export`

Watch changes `find` et `entr`:

- `find mySiteSrc/ | entr -s 'echo "Modification!" && find mySiteSrc/ -name "*.md" | ./satelito/satelito --export'`
