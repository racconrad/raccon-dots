-- Windows opened on a workspace where raccon-canvas switched the canvas off stay tiled.
local state = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/raccon-canvas-off"

hl.on("window.open", function(w)
    local f = io.open(state)
    if not f then return end
    local off = f:read("*a")
    f:close()
    for id in off:gmatch("%d+") do
        if tonumber(id) == w.workspace.id then
            hl.dispatch(hl.dsp.window.float({ action = "disable", window = "address:" .. w.address }))
        end
    end
end)
