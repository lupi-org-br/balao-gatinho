
COL_AXIS_X = 1
COL_AXIS_Y = 2
COL_D = 3


COLORS = {
    WHITE = 61,
    LIGHT_BLUE = 18,
    DARK_BLUE = 13,
    CLOUDS = 49,
    MOON = 3,
    MOON_SHADOW = 5,
    CLOCK_TEXT = 49,
    CLOCK_SHADOW = 13
}

COL_NORMALS = {
    [COL_AXIS_X] = {
        left = {x = 1, y = 0},     -- Right-facing normal
        right = {x = -1, y = 0}    -- Left-facing normal
    },
    [COL_AXIS_Y] = {
        top = {x = 0, y = 1},      -- Down-facing normal
        bottom = {x = 0, y = -1}   -- Up-facing normal
    },
    [COL_D] = {
        bottom_left = {x = 1, y = -1},   -- Top-right direction
        top_right = {x = -1, y = 1},     -- Bottom-left direction
        bottom_right = {x = -1, y = -1}, -- Top-left direction
        top_left = {x = 1, y = 1}        -- Bottom-right direction
    }
}

POI = {
    collide = 1,
    spike_vertical = 2,
    boss = 3,
    big_star = 9,
    smol_star = 11,
    collide_top_left_diagonal = 15,
    collide_top_right_diagonal = 14,
    collide_bottom_left_diagonal = 8,
    collide_bottom_right_diagonal = 7,
    start = 0
}

SPECIAL_STARS = {
    {x = 291, y = 159},
    {x = 321, y = 163},
    {x = 306, y = 166},
    {x = 310, y = 195},
    {x = 335, y = 183}
}