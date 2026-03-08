local clouds = {
    {
        x = 90,
        y = 95 + 50,
        width = 30,
        height = 50,
        speed = 0.1
    },
    {
        x = 70,
        y = 95 + 25,
        width = 30,
        height = 50,
        speed = 0.1
    },
    {
        x = 140,
        y = 95 + 75,
        width = 160,
        height = 50,
        speed = 0.1
    },

    {
        x = 140,
        y = -2,
        width = 160,
        height = 50,
        speed = 0.1
    },
    {
        x = 140,
        y = 35,
        width = 260,
        height = 50,
        speed = 0.1
    },    
    {
        x = 450,
        y = 130,
        width = 30,
        height = 50,
        speed = 0.1
    },
    {
        x = 440,
        y = 95 + 75,
        width = 60,
        height = 50,
        speed = 0.1
    }
}

function DrawClouds(frame)

    ui.circfill(400, 50, 20, COLORS.MOON)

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

    for _, cloud in ipairs(clouds) do
        local radius = cloud.height / 2
        local half_width = cloud.width / 2

        local d = math.sin(frame / 64) * 12

        ui.circfill(d + cloud.x - half_width, cloud.y, radius, COLORS.CLOUDS)
        ui.circfill(d + cloud.x + half_width, cloud.y, radius, COLORS.CLOUDS)
        ui.rectfill(d + cloud.x - half_width, cloud.y - radius, d +  cloud.x + half_width, cloud.y + radius, COLORS.CLOUDS)
    end

    ui.fillp()
end
