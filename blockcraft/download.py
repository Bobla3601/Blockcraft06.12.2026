#!/usr/bin/env python3
"""Запустите ОДИН РАЗ при включённом интернете: python download.py
Скачивает three.js, шрифты и звуки в папки lib/, fonts/, sounds/."""
import os, re, sys, urllib.request
os.chdir(os.path.dirname(os.path.abspath(__file__)))
UA = {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120 Safari/537.36'}
def get(url):
    return urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=30).read()
def save(url, path):
    if os.path.exists(path) and os.path.getsize(path) > 0:
        return True
    try:
        data = get(url); os.makedirs(os.path.dirname(path), exist_ok=True)
        open(path, 'wb').write(data); print('OK  ', path); return True
    except Exception as e:
        print('FAIL', path, '-', e); return False

# 1. three.js (обязательно)
ok = save('https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js', 'lib/three.min.js')

# 2. Шрифты
try:
    css = get('https://fonts.googleapis.com/css2?family=Press+Start+2P&family=VT323&display=swap').decode()
    def rep(m):
        url = m.group(1); name = re.sub(r'[^A-Za-z0-9._-]', '_', url.split('/')[-1])
        if not name.endswith('.woff2'): name += '.woff2'
        save(url, 'fonts/' + name); return 'url(' + name + ')'
    open('fonts/fonts.css', 'w', encoding='utf-8').write(re.sub(r'url\((https://[^)]+)\)', rep, css))
    print('OK   fonts/fonts.css')
except Exception as e:
    print('FAIL шрифты -', e)

# 3. Звуки (необязательно)
def nv(b, n): return [b] + [f'{b}.{i+1}' for i in range(n)]
names = (nv('default_hard_footstep',3)+nv('default_grass_footstep',3)+nv('default_dirt_footstep',2)+nv('default_sand_footstep',2)
 +nv('default_gravel_footstep',4)+nv('default_snow_footstep',2)+nv('default_wood_footstep',2)+['default_glass_footstep']
 +['default_dig_cracky','default_dig_choppy']+nv('default_dig_crumbly',2)+['default_dig_snappy']+nv('default_dug_node',2)
 +nv('default_place_node',3)+nv('default_place_node_hard',2)+nv('default_break_glass',3)+['default_tool_breaks','player_damage'])
base = 'https://cdn.jsdelivr.net/gh/minetest/minetest_game@master/mods/default/sounds/'
for n in names:
    save(base + n + '.ogg', 'sounds/' + n + '.ogg')
print('\nГотово.' if ok else '\nНЕ скачался three.js — без него игра офлайн не заработает.')
