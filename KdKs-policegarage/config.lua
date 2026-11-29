Config = {}

-- KdKs: combined Police + EMS fleet garage. Each category below has a `job`; only players with
-- that ESX job (KdKs-jobs clock-in sets `police`; EMS = `ambulance`) see and can take those vehicles.
Config.Jobs = {
    police    = { label = 'Police', platePrefix = 'LSPD' }, -- plate = LSPD + 3 digits, e.g. LSPD042
    ambulance = { label = 'EMS',    platePrefix = 'EMS' },  -- plate = EMS + 3 digits, e.g. EMS042
}
Config.SpawnCooldown = 10       -- seconds between spawns per officer
Config.MaxActivePerPlayer = 2   -- fleet vehicles one officer may have out at once
Config.WarpIntoVehicle = true   -- put the officer in the driver seat after spawning
Config.InteractDistance = 2.5   -- ox_target distance to the ped
Config.ServerMaxDistance = 8.0  -- server check: officer <-> garage ped when spawning
Config.StoreRadius = 45.0       -- a vehicle can be stored when it is within this radius of a garage ped
Config.SpotClearRadius = 3.0    -- a spawn spot is "free" when no vehicle is within this radius
Config.StoreKey = { control = 182, label = 'L' } -- in-vehicle "store" key inside a garage (182 = L; G is jg-hud engine)

Config.PedModel = 's_m_y_cop_01'
Config.PedScenario = 'WORLD_HUMAN_CLIPBOARD'
Config.Blip = { enabled = true, sprite = 357, colour = 38, scale = 0.7 }

