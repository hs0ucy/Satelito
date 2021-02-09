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

## Init a website

To start a project you should use the `init` command:

`$ satelito init`

Then Satelito will `git clone` the
[satelito-sample](https://soucy.cc/git/satelito-sample/files.html) in
you `$HOME` directory.

You should rename `~/satelito-sample` and edit `~/sample/config.lua`
according to your needs.

## Basic concepts and conventions

### More like a page generator

Satelito is designed more like a **static page generator** than a
*static site generator* (ssg), because this app is only able to take
one markdown at a time, otherwise it will throw an error:

    $ satelito -f ~/satelito-sample/content/index.md satelito-sample/content/filmography/moonlight-serenade.md

    Usage: satelito ([-f <file>] | [-p]) [-h] [-e] [<command>] ...

    Error: unknown command 'satelito-sample/content/filmography/moonlight-serenade.md'

The only way to build multiple markdown files, it's to input them
through the pipeline. By example with the `find` program:

    $ find ~/satelito-sample/ -name '*.md' | satelito -p

Or with `ag` (the silver-searcher):

    $ ag '' --markdown -l ~/satelito-sample/ | satelito -p

This choice brings versatility to Satelito. You can render only a part
of your web site without the needs to regenerate the whole
project. And as the last two examples show, this allows you to use it
with other programs in the Unix toolbox.

### The rule of two

Like I said above, with Satelito there is no possibility of *front
matter* in a markdown file. If you want metadata for your content you
have to create a lua file that will have the same name as the markdown
file.

    -rw-r--r-- 1 hs0ucy hs0ucy 115 Fec 29 15:16 trip-to-the-moon.lua
    -rw-r--r-- 1 hs0ucy hs0ucy 801 Fec 29 15:17 trip-to-the-moon.md

#### The metadata file anatomy

A metadata file, in its simplest expression, should look like that:

    return {
      date = "2020-09-01",
      datetime = "14:49:00",
      title = "A Trip to the Moon",
    }

`date`, `datetime` and `title`, are the only required fields.

Note that Satelito will not return an error if a markdown file does
not have a lua equivalent: an HTML file will be created with as title
the basename of the file, then the current datetime.

## Usage

Build a file with the `-f` option:

    `satelito -f ~/satelito-sample/content/index.md`.

Search recursively for all the markdown files with `find`, and piped
directly as input to `satelito` with the `-p` flag:

    `find ~/satelito-sample/content -name '*.md' | satelito -p`.

Same thing but with `ag`:

    `ag '' --markdown -l ~/satelito-sample/content | satelito -p`

Search for all the markdown files of the first level with `find`:

    `find ~/satelito-sample/content -maxdepth 1 -name '*.md' | satelito -p`.

Watch change with `entr` to rebuild the project:

    `find ~/satelito-sample/ | entr -s 'find ~/satelito-sample/content -name "*.md" | satelito -p -e && echo "~/satelito-sample rebuilded at $(date +%T)"'`
