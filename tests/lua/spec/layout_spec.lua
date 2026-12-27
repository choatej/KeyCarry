local Layout = dofile(ESO.root .. "/src/KeyCarry/Layout.lua")

describe("Layout", function()
    it("leaves identical actions alone", function()
        eq(Layout.Changed({ A = {} }, { A = {} }), {})
    end)

    it("ignores labels when comparing", function()
        local current = { A = { { 1, 0, 0, 0, 0, label = "x" } } }
        eq(Layout.Changed(current, { A = { { 1, 0, 0, 0, 0 } } }), {})
    end)

    it("leaves actions the saved layout does not mention", function()
        eq(Layout.Changed({ A = {} }, {}), {})
    end)

    it("counts saved actions this character lacks", function()
        eq(Layout.CountMissing({}, { A = {} }), 1)
    end)

    it("reports the actions where a call failed", function()
        local changed, failed = Layout.Apply({ A = {} }, { A = { { 1, 0, 0, 0, 0 } } }, {
            unbindAll = function()
                return true
            end,
            bind = function()
                return false
            end,
        })
        eq(changed, 1)
        eq(failed, { "A" })
    end)
end)
