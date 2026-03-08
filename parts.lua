function MakeParticles() 
    local manager = {
        particles = {}
    }

    manager.add_particle = function (x, y, ax , ay, size) 
        local size = size or 1
        local particle = {
            x = x, y = y, life = 30,
            acel_x = ax + ((math.random()) * size) - (size/2),
            acel_y = ay + ((math.random()) * size) - (size/2) - 2,
            size = size
        }
        table.insert(manager.particles, particle)

        -- keep the number of particles reasonable
        if #manager.particles > 10 then
            table.remove(manager.particles, 1)
        end
    end 

    manager.update_particles = function()
        local particles = manager.particles

        -- update positions
        for i = #particles, 1, -1 do
            local particle = particles[i]

            particle.x = particle.x + particle.acel_x
            particle.y = particle.y + particle.acel_y
            particle.acel_y = particle.acel_y + 0.14
            particle.life = particle.life - 1

            if particle.life <= 0 then
                table.remove(particles, i)
            end
        end

        if #particles == 0 then
            return
        end

        ui.fillp(
            0b10101010,
            0b01010101,
            0b10101010,
            0b01010101,
            0b10101010,
            0b01010101,
            0b10101010,
            0b01010101
        )
    
        -- draw remaining particles
        for i, particle in ipairs(particles) do
            local rad = math.max(1, particle.life / 10)
            ui.circfill(particle.x, particle.y, rad * particle.size , 3)
        end
    end

    return manager
end