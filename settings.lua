local function bool_setting(name, default_value, order)
    return {
        type = "bool-setting",
        name = name,
        setting_type = "runtime-global",
        default_value = default_value,
        order = order
    }
end

data:extend(
    {
        bool_setting("always-day", true, "a[master]"),
        bool_setting("always-day-nauvis", true, "b[planet]-a[nauvis]"),
        bool_setting("always-day-vulcanus", true, "b[planet]-b[vulcanus]"),
        bool_setting("always-day-gleba", true, "b[planet]-c[gleba]"),
        bool_setting("always-day-fulgora", false, "b[planet]-d[fulgora]"),
        bool_setting("always-day-aquilo", true, "b[planet]-e[aquilo]"),
        bool_setting("always-day-other-planets", true, "b[planet]-f[other]")
    }
)
