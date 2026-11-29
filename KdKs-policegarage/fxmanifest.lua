fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'KdKs-policegarage'
author 'KdKs'
description 'PD + EMS fleet garages with ped (ox_target): spawn / store job vehicles. Admins place garages in-game with /fleetgarage'
version '2.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    '@es_extended/imports.lua',
    'config.lua',
}

client_script 'client.lua'
server_script 'server.lua'

dependencies {
    'es_extended',
    'ox_lib',
    'ox_target',
    'qbx_vehiclekeys',
}
