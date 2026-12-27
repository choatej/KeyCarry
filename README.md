# KeyCarry

[![CI](https://github.com/choatej/KeyCarry/actions/workflows/ci.yml/badge.svg)](https://github.com/choatej/KeyCarry/actions/workflows/ci.yml)

An Elder Scrolls Online add-on: save your key bindings once, apply them to any character, and
carry them to another machine. It is in alpha and has not yet been checked in game.

## Install

Download the zip from the latest release and unzip it into
`Documents/Elder Scrolls Online/live/AddOns/`, or from a checkout run `task deploy`.
Then `/reloadui` in game.

## Use

| Command | What it does |
|---|---|
| `/keycarry save` | Save this character's bindings |
| `/keycarry apply` | Make this character match the saved bindings |
| `/keycarry undo` | Put back what `apply` replaced on this character (last apply only) |

Only actions that differ are changed. Actions the saved bindings do not mention are left alone.

## Moving to another machine

1. Install the add-on there.
2. On the first machine, `/keycarry save`, then `/reloadui` or quit.
3. With the game closed on the second, copy `live/SavedVariables/KeyCarry.lua` across.
4. In game, `/keycarry apply`.

If both machines sync `Documents` through OneDrive, the file may travel by itself.

In the file, each binding is five key codes (key and four modifiers). `label` only describes
them; changing a label changes nothing.

## Development

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
