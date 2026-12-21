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
      const data = await downloadParts(new URL('android',link.href).href,108683258,
        'd6453434f3ed5f521ebb3d31bddd265acbd27610f57e433d5c873b87f570927a',
        v => update(v === 1 ? 'Проверка…' : Math.floor(v*100)+'%'));
      link.href = URL.createObjectURL(new Blob([data], {type:'application/vnd.android.package-archive'}));
      link.download = 'Echo-Drumir-0.13.0.apk';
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
