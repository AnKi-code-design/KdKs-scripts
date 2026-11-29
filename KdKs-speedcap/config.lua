Config = {}

-- Top speed limit for every vehicle a player drives (km/h). Faster vehicles are limited to this,
-- slower vehicles keep their own top speed. Acceleration / braking / handling are not changed.
Config.MaxSpeedKmh = 280.0

-- Vehicle classes that are NOT limited (GetVehicleClass): 15 = helicopters, 16 = planes.
-- Add 14 here to also skip boats.
Config.IgnoredClasses = {
    [15] = true,
    [16] = true,
}
