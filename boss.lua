local STATE = {
    idle = 1,
    attack = 2,
    magic = 3,
    move = 4,
    heal = 5,
    hit = 6,
    dead = 7
}

local ATK_DIST = 30
local ATK_PACE = 4
local MGC_PACE = 6
local MOVE_PACE = 4
local HEAL_PACE = 4
local HIT_PACE = 6
local DEAD_PACE = 8

local updaters = {
    [STATE.idle] = function(boss, map, player)
        boss.frame = boss.frame + 1

        -- if boss.frame % 30 == 0 then
        --     --sfx.fx(3, 32 + math.random(1, 3) * 3)
        -- end

        if player.distance_to(boss.x, boss.y) < ATK_DIST and not player.state.is_dying() then
            boss.frame = 0
            boss.state = STATE.attack
        elseif boss.frame >= 160 then
            boss.frame = 0
            if math.random(4) == 1 then
                boss.state = STATE.move
            else
                boss.state = STATE.magic
            end
        end
    end,
    [STATE.attack] = function(boss, map, player)
        boss.frame = boss.frame + 1

        -- if boss.frame == 12 then 
        --     --sfx.fx(31, 40 + math.random(1, 3) * 3) 
        -- end

        if boss.frame >= 4 * ATK_PACE and player.distance_to(boss.x, boss.y) < ATK_DIST then 
            player.take_hit()
            boss.frame = 0
            boss.state = STATE.heal
        end

        if boss.frame >= 8 * ATK_PACE then
            boss.frame = 0
            boss.state = STATE.idle
        end
    end,
    [STATE.magic] = function(boss, map, player)
        boss.frame = boss.frame + 1

        -- if boss.frame == 5 + 1 then  --sfx.fx(40, 40) end
        -- if boss.frame == 5 + 15 then  --sfx.fx(40, 45) end
        -- if boss.frame == 5 + 26 then  --sfx.fx(40, 50) end
        -- if boss.frame == 115 then 
        --     --sfx.fx(198, 60 + math.random(1, 3) * 3) 
        --     --sfx.fx(175, 40 + math.random(1,6))
        -- end
        
        if boss.frame == 16 * MGC_PACE then
            boss.add_drop(player)
        elseif boss.frame >= 20 * MGC_PACE then
            boss.frame = 0
            boss.state = STATE.idle
        end

        if player.distance_to(boss.x, boss.y) < ATK_DIST and not player.state.is_dying() then
            boss.frame = 0
            boss.state = STATE.attack
        end
    end,
    [STATE.move] = function(boss, map, player)
        boss.frame = boss.frame + 1

        -- if boss.frame % 20 == 0 then
        --     --sfx.fx(3, 32 + math.random(1, 3) * 3)
        -- end
        
        local dx = player.x - boss.x
        local dy = player.y - boss.y
        local dist = player.distance_to(boss.x, boss.y)

        if dist > 0 then
            dx = dx / dist * 2
            dy = dy / dist * 2
            boss.x = boss.x + dx
            boss.y = boss.y + dy
        end

        if player.distance_to(boss.x, boss.y) < ATK_DIST and not player.state.is_dying() then
            boss.frame = 0
            boss.state = STATE.attack
        elseif boss.frame >= 20 * MOVE_PACE + boss.hits * 40 then
            boss.frame = 0
            boss.state = STATE.idle
        end
    end,
    [STATE.heal] = function(boss, map, player)
        boss.frame = boss.frame + 1
        boss.hits  = 0

        -- if boss.frame == 2 then 
        --     --sfx.fx(58, 40)
        -- end 

        if boss.frame < 24 * HEAL_PACE then
            local dx = (boss.ox - boss.x) / 60
            local dy = (boss.oy - boss.y) / 60
            boss.x = boss.x + dx
            boss.y = boss.y + dy
        end

        if boss.frame >= 24 * HEAL_PACE then
            boss.frame = 0
            boss.state = STATE.idle
        end
    end,
    [STATE.hit] = function(boss, map, player)
        boss.frame = boss.frame + 1

        -- if boss.frame == 2 then 
        --     --sfx.fx(16, 38 + math.random(1, 3) * 3)
        -- end 

        if boss.frame >= 24 * HIT_PACE then
            boss.frame = 0
            boss.state = STATE.move
        end
    end,
    [STATE.dead] = function(boss, map, player)
        boss.frame = boss.frame + 1

        -- if boss.frame == 2 then  --sfx.fx(16, 38 + math.random(1, 3) * 3) end 
        -- if boss.frame == 105 then  --sfx.fx(63, 52) end
        -- if boss.frame == 115 then  --sfx.fx(63, 62) end

        if boss.frame >= 25 * DEAD_PACE and boss.y < boss.oy + 140 then
            boss.y = boss.y + 1

            -- if boss.frame % 20 == 0 then
            --     --sfx.fx(198, 30 + (boss.y // 60))
            -- end
        end

        if boss.frame >= 40 * DEAD_PACE then
            boss.frame = 25 * DEAD_PACE
        end

        if boss.y > boss.oy + 140 then
            player.game_over = true
        end 
    end,
}

local spriters = {
    [STATE.idle] = function(boss, map)
        return "bsid" .. math.floor((boss.frame / 6) % 8 + 1)
    end,
    [STATE.attack] = function(boss, map)
        return "bsat" .. math.floor((boss.frame / ATK_PACE) % 8 + 1)
    end,
    [STATE.magic] = function(boss, map)
        return "bsmg" .. math.floor((boss.frame / MGC_PACE) % 20 + 1)
    end,
    [STATE.move] = function(boss, map)
        return "bsid" .. math.floor((boss.frame / MOVE_PACE) % 8 + 1)
    end,
    [STATE.heal] = function(boss, map)
        return "bshl" .. math.floor((boss.frame / HEAL_PACE) % 24 + 1)
    end,
    [STATE.hit] = function(boss, map)
        return "bsdn" .. math.floor((boss.frame / HIT_PACE) % 24 + 1)
    end,
    [STATE.dead] = function(boss, map)
        return "bsdr" .. math.floor((boss.frame / DEAD_PACE) % 40 + 1)
    end,
}

function MakeBoss(sx, sy, map)
    local boss = {
        hits = 0,
        x = sx,
        y = sy,
        ox = sx,
        oy = sy,
        width = 72,
        height = 78,
        state = STATE.idle,
        frame = 0,
        drop = {}
    }

    boss.add_drop = function(player)
        local drop = {
            frame = 0,
            x = player.x,
            y = sy - 164,
            acel_y = 1
        }

        drop.update = function(player, particles) 
            drop.frame = drop.frame + 1
            local to_remove = false 

            if drop.y > sy + 100 then to_remove = true end

            if player.distance_to(drop.x, drop.y) < 16 then
                for i = 1, 10 do particles.add_particle(drop.x, drop.y, 0, -0.5, 3) end
                player.take_hit()
                boss.frame = 0
                boss.state = STATE.heal 
                to_remove = true
            end

            -- check if this drop is close to the boss
            if math.sqrt((drop.x - boss.x) ^ 2 + (drop.y - boss.y) ^ 2) < 18 then
                for i = 1, 10 do particles.add_particle(drop.x, drop.y, 0, -0.5, 3) end
                to_remove = true
                boss.hits = boss.hits + 1
                boss.frame = 0
                boss.state = boss.hits < 3 and STATE.hit or STATE.dead
            end

            if to_remove then
                for i, d in ipairs(boss.drop) do
                    if d == drop then
                        table.remove(boss.drop, i)
                        break
                    end
                end
            elseif drop.frame > 16 then
                drop.y = drop.y + drop.acel_y
                drop.acel_y = drop.acel_y + 0.1
                if drop.acel_y > 4 then drop.acel_y = 4 end
            end 
        end 

        drop.draw = function()
            local kind
            if boss.hits == 0 then kind = "drpb"
            elseif boss.hits == 1 then  kind = "drpp"
            else kind = "drpe" end

            if drop.frame < 16 then
                if drop.frame % 4 < 2 then 
                    ui.spr(Sprites.img.boss[kind .. "z"], drop.x - 16, drop.y - 16)
                end 
            else 
                ui.spr(Sprites.img.boss[kind], drop.x - 16, drop.y - 16)
            end 
        end

        table.insert(boss.drop, drop)
    end 

    boss.update = function(player, particles)
        updaters[boss.state](boss, map, player)
        for _, drop in ipairs(boss.drop) do
            drop.update(player, particles)
        end
    end

    boss.draw = function()
        local sprite = spriters[boss.state](boss, map)
        ui.spr(Sprites.img.boss[sprite], boss.x - boss.width / 2 , boss.y - boss.height / 2)

        for _, drop in ipairs(boss.drop) do
            drop.draw()
        end
    end

    return boss
end