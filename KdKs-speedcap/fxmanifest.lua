fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'KdKs-speedcap'
author 'KdKs'
description 'Caps every land vehicle (vanilla, addon, police, EMS) at 280 km/h without touching handling'
version '1.0.0'

shared_script '@ox_lib/init.lua'
shared_script 'config.lua'
client_script 'client.lua'

dependency 'ox_lib'
