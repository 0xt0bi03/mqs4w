
hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 8,

        border_size = 2,

        col = {
            active_border   = { 
                colors = {
                    "#b8bb26", 
                    "#98971a"
                }, 
                angle = 45 
            },
            inactive_border = "#b8bb26",
        }
    },

    decoration = {
        rounding       = 0,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },
        blur = {
            enabled = true,

            -- Blur strength
            size = 6,
            passes = 3,

            -- Rendering optimizations
            new_optimizations = true,
            ignore_opacity = true,
            xray = false,

            -- Visual tuning
            noise = 0.02,
            contrast = 0.90,
            brightness = 0.80,

            -- Color enhancement
            vibrancy = 0.20,
            vibrancy_darkness = 0.35,

            -- Additional effects
            special = false,
            popups = true,

            -- Blur algorithm
            variant = "kawase",
        }
    },


})