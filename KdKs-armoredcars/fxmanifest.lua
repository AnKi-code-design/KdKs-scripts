fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'KdKs-armoredcars'
author 'KdKs'
description 'Auto max armour (mod 16) for armoured models (schlagenstr, gstevmr1) + saves it to the owned vehicle'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_script 'client.lua'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
}

dependencies {
    'ox_lib',
    'oxmysql',
}
