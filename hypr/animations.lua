hl.config({
        animations = {
        enabled = true,
    },
})


-- Custom bezier curves
hl.curve("b0", {
    type = "bezier",
    points = {
        {0, 1},
        {0, 1.05}
    }
})

hl.curve("b1", {
    type = "bezier",
    points = {
        {0, 1.1},
        {0, 1.05}
    }
})

-- Window animations
hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 4,
    bezier = "b1",
    style = "slide"
})

hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 4,
    bezier = "b0",
    style = "popin 88%"
})

hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 4,
    bezier = "b0",
    style = "slide"
})

