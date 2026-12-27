-- Pure logic: no game calls, so it can be tested offline.
--
-- A layout is { [actionName] = { [slot] = { key, mod1, mod2, mod3, mod4, label = string|nil } } }.
-- Actions are identified by name, because indices move when add-ons differ. An unbound slot
-- is absent; an action with no bound slots is an empty table. `label` is for people reading
-- the file and is never applied.

local Layout = {}

Layout.SLOTS = 4

local function SameBinding(a, b)
    if a == nil or b == nil then
        return a == b
    end
    for i = 1, 5 do
        if a[i] ~= b[i] then
            return false
        end
    end
    return true
end

local function SameSlots(a, b)
    for slot = 1, Layout.SLOTS do
        if not SameBinding(a[slot], b[slot]) then
            return false
        end
    end
    return true
end

--- Names, sorted, of the actions that exist here and are bound differently from `wanted`.
function Layout.Changed(current, wanted)
    local names = {}
    for name, slots in pairs(current) do
        if wanted[name] and not SameSlots(slots, wanted[name]) then
            names[#names + 1] = name
        end
    end
    table.sort(names)
    return names
end

--- Number of actions in `wanted` that this character does not have.
function Layout.CountMissing(current, wanted)
    local count = 0
    for name in pairs(wanted) do
        if not current[name] then
            count = count + 1
        end
    end
    return count
end

--- Make the changed actions match `wanted`.
-- Every changed action is unbound before anything is bound, so a key moving from one
-- action to another is free by the time it is bound again.
-- @param ops table { unbindAll = function(name) -> bool, bind = function(name, slot, binding) -> bool }
-- @return number actions changed
-- @return table sorted names of the actions where a call failed
function Layout.Apply(current, wanted, ops)
    local names = Layout.Changed(current, wanted)
    local failed = {}
    for _, name in ipairs(names) do
        if not ops.unbindAll(name) then
            failed[name] = true
        end
    end
    for _, name in ipairs(names) do
        for slot = 1, Layout.SLOTS do
            local binding = wanted[name][slot]
            if binding and not ops.bind(name, slot, binding) then
                failed[name] = true
            end
        end
    end
    local failedNames = {}
    for name in pairs(failed) do
        failedNames[#failedNames + 1] = name
    end
    table.sort(failedNames)
    return #names, failedNames
end

KeyCarryLayout = Layout
return Layout