-- Who can place / edit garages in-game (ESX groups). Commands (stand where you want it):
--   /fleetgarage create <id> [label]   ped here (your position + heading)
--   /fleetgarage spot <id>             add a spawn spot here (sit in a car to use the car's position)
--   /fleetgarage clearspots <id>       remove all spawn spots of that garage
--   /fleetgarage move <id>             move the ped of that garage here
--   /fleetgarage delete <id>           delete the garage
--   /fleetgarage list                  list all garages
-- Garages are saved in data/garages.json (created from Config.Garages on the first start).
Config.AdminGroups = { admin = true, superadmin = true, god = true }

-- Default garages (only used to create data/garages.json the first time). Every garage shows ALL
-- police + EMS vehicles; each player only sees the ones of their own job.
Config.Garages = {
    {
        id = 'mrpd',
        label = 'Mission Row PD & EMS',
        ped = vector4(436.7499, -1011.2455, 28.6112, 189.0815),
        spots = {
            vector4(435.2093, -1025.2229, 28.8440, 13.6485),
            vector4(438.7935, -1024.5542, 28.7520, 337.9608),
            vector4(442.3893, -1024.3750, 28.6888, 17.7442),
            vector4(445.8667, -1024.1432, 28.6296, 9.6127),
            vector4(449.2832, -1023.7567, 28.5611, 6.7595),
            vector4(462.3152, -1019.7633, 28.1036, 92.7640),
            vector4(461.5651, -1014.8748, 28.0739, 97.0122),
        },
    },
}

-- type = 'automobile' (default) or 'bike'. grade = minimum police grade (default 0).
-- Models that are not streamed on the server are hidden automatically.
Config.Categories = {
    {
        job = 'police',
        label = 'LSPD Standard (esx_policejob)',
        vehicles = {
            { model = 'police',   label = 'Police Car 1' },
            { model = 'police2',  label = 'Police Car 2' },
            { model = 'police3',  label = 'Police Car 3' },
            { model = 'police4',  label = 'Police Car 4' },
            { model = 'policeb',  label = 'Police Car 5 (Bike)', type = 'bike' },
            { model = 'policet',  label = 'Police Car 6 (Transporter)' },
            { model = 'sheriff',  label = 'Sheriff Car 1' },
            { model = 'sheriff2', label = 'Sheriff Car 2' },
        },
    },
    {
        job = 'police',
        label = 'Patrol',
        vehicles = {
            { model = 'gbpolstanier',     label = 'Stanier Patrol' },
            { model = 'gbpoladmiral',     label = 'Admiral Patrol' },
            { model = 'gbpolbisonhf',     label = 'Bison HF Patrol' },
            { model = 'gbpolbisonstx',    label = 'Bison STX Patrol' },
            { model = 'gbpoldomgsx',      label = 'Dominator GSX Patrol' },
            { model = 'gbpolgresley',     label = 'Gresley Patrol' },
            { model = 'gbpolstarlight',   label = 'Starlight Patrol' },
            { model = 'gbpolsultanrsx',   label = 'Sultan RSX Patrol' },
            { model = 'gbpolscoutgsx',    label = 'Scout GSX Patrol' },
            { model = 'gbpolsolace',      label = 'Solace Patrol' },
            { model = 'gbpoltahomagt',    label = 'Tahoma GT Patrol' },
            { model = 'gbpolimpaler',     label = 'Impaler Patrol' },
            { model = 'gbpolmojave',      label = 'Mojave Patrol' },
            { model = 'gbpolechelon',     label = 'Echelon Patrol' },
            { model = 'gbpoleon',         label = 'Eon Patrol' },
            { model = 'gbpolhedra',       label = 'Hedra Patrol' },
            { model = 'gbpolclubxr',      label = 'Club XR Patrol' },
            { model = 'gbpolsentinelgts', label = 'Sentinel GTS Patrol' },
            { model = 'gbpolsteedvan',    label = 'Steed Van' },
        },
    },
    {
        job = 'police',
        label = 'Interceptors',
        vehicles = {
            { model = 'gbpolcomets2r',   label = 'Comet S2R Interceptor' },
            { model = 'gbpolcometcl',    label = 'Comet CL Interceptor' },
            { model = 'gbpolargento7f',  label = 'Argento 7F Interceptor' },
            { model = 'gbpoltr3s',       label = 'TR3S Interceptor' },
            { model = 'gbpolprospero',   label = 'Prospero Interceptor' },
            { model = 'gbpolbanshees',   label = 'Banshee S Interceptor' },
            { model = 'gbpolturismogt',  label = 'Turismo GT Interceptor' },
        },
    },
    {
        job = 'police',
        label = 'Copcars Pack',
        vehicles = {
            { model = 'polalamo',      label = 'Alamo' },
            { model = 'polbuffalo',    label = 'Buffalo' },
            { model = 'polchallenger', label = 'Challenger' },
            { model = 'polcomet',      label = 'Comet' },
            { model = 'polcoquette',   label = 'Coquette' },
            { model = 'poldominator',  label = 'Dominator' },
            { model = 'poldurango',    label = 'Durango' },
            { model = 'poljester',     label = 'Jester' },
            { model = 'polmache',      label = 'Mach-E' },
            { model = 'polmustang',    label = 'Mustang' },
            { model = 'polmustang24',  label = 'Mustang 2024' },
            { model = 'polomnis',      label = 'Omnis' },
            { model = 'polscout',      label = 'Scout' },
            { model = 'polseminole',   label = 'Seminole' },
            { model = 'polsilverado',  label = 'Silverado' },
            { model = 'poltahoe',      label = 'Tahoe' },
            { model = 'poltahoe21',    label = 'Tahoe 2021' },
            { model = 'poltaurus',     label = 'Taurus' },
            { model = 'polvette',      label = 'Corvette' },
            { model = 'polvictoria',   label = 'Crown Victoria' },
            { model = 'polvstr',       label = 'VSTR' },
        },
    },
    {
        job = 'police',
        label = 'Motorcycles',
        vehicles = {
            { model = 'polbike',    label = 'Police Bike 1', type = 'bike' },
            { model = 'polbike2',   label = 'Police Bike 2', type = 'bike' },
            { model = 'polbike3',   label = 'Police Bike 3', type = 'bike' },
            { model = 'polshinobi', label = 'Shinobi',       type = 'bike' },
        },
    },
    {
        job = 'police',
        label = 'SWAT / Special',
        vehicles = {
            { model = 'gbpolesperta',    label = 'Esperta SWAT' },
            { model = 'gbpolterrorizer', label = 'Terrorizer SWAT' },
            { model = 'swatvanr2',       label = 'SWAT Van' },
            { model = 'gl_m3adro',       label = 'M3 (Emergency)' },
            { model = 'ksuperb',         label = 'Skoda Superb (Unmarked)' },
            { model = 'poleodbot',       label = 'EOD Robot' },
        },
    },
    -- ===== EMS (job: ambulance) =====
    {
        job = 'ambulance',
        label = 'EMS Ambulances',
        vehicles = {
            { model = 'ambulance',     label = 'Ambulance' },
            { model = 'gbemsbisonstx', label = 'Bison STX EMS' },
            { model = 'gbemsesperta',  label = 'Esperta EMS' },
            { model = 'gbemssteed',    label = 'Steed EMS Van' },
            { model = '22trans',       label = 'EMS Transport' },
        },
    },
    {
        job = 'ambulance',
        label = 'EMS Response',
        vehicles = {
            { model = 'iwagenlf',     label = 'Iwagen Response' },
            { model = 'swifthp',      label = 'Swift EMS' },
            { model = 'tailgater2hp', label = 'Tailgater EMS' },
            { model = 'r1250hp',      label = 'EMS Motorcycle', type = 'bike' },
        },
    },
    {
        job = 'ambulance',
        label = 'Fire',
        vehicles = {
            { model = 'firetruk',      label = 'Fire Truck' },
            { model = 'gbfirevoyager', label = 'Voyager Fire' },
        },
    },
}
-- Not listed on purpose: polheli (helicopter, needs a helipad).
