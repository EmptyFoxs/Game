// Godot starts the game itself. Keep a useful route to Android if this browser cannot run it.
(() => {
  document.documentElement.lang = 'ru';
  const status = document.getElementById('status');
  const notice = document.getElementById('status-notice');
  if (!status || !notice) return;
  const update = () => {
    if (!notice.textContent.trim() || notice.style.display === 'none') return;
    watch.disconnect();
    const needs3D = /webgl/i.test(notice.textContent);
    const panel = document.createElement('main');
    panel.setAttribute('role', 'alert');
    panel.innerHTML = `
      <style>
        body { background: #0b1521; overflow: auto; touch-action: auto }
        #canvas { display: none }
        main { min-height:100vh; min-height:100dvh; display:grid; place-items:center; box-sizing:border-box;
          padding:24px; background:linear-gradient(#060c17a3,#060c17de),url('bridge.png') center/cover; font:17px/1.5 system-ui,sans-serif }
        section { width:min(100%,490px); box-sizing:border-box; padding:clamp(18px,5vw,36px); border-radius:18px;
          background:#0a1624f5; border:1px solid #bc955c; box-shadow:0 18px 70px #0009 }
        small { color:#e7be7c; letter-spacing:2px; font-size:13px }
        h1 { font: bold clamp(26px,6vw,38px)/1.1 Georgia,serif; color:#ffeac0; margin:12px 0 20px }
        p { color:#e1ecf6; margin:0 0 24px }
        nav { display:flex; flex-wrap:wrap; gap:12px }
        a { display:block; padding:12px 17px; border-radius:9px; color:#121a26; background:#f4cd89; text-decoration:none; font-weight:700 }
        a+a { color:#acedf2; background:#143844 }
      </style>
      <section>
        <small>EMPTYFOXS</small>
        <h1>Эхо павшего мира</h1>
        <p>${needs3D ? 'В этом браузере недоступен WebGL 2. Для игры в 3D открой страницу в браузере с поддержкой WebGL 2 или установи приложение на Android.' : 'Игра не загрузилась. Проверь подключение и обнови страницу. На Android можно установить приложение и играть без браузера.'}</p>
        <nav><a href="https://github.com/EmptyFoxs/Game/releases/download/echo-apk/Echo.apk">Скачать APK</a>
        <a href="../">Все игры</a></nav>
      </section>`;
    status.replaceWith(panel);
  };
  const watch = new MutationObserver(update);
  watch.observe(notice, { childList: true, attributes: true });
  update();
})();
