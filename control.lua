local master_setting_name = "always-day"
local other_planets_setting_name = "always-day-other-planets"

local planet_setting_names = {
    nauvis = "always-day-nauvis",
    vulcanus = "always-day-vulcanus",
    gleba = "always-day-gleba",
    fulgora = "always-day-fulgora",
    aquilo = "always-day-aquilo"
}

local managed_setting_names = {
    [master_setting_name] = true,
    [other_planets_setting_name] = true
}

for _, setting_name in pairs(planet_setting_names) do
    managed_setting_names[setting_name] = true
end

local function ensure_surface_states()
    storage.surface_states = storage.surface_states or {}
    return storage.surface_states
end

local function planet_setting_name(surface)
    if not surface or not surface.valid or not surface.planet then
        return nil
    end

    return planet_setting_names[surface.planet.name] or other_planets_setting_name
end

local function should_enable(surface)
    local setting_name = planet_setting_name(surface)
    return setting_name
        and settings.global[master_setting_name].value
        and settings.global[setting_name].value
end

local function stored_surface_state(surface)
    return ensure_surface_states()[surface.index]
end

local function enable_surface(surface)
    local surface_states = ensure_surface_states()
    local state = stored_surface_state(surface)

    if not state then
        -- An unmanaged permanent-day surface belongs to the scenario or another mod.
        if surface.always_day then
            return
        end

        surface_states[surface.index] = {
            daytime = surface.daytime,
            freeze_daytime = surface.freeze_daytime
        }
    end

    surface.always_day = true
end

local function restore_surface(surface)
    local surface_states = ensure_surface_states()
    local state = stored_surface_state(surface)

    if not state then
        return
    end

    surface_states[surface.index] = nil

    -- Respect another mod if it changed the surface after Always Day did.
    if surface.always_day then
        surface.daytime = state.daytime
        surface.freeze_daytime = state.freeze_daytime
    end
end

local function reconcile_surface(surface)
    if not surface or not surface.valid then
        return
    end

    if should_enable(surface) then
        enable_surface(surface)
    else
        restore_surface(surface)
    end
end

local function reconcile_all_surfaces()
    local existing_surface_indexes = {}

    for _, surface in pairs(game.surfaces) do
        existing_surface_indexes[surface.index] = true
        reconcile_surface(surface)
    end

    for surface_index in pairs(ensure_surface_states()) do
        if not existing_surface_indexes[surface_index] then
            storage.surface_states[surface_index] = nil
        end
    end
end

local function adopt_legacy_nauvis_state(configuration_changed_data)
    if storage.surface_states then
        return
    end

    storage.surface_states = {}

    local mod_changes = configuration_changed_data and configuration_changed_data.mod_changes
    local mod_change = mod_changes and mod_changes[script.mod_name]

    if not mod_change or not mod_change.old_version or not settings.global[master_setting_name].value then
        return
    end

    local surface = game.surfaces[1]
    if surface then
        -- Versions through 2.1.3 only managed Nauvis and did not retain its original state.
        storage.surface_states[surface.index] = {
            daytime = surface.daytime,
            freeze_daytime = false
        }
    end
end

script.on_init(
    function()
        storage.surface_states = {}
        reconcile_all_surfaces()
    end
)

script.on_configuration_changed(
    function(event)
        adopt_legacy_nauvis_state(event)
        reconcile_all_surfaces()
    end
)

local function reconcile_player_surface(event)
    local player = game.get_player(event.player_index)
    if player then
        reconcile_surface(player.surface)
    end
end

script.on_event(defines.events.on_player_created, reconcile_player_surface)
script.on_event(defines.events.on_player_changed_surface, reconcile_player_surface)

script.on_event(
    defines.events.on_surface_created,
    function(event)
        reconcile_surface(game.get_surface(event.surface_index))
    end
)

script.on_event(
    defines.events.on_surface_deleted,
    function(event)
        if storage.surface_states then
            storage.surface_states[event.surface_index] = nil
        end
    end
)

script.on_event(
    defines.events.on_runtime_mod_setting_changed,
    function(event)
        if managed_setting_names[event.setting] then
            reconcile_all_surfaces()
        end
    end
)
