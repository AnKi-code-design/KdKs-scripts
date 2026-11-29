fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'KdKs-hudinfo'
author 'KdKs'
description 'HUD widget next to the jg-hud stamina circle: current weapon + ammo and the zone you are in'
version '1.0.0'

shared_script '@ox_lib/init.lua'
shared_script 'config.lua'
client_script 'client.lua'

ui_page 'html/index.html'
files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
}

dependencies {
    'ox_lib',
    'ox_inventory',
}
