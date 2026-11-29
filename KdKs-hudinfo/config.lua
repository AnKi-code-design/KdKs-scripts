Config = {}

-- Position on screen, in % of screen HEIGHT (vh) so it scales with every resolution.
-- Default: just right of the jg-hud stamina circle (bottom-left status circles).
Config.Position = { left = 29.0, bottom = 0.8 }

-- Size multiplier for the whole widget (1.0 = like the reference image)
Config.Scale = 1.0

-- How often things are checked (ms)
Config.WeaponInterval = 150   -- while a weapon is out (ammo in clip)
Config.ZoneInterval = 1000    -- zone name

-- Show the weapon line also for melee weapons (no ammo shown for those)
Config.ShowMelee = true

-- Optional custom zone names: [GetNameOfZone code] = 'Name'. Anything not listed uses GTA's own name.
Config.ZoneNames = {
    -- ISHEIST = 'Cayo Perico',
}
