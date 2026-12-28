# Architecture

## Files

- `src/KeyCarry/Layout.lua`: comparing and applying layouts, with no game calls.
- `src/KeyCarry/KeyCarry.lua`: reads the game's bindings, makes the protected calls, commands.

## Saved data

The global `KeyCarryData`, written to `SavedVariables/KeyCarry.lua`. It is a plain global rather
than `ZO_SavedVars`, so it has no account or server keys and can be copied between machines.

```lua
KeyCarryData = {
    layout = { [actionName] = { [slot] = { key, mod1, mod2, mod3, mod4, label = "..." } } },
    previousLayout = { ... },  -- what the last save replaced
    savedFrom = "character name",
    undo = { character = "id", layout = { ... } },
}
```

- Actions are identified by name: indices move when add-ons differ.
- Only rebindable, visible actions are saved. An unbound action is saved as an empty table.
- `apply` changes only actions that differ, unbinding all of them before binding any.
- Binding calls are protected: they go through `CallSecureProtected` and are refused in combat.
- The game limits how many non-default bindings it keeps (`GetMaxNumSavedKeybindings`). A call
  that fails is reported; the limit is not checked in advance.

## LibExportStore

Not used. It exists to store long strings and unsaveable values, and this data is small tables
of numbers and short strings.

## Checked in game

2026-12-27: bindings saved on one character were applied to every other character on the account,
each made to differ beforehand in different ways, and they then matched.

## To verify in game

- `/keycarry undo` puts the replaced bindings back.
- Copying `SavedVariables/KeyCarry.lua` to another machine works.
- Gamepad bindings survive a save and apply.
