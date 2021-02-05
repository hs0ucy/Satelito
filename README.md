# Satelito

[Beware! Satelito is under development, same for its documentation.]

Satelito is a static site generator (ssg) made with lua script.

Satelito uses markdown for basic content and separate (but optional)
lua files for metadata. There is no support for front matter, instead
we rely on the power and versatility of the lua tables, in which we
can write lua functions that will extend the functionality of our
static site.

For templates, Satelito uses the [etlua templating
language](https://github.com/leafo/etlua). It is simple, but powerful,
because it allows you to run lua script directly in templates.

So, through the use of Satelito you become familiar with a lightweight
programming language, who has fast execution, and short learning
curve.

## Installation

To install Satelito, you must have [Luarocks](https://luarocks.org/)
and [Git](https://git-scm.com/) on your computer:
<https://github.com/luarocks/luarocks/wiki/Download#installing>.

Then in your terminal:

  * `luarocks install --server=https://luarocks.org/dev satelito --local`.

If the installation went successfully you can test Satelito by invoking the help page:

  * `satelito -h`


## Usage

- `find mySiteSrc/ -name '*.md' | satelito --export`
- `ag '' --markdown -l mySitesrc/ | satelito --export`

<!-- Watch changes `find` et `entr`: -->
<!-- - `find mySiteSrc/ | entr -s 'echo "Modification!" && find mySiteSrc/ -name "*.md" | satelito --export'` -->
