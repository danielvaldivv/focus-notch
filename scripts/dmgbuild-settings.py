# dmgbuild settings for FocusNotch installer DMG
import os

application = defines.get('app', 'build/export/FocusNotch.app')
appname = os.path.basename(application)

# Volume
format = defines.get('format', 'UDBZ')
size = None

# Files to include
files = [application]
symlinks = {'Applications': '/Applications'}

# Icon layout
icon_locations = {
    appname:        (140, 170),
    'Applications': (420, 170),
}

# Window appearance
background = 'scripts/dmg-background.png'
show_status_bar = False
show_tab_view = False
show_toolbar = False
show_pathbar = False
show_sidebar = False
window_rect = ((200, 120), (560, 340))
default_view = 'icon-view'
show_icon_preview = False
icon_size = 128
text_size = 12
