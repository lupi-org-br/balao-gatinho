function MakeDirector()
    local start_mmap_x = 9 --  9 --12 - 1
    local start_mmap_y = 9 --- 1
    
    local director = {
        state = "idle", -- "idle" or "to_up", "to_down", "to_left", "to_right"
        current_maps = {},
        hud = MakeHUD(),
        
        -- camera control for maps
        cam_x = start_mmap_x * 480,
        cam_y = start_mmap_y * 272,

        -- transition control
        current_mx = start_mmap_x, -- macro x for current playable map
        current_my = start_mmap_y, -- macro y for current playable map
        next_mx = nil, -- in a map move, will have the macro x for the next map
        next_my = nil, -- in a map move, will have the macro y for the next map
        move_x = 0, -- -1 is move left, 1 is move right
        move_y = 0, -- -1 is move up, 1 is move down
        game_clear_time = nil
    }

    director.get_map_at = function(macro_x, macro_y)
        if macro_x == nil or macro_y == nil then
            return nil
        end

        local key = "M" .. (macro_x + 1) .. "_" .. (macro_y + 1)
        if not director.current_maps[key] then
            local new_map = MakeMap(key, macro_x, macro_y)
            director.current_maps[key] = new_map
            new_map.stars.on_star_picked = function(star)
                director.hud.mark_star_picked(star)
            end 
        end

        return director.current_maps[key]
    end

    director.get_game_start = function()
        local map = director.get_map_at(start_mmap_x, start_mmap_y)
        return map.start_x + start_mmap_x * 480 , map.start_y + start_mmap_y * 272
    end

    director.on_player_reset = function(player)
        local current_map = director.get_map_at(director.current_mx, director.current_my)
        player.x = current_map.start_x + director.current_mx * 480
        player.y = current_map.start_y + director.current_my * 272
        for _, map in pairs(director.current_maps) do
            map.on_player_reset()
        end
    end

    director.adjust_camera = function(player)
        local d = director
        
        if d.state == "move" then
            d.cam_x = d.cam_x + 16 * d.move_x
            d.cam_y = d.cam_y + 16 * d.move_y

            local complete = false
            if d.move_x ~= 0 and math.abs(d.cam_x) % 480 == 0 then
                complete = true
            end 
            
            if d.move_y ~= 0 and  math.abs(d.cam_y) % 272 == 0 then
                complete = true
            end

            if complete then
                d.state = "idle"
                d.current_mx = d.next_mx
                d.current_my = d.next_my
                d.next_mx = nil
                d.next_my = nil
                player.set_frozen(false, 8 * d.move_x, 8 * d.move_y)
            end
        end 

        ui.camera(d.cam_x, d.cam_y)
    end

    director.check_for_transtition = function(player)
        local d = director
        local pmx, pmy = player.current_macro_map_position()

        if d.state == "idle" and (pmx ~= d.current_mx or pmy ~= d.current_my) then
            local dx = pmx - d.current_mx
            local dy = pmy - d.current_my

            if math.abs(dx) + math.abs(dy) == 1 then
                d.state = "move"
                d.next_mx = pmx
                d.next_my = pmy
                d.move_x = dx
                d.move_y = dy
                player.set_frozen(true, 8 * dx, 8 * dy)
            end
        end
    end

    director.run = function(frame, player, particles)

        if player.game_over == true then
            if director.game_clear_time == nil then
                director.game_clear_time = frame
                sfx.volume(0.5)
            end

            ui.cls(82)
            ui.camera(0, 0)

            local sx = 80
            local sy = 100
            ui.tile(Sprites.find("W1SA"), 80 + 2, sx, sy)
            ui.tile(Sprites.find("W1SA"), 81 + 2, sx+16, sy)
            ui.tile(Sprites.find("W1SA"), 90 + 2, sx, sy+16)
            ui.tile(Sprites.find("W1SA"), 91 + 2, sx+16, sy+16)

            ui.print("FIM? Obrigado por jogar!", 80, 136, 46)
            ui.print("- Carol, Lino, Rafa, Toso, Tulipa", 80, 136 + 14, 48)

            local timer = string.format("%02d:%02d", (director.game_clear_time // 60) // 60, (director.game_clear_time // 60) % 60)
            ui.print("Tempo - \1\3 " .. timer, 80, 136 + 14 + 28, 48)
            ui.print("Estrelas - \1\3 " .. director.hud.smol_stars.count .. "/99" , 80, 136 + 14 + 28 + 14, 48)
            return
        end

        local map = director.get_map_at(director.current_mx, director.current_my)
        local next = director.get_map_at(director.next_mx, director.next_my)

        director.adjust_camera(player)

        player.update(0, map, particles)
        if not next then map.stars.update(player) end
        map.update_for_player(player, particles)

        map.draw_bg(frame)
        if next then next.draw_bg(frame) end

        player.draw(frame, map)
        
        map.stars.draw(frame)
        if next then next.stars.draw(frame) end

        particles.update_particles()
        
        map.draw_fg(frame)
        if next then next.draw_fg(frame) end
        
        director.check_for_transtition(player)
        director.hud.draw(frame)

        local timer = string.format("%02d:%02d", (frame // 60) // 60, (frame // 60) % 60)
        ui.print(timer, 445, 4, COLORS.CLOCK_SHADOW)
        ui.print(timer, 445, 3, COLORS.CLOCK_TEXT)
    end 

    return director
end 