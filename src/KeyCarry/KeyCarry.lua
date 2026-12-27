-- The part that talks to the game. /keycarry save | apply | undo

local Layout = KeyCarryLayout
local ADDON = "KeyCarry"

local function Say(text)
    d("KeyCarry: " .. text)
end

local function Label(key, ...)
    local parts = {}
    for i = 1, select("#", ...) do
        local mod = select(i, ...)
        if mod ~= KEY_INVALID then
            parts[#parts + 1] = GetKeyName(mod)
        end
    end
    parts[#parts + 1] = GetKeyName(key)
    return table.concat(parts, "+")
end

--- The current layout, and where each action lives: { [name] = { layer, category, action } }.
local function Read()
    local layout, where = {}, {}
    for layer = 1, GetNumActionLayers() do
        local _, numCategories = GetActionLayerInfo(layer)
        for category = 1, numCategories do
            local _, numActions = GetActionLayerCategoryInfo(layer, category)
            for action = 1, numActions do
                local name, rebindable, hidden = GetActionInfo(layer, category, action)
                if rebindable and not hidden then
                    local slots = {}
                    for slot = 1, Layout.SLOTS do
                        local key, m1, m2, m3, m4 = GetActionBindingInfo(layer, category, action, slot)
                        if key ~= KEY_INVALID then
                            slots[slot] = { key, m1, m2, m3, m4, label = Label(key, m1, m2, m3, m4) }
                        end
                    end
                    layout[name] = slots
                    where[name] = { layer, category, action }
                end
            end
        end
    end
    return layout, where
end

local function Apply(current, where, wanted)
    return Layout.Apply(current, wanted, {
        unbindAll = function(name)
            local at = where[name]
            return CallSecureProtected("UnbindAllKeysFromAction", at[1], at[2], at[3])
        end,
        bind = function(name, slot, b)
            local at = where[name]
            return CallSecureProtected("BindKeyToAction", at[1], at[2], at[3], slot, b[1], b[2], b[3], b[4], b[5])
        end,
    })
end

local function Report(changed, failed)
    Say(string.format("changed %d actions.", changed))
    if #failed > 0 then
        Say(string.format("%d failed, first: %s", #failed, table.concat(failed, ", ", 1, math.min(#failed, 5))))
    end
end

local commands = {}

function commands.save()
    local layout = Read()
    KeyCarryData.previousLayout = KeyCarryData.layout
    KeyCarryData.layout = layout
    KeyCarryData.savedFrom = GetUnitName("player")
    Say("saved this character's bindings. /reloadui writes them to disk.")
end

function commands.apply()
    if not KeyCarryData.layout then
        return Say("nothing saved yet. Use /keycarry save on a character that is set up.")
    end
    if IsUnitInCombat("player") then
        return Say("you are in combat; try again after.")
    end
    local current, where = Read()
    KeyCarryData.undo = { character = GetCurrentCharacterId(), layout = current }
    Report(Apply(current, where, KeyCarryData.layout))
    local missing = Layout.CountMissing(current, KeyCarryData.layout)
    if missing > 0 then
        Say(string.format("%d saved actions do not exist here (add-ons that are off or not installed).", missing))
    end
end

function commands.undo()
    local undo = KeyCarryData.undo
    if not undo or undo.character ~= GetCurrentCharacterId() then
        return Say("nothing to undo for this character.")
    end
    if IsUnitInCombat("player") then
        return Say("you are in combat; try again after.")
    end
    local current, where = Read()
    Report(Apply(current, where, undo.layout))
end

local function OnSlash(args)
    local command = commands[zo_strlower(zo_strtrim(args or ""))]
    if command then
        return command()
    end
    Say("/keycarry save, apply or undo.")
    if KeyCarryData.layout then
        Say("saved bindings are from " .. tostring(KeyCarryData.savedFrom) .. ".")
    end
end

EVENT_MANAGER:RegisterForEvent(ADDON, EVENT_ADD_ON_LOADED, function(_, name)
    if name ~= ADDON then
        return
    end
    EVENT_MANAGER:UnregisterForEvent(ADDON, EVENT_ADD_ON_LOADED)
    -- A plain global, not ZO_SavedVars: the file then has no account or server keys and
    -- can be copied to another machine as it is.
    KeyCarryData = KeyCarryData or {}
    SLASH_COMMANDS["/keycarry"] = OnSlash
end)
