function MakeMap(level, macro_x, macro_y)
    local mdx = macro_x * 30 * 16 -- mapa delta em x
    local mdy = macro_y * 17 * 16 -- mapa delta em y
    local map = require( "maps." .. level)
    local manager = {}

    local function findStartingPoint()
        for i, poi in pairs(map.POI.pois) do
            if poi == POI.start then
                local x = ((i - 1) % map.POI.lupi_metadata.width) // 1
                local y = ((i - 1) / map.POI.lupi_metadata.width) // 1
                return x * 16, y * 16
            end
        end

        return nil
    end 

    local function look_out_for_boss()
        for i, poi in pairs(map.POI.pois) do
            if poi == POI.boss then
                local x = ((i - 1) % map.POI.lupi_metadata.width) // 1
                local y = ((i - 1) / map.POI.lupi_metadata.width) // 1
                return MakeBoss(x * 16 + mdx, y * 16 + mdy, map)
            end
        end

        return nil
    end

    manager.update_for_player = function(player, particles)
        if manager.level_boss then 
            manager.level_boss.update(player, particles)
        end
    end

    manager.draw_bg = function(new_frame)
        if DEBUG == false then 
            ui.map(map.BG1, mdx, mdy)
            ui.map(map.BG2, mdx, mdy)
            
            if manager.level_boss then 
                manager.level_boss.draw()
            end
        else 
            ui.map(map.POI, mdx, mdy)
        end
    end 

    manager.draw_fg = function(new_frame)
        if DEBUG == false then 
            ui.map(map.FG1, mdx, mdy)
        end
    end

    manager.getSize = function()
        return map.POI.lupi_metadata.width, map.POI.lupi_metadata.height
    end

    manager.poiAt = function(x, y)
        local map_relative_x = x - mdx
        local map_relative_y = y - mdy
        local tx = map_relative_x // 16
        local ty = map_relative_y // 16
        
        local w, h = manager.getSize()
        if tx >= 0 and ty >= 0 and tx < w and ty < h then
            return map.POI.pois[ty * w + tx + 1]
        end
        return nil
    end 

    manager.on_player_reset = function()
        
    end

    manager.start_x , manager.start_y = findStartingPoint()
    manager.stars = MakeStars(map, macro_x, macro_y)
    manager.level_boss = look_out_for_boss()
    return manager
end  