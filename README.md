# Satelito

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
