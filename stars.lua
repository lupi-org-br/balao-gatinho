function MakeStars(map, macro_x, macro_y)
    local mdx = macro_x * 30 * 16 -- mapa delta em x
    local mdy = macro_y * 17 * 16 -- mapa delta em y
    
    local stars = {
        on_star_picked = function() end,
        big = {},
        smol = {}
    }

    if map.POI == nil or map.POI.pois == nil or map.metadata == nil then
        return stars
    end

    for i, poi in pairs(map.POI.pois) do
        if poi == POI.big_star then
            local x = ((i - 1) % map.metadata.width) // 1
            local y = ((i - 1) / map.metadata.width) // 1
            table.insert(stars.big, {x = x * 16 + mdx, y = y * 16 + mdy})
        elseif poi == POI.smol_star then
            local x = ((i - 1) % map.metadata.width) // 1
            local y = ((i - 1) / map.metadata.width) // 1
            table.insert(stars.smol, {x = x * 16 + mdx, y = y * 16 + mdy})
        end
    end

    stars.draw = function(new_frame)
        if DEBUG == true then return end

        local function draw_collection(stars, prefix)
            for _, star in ipairs(stars) do
                if star.taken then
                    local sprite_frame = "str" .. prefix .. "t" .. math.floor(star.taken // 3) + 1
                    ui.spr(Sprites.find(sprite_frame), star.x, star.y)
                else
                    local smx = ((star.x // 16) % 2) * 4
                    local sprite_frame = "str" .. prefix .. "l" .. math.floor(new_frame // 4 ) % 16 + 1
                    ui.spr(Sprites.find(sprite_frame), star.x, star.y + math.sin(new_frame / 10 + smx) * 2  ) 
                end
            end
        end

        draw_collection(stars.smol, "sm")
        draw_collection(stars.big, "bg")
    end

    stars.update = function(player)
        local function udpdate_for_collection(to_update, distance) 
            local to_remove = {}

            for _, star in ipairs(to_update) do
                if star.taken then
                    star.taken = star.taken + 1
                    if star.taken >= 8 * 3 then
                        table.insert(to_remove, star)
                    end
                elseif player.distance_to(star.x + 8, star.y + 8) < distance then
                    star.taken = 1
                    stars.on_star_picked(star)
                end
            end

            for _, star in ipairs(to_remove) do
                for i, s in ipairs(to_update) do
                    if s == star then
                        table.remove(to_update, i)
                        break
                    end
                end
            end
        end 

        udpdate_for_collection(stars.big, 24)
        udpdate_for_collection(stars.smol, 16)
    end

    return stars
end