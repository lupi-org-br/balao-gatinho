require "sprites"
require "palette"
require "player"
require "map"
require "consts"
require "parts"
require "cols"
require "cloud"
require "state"
require "stars"
require "director"
require "boss"
require "hud"

DEBUG = false

local particles = MakeParticles()
local director = MakeDirector()

local function on_player_reset(player)
    director.on_player_reset(player)
end 

local sx, sy = director.get_game_start()
local player = MakePlayer(sx, sy, on_player_reset)
local frame = 0

function update(new_frame)
    for i = 1, #Palette do
        local color = Palette[i]
        ui.palset(i - 1, color)
    end

    math.randomseed(new_frame)
    frame = frame + 1
    if frame < 120 then  sfx.volume(frame / 120) end 

    if ui.btn(BTN_Q, 0) and ui.btnp(BTN_E, 0) then
        DEBUG = not DEBUG
    end

    ui.cls(COLORS.LIGHT_BLUE)
    ui.clip(0, 0, 480, 270)
    ui.camera()
    
    if DEBUG == false then 
        DrawClouds(frame)
    end
    
    director.run(frame, player, particles)

    if DEBUG then
        local used_mem = string.format("%0.2f kb", ui.stat(0)/1024) 
        ui.print(used_mem, 0, 0, 7)
    end

    if frame < 100 then 
        local pace = 2
        ui.fillp(
            (frame > 1 * pace) and 0 or 0b11111111,
            (frame > 2 * pace) and 0 or 0b11111111,
            (frame > 3 * pace) and 0 or 0b11111111,
            (frame > 4 * pace) and 0 or 0b11111111,
            (frame > 5 * pace) and 0 or 0b11111111,
            (frame > 6 * pace) and 0 or 0b11111111,
            (frame > 7 * pace) and 0 or 0b11111111,
            (frame > 8 * pace) and 0 or 0b11111111
        )

        ui.rectfill(0, 0, 480, 270, 0)
        ui.fillp()
    end

    -- ops, fix later??
    ui.camera()
    ui.fillp()
    ui.line(479, 0, 479, 270, 1)
end
