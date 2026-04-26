local PICKED_PACE = 6
local PICKED_FRAMES = 12

function MakeHUD()
    local hud = {
        player = nil,
        smol_stars = {
            visible = false,
            current_y = -38,
            visible_cooldown = 0,
            y_when_visible = 0,
            y_when_hidden = -38,
            count = 0
        },
        big_stars = {
            visible = false,
            current_y = -38,
            visible_cooldown = 0,
            y_when_visible = 8,
            y_when_hidden = -38,
            picked = {nil,nil,nil,nil,nil}
        }
    }

    hud.set_player = function(player)
        hud.player = player
    end

    local function draw_empty_star(index)
        local sx = (index - 1) * 38 + (480 - 38 * 5) // 2
        local sy = hud.big_stars.current_y

        ui.tile(Sprites.find("W1SA"), 80, sx, sy)
        ui.tile(Sprites.find("W1SA"), 81, sx+16, sy)
        ui.tile(Sprites.find("W1SA"), 90, sx, sy+16)
        ui.tile(Sprites.find("W1SA"), 91, sx+16, sy+16)
    end

    local function draw_smol_stars_score()
        local dy = hud.smol_stars.current_y
        local dx = 6
        ui.tile(Sprites.find("W1SA"), 84, dx, dy + 0)
        ui.tile(Sprites.find("W1SA"), 94, dx, dy + 16)

        local digits = {99,85,86,87,88,89,95,96,97,98}
        local units = 1 + hud.smol_stars.count % 10
        local tens = math.floor(hud.smol_stars.count / 10)
        ui.tile(Sprites.find("W1SA"), digits[units], dx + 30, dy + 13)
        ui.tile(Sprites.find("W1SA"), digits[tens + 1], dx + 20, dy + 13)
    end 

    local function draw_static_star(index, taken)
        local sx = (index - 1) * 38 + (480 - 38 * 5) // 2
        local sy = hud.big_stars.current_y
        local padding = taken and 2 or 0

        ui.tile(Sprites.find("W1SA"), 80 + padding, sx, sy)
        ui.tile(Sprites.find("W1SA"), 81 + padding, sx+16, sy)
        ui.tile(Sprites.find("W1SA"), 90 + padding, sx, sy+16)
        ui.tile(Sprites.find("W1SA"), 91 + padding, sx+16, sy+16)
    end

    local function update_visibility()
        local bs = hud.big_stars

        if bs.visible then
            bs.current_y = bs.current_y + (bs.y_when_visible - bs.current_y) // 4
            if bs.visible_cooldown > 0 then
                bs.visible_cooldown = bs.visible_cooldown - 1
            else
                bs.visible = false
            end
        else
            bs.current_y = bs.current_y + (bs.y_when_hidden - bs.current_y) // 4
        end

        local ss = hud.smol_stars
        if ss.visible then
            ss.current_y = ss.current_y + (ss.y_when_visible - ss.current_y) // 4
            if ss.visible_cooldown > 0 then
                ss.visible_cooldown = ss.visible_cooldown - 1
            else
                ss.visible = false 
            end
        else 
            ss.current_y = ss.current_y + (ss.y_when_hidden - ss.current_y) // 4
        end
    end

    hud.mark_star_picked = function(star)
        --print("Star picked at: " .. star.x // 16 .. ", " .. star.y // 16 )

        local sx = star.x // 16
        local sy = star.y // 16
        
        for i, special_star in ipairs(SPECIAL_STARS) do
            if sx == special_star.x and sy == special_star.y then
                hud.big_stars.visible = true
                hud.big_stars.visible_cooldown = 60 * 2 -- 1s
                hud.big_stars.picked[i] = 1

                local r = math.random(1, 3)
                sfx.fx(62, 65, 0.5)
                sfx.fx(198, 60 + (r * 5))
                return 
            end
        end

        hud.smol_stars.count = hud.smol_stars.count + 1
        hud.smol_stars.visible = true
        hud.smol_stars.visible_cooldown = 60 * 4 -- 1s

        local r = math.random(1, 3)
        local pan = 0.5

        if (hud.smol_stars.count % 2) == 0 then pan = 0.2
        else pan = 0.8 end
        sfx.fx(62, 70 + (r) * 5, pan)
    end

    hud.draw = function(frame)
        ui.camera()
        update_visibility()

        --- SpriteSheets.W1SA stars
        for i, star in ipairs(SPECIAL_STARS) do
            if hud.big_stars.picked[i] == nil then 
                draw_static_star(i, false) 
            elseif hud.big_stars.picked[i] >= PICKED_PACE * PICKED_FRAMES then
                draw_static_star(i, true)
            end
        end

        draw_smol_stars_score()

        for i, star in ipairs(SPECIAL_STARS) do
            if hud.big_stars.picked[i] and hud.big_stars.picked[i] < PICKED_PACE * PICKED_FRAMES then
                local sx = (i - 1) * 38 + (480 - 38 * 5) // 2
                local sy = hud.big_stars.current_y
                ui.spr(Sprites.find("strbgh" .. math.floor(hud.big_stars.picked[i] // PICKED_PACE) + 1), sx, sy)
                hud.big_stars.picked[i] = hud.big_stars.picked[i] + 1
            end 
        end
    end

    return hud
end