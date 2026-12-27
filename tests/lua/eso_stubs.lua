-- A stand-in game with a few actions. `ESO.load()` loads the add-on into it.

local Stubs = {}

function Stubs.load()
    local game = {
        names = { "JUMP", "CROUCH" },
        bindings = { JUMP = {}, CROUCH = {} },
        chat = {},
        character = "1",
        inCombat = false,
    }
    function game.set(name, key)
        game.bindings[name] = key and { [1] = { key, 0, 0, 0, 0 } } or {}
    end
    function game.key(name)
        return game.bindings[name][1] and game.bindings[name][1][1]
    end

    KEY_INVALID = 0
    EVENT_ADD_ON_LOADED = 1
    SLASH_COMMANDS = {}
    KeyCarryData = nil
    function d(text)
        game.chat[#game.chat + 1] = text
    end
    function GetKeyName(key)
        return "K" .. key
    end
    function GetNumActionLayers()
        return 1
    end
    function GetActionLayerInfo()
        return "General", 1
    end
    function GetActionLayerCategoryInfo()
        return "Movement", #game.names
    end
    function GetActionInfo(_, _, action)
        return game.names[action], true, false
    end
    function GetActionBindingInfo(_, _, action, slot)
        local b = game.bindings[game.names[action]][slot]
        if b then
            return b[1], b[2], b[3], b[4], b[5]
        end
        return 0, 0, 0, 0, 0
    end
    function CallSecureProtected(fn, _, _, action, slot, ...)
        local name = game.names[action]
        if fn == "UnbindAllKeysFromAction" then
            game.bindings[name] = {}
        else
            for other, slots in pairs(game.bindings) do
                for _, b in pairs(slots) do
                    assert(b[1] ~= (...), "key still held by " .. other)
                end
            end
            game.bindings[name][slot] = { ... }
        end
        return true
    end
    function GetUnitName()
        return "Tester"
    end
    function GetCurrentCharacterId()
        return game.character
    end
    function IsUnitInCombat()
        return game.inCombat
    end
    function zo_strlower(s)
        return s:lower()
    end
    function zo_strtrim(s)
        return (s:gsub("^%s+", ""):gsub("%s+$", ""))
    end

    local onLoaded
    EVENT_MANAGER = {
        RegisterForEvent = function(_, _, _, callback)
            onLoaded = callback
        end,
        UnregisterForEvent = function() end,
    }
    dofile(Stubs.root .. "/src/KeyCarry/Layout.lua")
    dofile(Stubs.root .. "/src/KeyCarry/KeyCarry.lua")
    onLoaded(EVENT_ADD_ON_LOADED, "KeyCarry")
    game.run = SLASH_COMMANDS["/keycarry"]
    return game
end

return Stubs
