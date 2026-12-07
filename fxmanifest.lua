fx_version 'cerulean'
game 'gta5'

name 'mnr_discordapi'
description 'Discord data cache (username, displayName, avatar) of connected players'
author 'IlMelons & Rico'
version '1.0.0'
repository 'https://github.com/Monarch-Devs/mnr_discordapi'
checker 'https://raw.githubusercontent.com/Monarch-Devs/mnr_discordapi/refs/heads/main/version.json'

server_only 'yes'

server_scripts {
    '@ox_lib/init.lua',
    'server/*.lua',
}