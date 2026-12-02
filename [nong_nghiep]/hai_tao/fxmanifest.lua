fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'hai_tao'
description 'Hái táo: kéo táo trên cây vào rổ'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_script 'client.lua'
server_script 'server.lua'

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/tree.js',
    'web/app.js',
}

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
}
