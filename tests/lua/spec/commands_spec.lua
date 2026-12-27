local game

describe("/keycarry", function()
    before_each(function()
        game = ESO.load()
        game.set("JUMP", 10)
        game.set("CROUCH", 20)
        game.run("save")
        game.set("JUMP", 20)
        game.set("CROUCH", 10)
    end)

    it("applies the saved keys, freeing each key before binding it", function()
        game.run("apply")
        eq({ game.key("JUMP"), game.key("CROUCH") }, { 10, 20 })
    end)

    it("undoes the last apply", function()
        game.run("apply")
        game.run("undo")
        eq({ game.key("JUMP"), game.key("CROUCH") }, { 20, 10 })
    end)

    it("does not undo another character's apply", function()
        game.run("apply")
        game.character = "2"
        game.run("undo")
        eq(game.key("JUMP"), 10)
    end)

    it("changes nothing in combat", function()
        game.inCombat = true
        game.run("apply")
        eq(game.key("JUMP"), 20)
    end)

    it("keeps the layout saved before this one", function()
        game.run("save")
        eq(KeyCarryData.previousLayout.JUMP[1][1], 10)
        eq(KeyCarryData.layout.JUMP[1][1], 20)
    end)
end)
