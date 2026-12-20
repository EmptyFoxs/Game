'use strict';
// Static mirror for browsers without access to GitHub Releases.
for (const link of document.querySelectorAll('a[data-apk]')) {
  const update = text => { link.lastChild.textContent = text; };
  const status = document.getElementById('apk-status') || document.getElementById('msg');
  link.addEventListener('click', async event => {
    if (link.download || event.ctrlKey || event.metaKey || event.shiftKey) return;
    event.preventDefault();
    if (link.ariaBusy === 'true') return;
    link.ariaBusy = 'true';
    try {
      if (!globalThis.crypto?.subtle) throw Error('Для проверки файла нужен HTTPS.');
      status.textContent = 'Не закрывай страницу. После загрузки проверим файл.';
      update('Загрузка 0%');
      const data = await downloadParts(new URL('android',link.href).href,107732132,
        'b8cc321f1201d23caf4ee12c9d6d466cc2eb41216b9a7f11f7b20d02fceb7442',
        v => update(v === 1 ? 'Проверка…' : Math.floor(v*100)+'%'));
      link.href = URL.createObjectURL(new Blob([data], {type:'application/vnd.android.package-archive'}));
      link.download = 'Echo-Drumir-0.10.apk';
      update('Сохранить APK');
      status.textContent = 'Файл проверен. Если загрузка не началась, нажми «Сохранить APK».';
      link.click();
    } catch (error) {
      console.error(error);
      update('Повторить');
      status.textContent = 'Не удалось скачать и проверить APK. Проверь подключение и повтори в Chrome.';
    } finally { link.ariaBusy = 'false'; }
  });
}
