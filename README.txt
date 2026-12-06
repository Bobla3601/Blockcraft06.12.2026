BlockCraft — офлайн-версия

1. ОДИН РАЗ при включённом интернете: на Windows дважды щёлкните download.bat (Python не нужен),
   или запустите: python download.py
   (скачает three.js, шрифты и звуки в папки lib/, fonts/, sounds/)
   Если Python нет — скачайте вручную:
     https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js  ->  lib/three.min.js
   Без шрифтов и звуков игра тоже работает, но three.js обязателен.

2. После этого интернет не нужен:
   - ПК: откройте index.html в браузере (двойной клик).
   - Android, просто: скопируйте папку на телефон и откройте index.html в Chrome.
   - Android как приложение: выложите папку на любой HTTPS-хостинг (GitHub Pages, Netlify),
     откройте в Chrome -> меню -> «Добавить на главный экран». Первый запуск онлайн,
     дальше всё работает без сети (service worker кеширует файлы).
   - APK: положите содержимое в www/ проекта Capacitor (см. инструкцию выше в чате).
