Config = {}

Config.ToggleKey = 'F11'
Config.DisplayDuration = 7000
Config.MaxDistance = 20.0

Config.VehicleSeatMap = {
    [-1] = 'seat_dside_f',
    [0] = 'seat_pside_f',
    [1] = 'seat_dside_r',
    [2] = 'seat_pside_r',
    [3] = 'seat_dside_r2',
    [4] = 'seat_pside_r2',
    [5] = 'seat_dside_m',
}

Config.Job_Display = {
    Y = {
        [1] = { y = 1.275 },
        [2] = { y = 1.245 },
    },
    Template = {
        police = { text = '~b~LSPD~w~: ' },
        ambulance = { text = '~r~EMS~w~: ' },
    },
    Order = {
        [1] = 'police',
        [2] = 'ambulance',
    },
}

Config.ServerName = '' -- KdKs: "Frantic RolePlay" removed from the F11 overlay

-- Staff system (ESX groups replace the old Discord role IDs)
Config.StaffGroups = { 'mod', 'moderator', 'admin', 'superadmin', 'dev', 'owner' }
Config.StaffCommand = 'staffmode'   -- staff toggles the eagle icon above their head
Config.StaffEmoji = '🦅'

-- Broadcast "ID x left - reason" to nearby players (skipped when sz-combat is running)
Config.BroadcastPlayerLeft = true
Config.PlayerLeftRadius = 60.0

Config.Jobs = { 'police', 'ambulance' }   -- jobs counted in the job counter (keep in sync with Job_Display.Order)
Config.PoliceJobs = { 'police', 'sheriff' } -- jobs merged into the "police" counter
