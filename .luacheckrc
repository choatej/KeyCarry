-- Luacheck configuration. ESO runs Lua 5.1.
std = "lua51"
max_line_length = 120

exclude_files = { ".claude/", ".local/" }

-- The add-on writes its saved variables global, its Layout namespace and its slash command.
-- The rest are game globals it reads.
files["src/KeyCarry/"] = {
    globals = { "KeyCarryData", "KeyCarryLayout", "SLASH_COMMANDS" },
    read_globals = {
        "d",
        "EVENT_MANAGER",
        "EVENT_ADD_ON_LOADED",
        "KEY_INVALID",
        "CallSecureProtected",
        "GetActionBindingInfo",
        "GetActionInfo",
        "GetActionLayerCategoryInfo",
        "GetActionLayerInfo",
        "GetCurrentCharacterId",
        "GetKeyName",
        "GetNumActionLayers",
        "GetUnitName",
        "IsUnitInCombat",
        "zo_strlower",
        "zo_strtrim",
    },
}

-- The stand-in game defines the globals the add-on reads.
files["tests/"] = {
    allow_defined = true,
    globals = { "KeyCarryData", "SLASH_COMMANDS" },
    read_globals = { "describe", "it", "before_each", "eq", "truthy", "falsy", "raises", "ESO" },
    ignore = { "111", "112", "113", "121", "131", "212" },
}
