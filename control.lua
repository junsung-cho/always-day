local setting_name = "always-day"

local function apply_setting()
    game.surfaces[1].always_day = settings.global[setting_name].value
end

script.on_init(apply_setting)
script.on_configuration_changed(apply_setting)

script.on_event(
    defines.events.on_player_created,
    function()
        -- Freeplay moves the clock to dawn while creating the first player.
        -- Reapply after the scenario handler so a new game starts at noon.
        if settings.global[setting_name].value then
            game.surfaces[1].always_day = true
        end
    end
)

script.on_event(
    defines.events.on_runtime_mod_setting_changed,
    function(event)
        if event.setting == setting_name then
            apply_setting()
        end
    end
)
