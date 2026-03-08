
STATE = {
    idle = 1,
    hit = 2,
    explode = 3,
    dead = 4,
    hold = 5,
    breathe = 6,
    reset = 7
}

local updaters = {
    [STATE.idle] = function(context)
        context.frame = context.frame + 1
    end,
    [STATE.hit] = function(context)
        context.frame = context.frame + 1
        if context.frame > 8 then
            context.frame = 0
            context.state = STATE.idle
        end
    end,
    [STATE.explode] = function(context)
        context.frame = context.frame + 1
        if context.frame >= 24 then
            context.frame = 0
            context.state = STATE.dead
        end

        -- if context.frame == 2 then sfx.fx(26, 50) end
    end,
    [STATE.dead] = function(context) end,
    [STATE.hold] = function(context)
        context.frame = context.frame + 1
        if context.frame >= 8 * 30 then
            context.frame = 0
            context.state = STATE.explode
        end

        -- if context.frame == 18 then 
        --     sfx.fx(175, 50)
        -- end
        -- if context.frame == 30 then 
        --     sfx.fx(175, 40)
        -- end
    end,
    [STATE.breathe] = function(context)
        context.frame = context.frame + 1
        if context.frame >= 28 then
            context.frame = 0
            context.state = STATE.idle
        end

        -- if context.frame == 2 then 
        --     sfx.fx(8, 35)
        -- end
    end,
    [STATE.reset] = function(context)
        context.frame = context.frame + 1
        if context.frame >= 3 * 8 then
            context.frame = 0
            context.state = STATE.idle
            context.player.set_frozen(false,0,0)
        end

        -- if context.frame == 2 then 
        --     sfx.fx(25, 40 + (math.random(1,10) * 2 ) )
        -- end
    end
}

local spriters = {
    [STATE.idle] = function(context)
        return "_hero" .. math.floor(1 + (context.frame/8) % 16)
    end,
    [STATE.hit] = function(context)
        return "_hero17"
    end,
    [STATE.explode] = function(context)
        return "plyexp" .. math.floor(1 + context.frame // 4) 
    end,
    [STATE.dead] = function(context)
        return nil 
    end,
    [STATE.hold] = function(context)
        if context.frame < 8 * 4 then 
            return "plyhld" .. math.floor(ui.mid(1, context.frame // 4, 33))
        elseif context.frame < 8 * 20 then
            return "plyhld9"
        elseif context.frame < 8 * 30 then
            local df = context.frame - 8 * 20
            return "plyhld" .. 18 + (df // 4)%16
        end
    end,
    [STATE.breathe] = function(context)
        return "plybre" .. math.floor(ui.mid(1, context.frame // 4, 7))
    end,
    [STATE.reset] = function(context)
        return "plrs" .. math.floor(ui.mid(1, context.frame // 3, 8))
    end
}

function MakePlayerState(player) 

    local context = {
        state = STATE.idle,
        player = player,
        frame = 0,
    }

    return {
        is = function(state)
            return context.state == state
        end,
        change_state = function(new_state)
            context.state = new_state
            context.frame = 0
        end,
        accept_commands = function()
            return context.state == STATE.idle or context.state == STATE.hold or context.state == STATE.breathe
        end,
        is_dying = function()
            return context.state == STATE.dead or context.state == STATE.explode
        end,
        update = function()
            updaters[context.state](context)
        end,
        sprite_for_state = function()
            return spriters[context.state](context)
        end
    }
end