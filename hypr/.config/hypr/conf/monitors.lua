local profiles = {}
for _, profile in ipairs(require("conf/monitor-profiles")) do
    profiles[profile.output] = profile
    hl.monitor(profile)
end

local last_dp_active

local function apply_laptop_policy(force)
    local dp = hl.get_monitor("DP-1")
    local dp_active = dp ~= nil and dp.enabled
    if not force and dp_active == last_dp_active then
        return
    end
    last_dp_active = dp_active

    if dp_active then
        hl.monitor({ output = "eDP-1", disabled = true })
    else
        hl.monitor(profiles["eDP-1"])
    end
end

-- Monitor removal events can precede the final output state. Check on the
-- next timer tick, and only react to DP-1 transitions so manual toggles work.
local function schedule_policy(force)
    hl.timer(function()
        apply_laptop_policy(force)
    end, { timeout = 100, type = "oneshot" })
end

hl.on("monitor.added", function() schedule_policy(false) end)
hl.on("monitor.removed", function() schedule_policy(false) end)
hl.on("hyprland.start", function() schedule_policy(true) end)
hl.on("config.reloaded", function() apply_laptop_policy(true) end)

return { apply_laptop_policy = apply_laptop_policy }
