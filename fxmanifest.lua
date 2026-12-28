fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'DELIB_Notifications'
author 'DeliberationRoom'
description 'DELIB Notifications — Standalone toast stack and history drawer for FiveM'
version '1.0.0'

ui_page 'html/index.html'

shared_scripts {
    'config.lua',
    'shared/constants.lua',
    'shared/normalize.lua',
    'shared/filter.lua',
    'shared/feed.lua',
    'shared/icons.lua',
    'shared/store.lua',
    'shared/history.lua',
}

client_scripts {
    'client/nui.lua',
    'client/core_hooks.lua',
    'client/exports.lua',
    'client/main.lua',
}

server_scripts {
    'server/core.lua',
    'server/exports.lua',
    'server/main.lua',
}

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
}
