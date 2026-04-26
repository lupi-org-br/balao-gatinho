function CheckCollisions(player, map, particles)

    local colision_radius = player.radius * 0.7

    local coliders = {
        -- Axis-aligned sensors with collision side
        {x = player.x + colision_radius, y = player.y, type = COL_AXIS_X, side = "right"},
        {x = player.x - colision_radius, y = player.y, type = COL_AXIS_X, side = "left"},
        {x = player.x, y = player.y + colision_radius, type = COL_AXIS_Y, side = "bottom"},
        {x = player.x, y = player.y - colision_radius, type = COL_AXIS_Y, side = "top"},

        -- Diagonal sensors
        {x = player.x + colision_radius * 0.95, y = player.y + colision_radius * 0.95, type = COL_D, side = "bottom_right"},
        {x = player.x - colision_radius * 0.95, y = player.y + colision_radius * 0.95, type = COL_D, side = "bottom_left"},
        {x = player.x + colision_radius * 0.95, y = player.y - colision_radius * 0.95, type = COL_D, side = "top_right"},
        {x = player.x - colision_radius * 0.95, y = player.y - colision_radius * 0.95, type = COL_D, side = "top_left"}
    }

    local bounce_counter = 0
    local function bump_fx()
        bounce_counter = (bounce_counter + 1) % 2
        sfx.fx(3 + bounce_counter, 30 + (math.random(1, 3) * 3))
    end 

    for _, collider in ipairs(coliders) do
        local cx, cy = collider.x, collider.y
        local tx, ty = cx // 16, cy // 16
        local tile = map.poiAt(cx, cy) 

        if tile == POI.spike_vertical then
            return tile, nil
        end 

        if tile == POI.collide then
            -- Axis-aligned collision
            if DEBUG then ui.circfill(cx, cy, 2, 14) end

            for i = 1, 5 do 
              if collider.side == "right" then
                particles.add_particle(cx, cy, -0.5, 0)
              elseif collider.side == "left" then
                particles.add_particle(cx, cy, 0.5, 0)
              elseif collider.side == "bottom" then
                particles.add_particle(cx, cy, 0, 0)
              elseif collider.side == "top" then
                particles.add_particle(cx, cy, 0, 2)
              end
            end
            bump_fx()
            return tile, COL_NORMALS[collider.type][collider.side]

        -- Handle diagonal collisions
        elseif tile == POI.collide_bottom_left_diagonal then
            local dx, dy = cx % 16, cy % 16
            if dy > dx then
                if DEBUG then ui.circfill(cx, cy, 2, 14) end
                for i = 1, 5 do particles.add_particle(cx, cy, 0.5, 0) end
                bump_fx()
                return tile, COL_NORMALS[COL_D].bottom_left
            end
        elseif tile == POI.collide_bottom_right_diagonal then
            local dx, dy = cx % 16, cy % 16
            if dx > 16 - dy then
                if DEBUG then ui.circfill(cx, cy, 2, 14) end
                for i = 1, 5 do particles.add_particle(cx, cy, -0.5, 0.5) end
                bump_fx()
                return tile, COL_NORMALS[COL_D].bottom_right
            end
        elseif tile == POI.collide_top_left_diagonal then
            local dx, dy = cx % 16, cy % 16
            if dx + dy < 16 then
                if DEBUG then ui.circfill(cx, cy, 2, 14) end
                for i = 1, 5 do particles.add_particle(cx, cy, 0.5, 0.5) end
                bump_fx()
                return tile, COL_NORMALS[COL_D].top_left
            end
        elseif tile == POI.collide_top_right_diagonal then
            local dx, dy = cx % 16, cy % 16
            if dy < dx then
                if DEBUG then ui.circfill(cx, cy, 2, 14) end
                for i = 1, 5 do particles.add_particle(cx, cy, -0.5, 1.0) end
                bump_fx()
                return tile, COL_NORMALS[COL_D].top_right
            end
        elseif DEBUG then
            ui.circfill(cx, cy, 2, 10)
        end
    end
    
    return nil, nil  -- No collision
end