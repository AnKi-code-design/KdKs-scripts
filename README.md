# KdKs scripts

Standalone FiveM resources written for the KdKs server (ESX Legacy + ox_lib).

| Resource | What it does | Needs |
|---|---|---|
| `KdKs-armoredcars` | Applies max armour (mod 16) to configured armoured models when driven and saves it to `owned_vehicles`. | es_extended, ox_lib, oxmysql |
| `KdKs-hudinfo` | Small HUD widget: current weapon, ammo (clip/reserve) and zone name. | ox_inventory |
| `KdKs-policegarage` | Job-locked PD/EMS fleet garages with a ped, Alt (ox_target) menu, spawn spots and store zone. Admins place garages in-game with `/fleetgarage`. | es_extended, ox_lib, ox_target |
| `KdKs-speedcap` | Caps every vehicle at a configurable top speed (default 280 km/h), skipping planes and helicopters. | — |
| `KdKs-playerids` | Press F11 to show server IDs (and jobs) above nearby players for a few seconds. | es_extended |

## Install

1. Copy the resource folder into your `resources` directory.
2. Add `ensure <resource-name>` to `server.cfg` after its dependencies.
3. Adjust `config.lua`.
