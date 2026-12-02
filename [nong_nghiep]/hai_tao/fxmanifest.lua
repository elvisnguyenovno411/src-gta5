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

client_scripts {
    'client.lua',
    'bang_ten.lua',
}
server_script 'server.lua'

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/scene.js',
    'web/app.js',
    'web/apple_photo.png',
    'images/bang_ten.png',
}

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
}
