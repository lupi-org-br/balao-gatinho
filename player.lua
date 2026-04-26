
function MakePlayer(start_x, start_y, on_player_reset)
    local player = {
        radius = 10,
        x = start_x + 8,
        y = start_y + 8,
        acel_x = 0,
        acel_y = 0,
        game_over = false,
        string = {
            {x = 0, y = 0},
            {x = 0, y = 0},
            {x = 0, y = 0}
        },
        interactive = false,
        frozen = false,
        combo_colisions = 0,
    }

    player.state = MakePlayerState(player)

    local DAMPING = 1.42 -- Velocity damping after bounce

    player.distance_to = function(x, y)
        return math.sqrt((player.x - x) ^ 2 + (player.y - y) ^ 2)
    end

    player.current_macro_map_position = function()
        local macro_x = math.floor(player.x / 480)
        local macro_y = math.floor(player.y / 272)
        return macro_x, macro_y
    end

    player.set_frozen = function(frozen, bump_x, bump_y)
        player.frozen = frozen
        player.x = player.x + (bump_x or 0)
        player.y = player.y + (bump_y or 0)
    end

    player.take_hit = function()
        if player.state.is_dying() then return end 
        player.state.change_state(STATE.explode)
    end

    player.update = function(pad, map, particles)

        local _gamepad_actions = function()
            if not player.state.accept_commands() then return end

            if ui.btn(BTN_Z, pad) then
                if not player.state.is(STATE.hold) then
                    if ui.btnp(BTN_Z, pad) == 0 then return end 
                    player.state.change_state(STATE.hold)
                end

                player.interactive = true
                player.acel_x = player.acel_x * 0.92
                player.acel_y = player.acel_y * 0.92
            else 

                if player.state.is(STATE.hold) then
                    player.state.change_state(STATE.breathe)
                end

                if ui.btn(LEFT, pad)  then
                    player.acel_x = math.max(player.acel_x - 0.1, -2)
                    player.interactive = true
                elseif ui.btn(RIGHT, pad) then
                    player.acel_x = math.min(player.acel_x + 0.1, 2)
                    player.interactive = true
                else
                    player.acel_x = player.acel_x * 0.972
                end

                if ui.btn(UP, pad)  then
                    player.acel_y = math.max(player.acel_y - 0.1, -2)
                    player.interactive = true
                elseif ui.btn(DOWN, pad) then
                    player.acel_y = math.min(player.acel_y + 0.1, 2)
                    player.interactive = true
                else
                    player.acel_y = player.acel_y * 0.972
                end
                
            end
        end

        local _apply_gravity = function()
            if player.state.is_dying() then return end 
            if player.state.is(STATE.hold) then return end 
            player.acel_y = player.acel_y + 0.04
        end

        local _update_string = function()
            local target_x = player.acel_x * -1.35
            local target_y = player.acel_y * -1.25
            
            player.string[1].x = player.string[1].x * 0.65 + target_x * 0.6
            player.string[1].y = player.string[1].y * 0.65 + target_y * 0.6
            
            player.string[2].x = player.string[2].x * 0.60 + player.string[1].x * 0.6
            player.string[2].y = player.string[2].y * 0.60 + player.string[1].y * 0.6
            
            player.string[3].x = player.string[3].x * 0.55 + player.string[2].x * 0.6
            player.string[3].y = player.string[3].y * 0.55 + player.string[2].y * 0.6
        end 

        local _process_colisions = function()
            local next_x = player.x + player.acel_x
            local next_y = player.y + player.acel_y
            
            local tile, normal = CheckCollisions({
                x = next_x,
                y = next_y,
                radius = player.radius
            }, map, particles)

            if tile == POI.spike_vertical or tile == POI.big_star then
                player.state.change_state(STATE.explode)
                return

            elseif normal then
                -- Calculate reflection vector: v' = v - 2(v·n)n
                local dot = player.acel_x * normal.x + player.acel_y * normal.y
                player.acel_x = player.acel_x - 2 * dot * normal.x
                player.acel_y = player.acel_y - 2 * dot * normal.y
                player.acel_x = ui.mid(-2, player.acel_x * DAMPING, 2)
                player.acel_y = ui.mid(-2,player.acel_y * DAMPING, 2)

                local candidate_x = player.x + player.acel_x
                local candidate_y = player.y + player.acel_y

                -- Double check: ensures the bounce result is safe
                local tile2, normal2 = CheckCollisions({
                    x = candidate_x,
                    y = candidate_y,
                    radius = player.radius
                }, map, particles)

                if tile2 or normal2 then
                    -- If the bounce destination is still invalid, stay put!
                    next_x = player.x
                    next_y = player.y
                else
                    next_x = candidate_x
                    next_y = candidate_y
                end

                player.state.change_state(STATE.hit)
                player.combo_colisions = player.combo_colisions + 1
            else 
                player.combo_colisions = player.combo_colisions - 1
                if player.combo_colisions < 0 then player.combo_colisions = 0 end
            end
         
            if player.combo_colisions > 2 then
                player.state.change_state(STATE.explode)
                return
            end
        
            player.x = next_x
            player.y = next_y
        end 

        if not player.frozen then _gamepad_actions() end 
        if player.interactive and not player.frozen and not player.state.is_dying() then 
            _process_colisions()
            _update_string()
            _apply_gravity()
        end 
        player.state.update()

        if player.state.is(STATE.dead) then
            player.state.change_state(STATE.reset)
            player.frozen = true
            player.interactive = false
            player.acel_x = 0
            player.acel_y = 0

            player.string[1].x = 0
            player.string[1].y = 0
            player.string[2].x = 0
            player.string[2].y = 0
            player.string[3].x = 0
            player.string[3].y = 0

            on_player_reset(player)
        end
    end

    player.draw = function(frame, map)

        local sprite_frame = player.state.sprite_for_state()
        if sprite_frame == nil then return end 

        local px = player.x
        local py = player.y
        local sx = px + 0
        local sy = py + 8

        if not player.state.is_dying() then
            local seg1_x = sx + player.string[1].x
            local seg1_y = sy + player.string[1].y + 4
            local seg2_x = sx + player.string[2].x
            local seg2_y = sy + player.string[2].y + 6
            local seg3_x = sx + player.string[3].x
            local seg3_y = sy + player.string[3].y + 9
            
            ui.line(sx, sy, seg1_x, seg1_y, COLORS.WHITE)
            ui.line(seg1_x, seg1_y, seg2_x, seg2_y, COLORS.WHITE)
            ui.line(seg2_x, seg2_y, seg3_x, seg3_y, COLORS.WHITE)
        end 

        if DEBUG == false then 
            ui.spr(Sprites.find(sprite_frame), px-16, py-20)
        else 
            ui.circ(px, py, player.radius, 13)
            ui.circ(px, py, 1, 13)
        end
    end 
    return player
end 