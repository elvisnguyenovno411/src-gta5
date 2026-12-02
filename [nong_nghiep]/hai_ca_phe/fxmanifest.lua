fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'hai_ca_phe'
description 'Hái cà phê ở vườn bên trái xưởng rượu'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'bushes.lua',
}

client_script 'client.lua'
server_script 'server.lua'

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
}
