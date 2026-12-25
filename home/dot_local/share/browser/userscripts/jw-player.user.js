// ==UserScript==
// @name         jw-player
// @description  Hide JW player overlays
// @version      0.1
// @match        *://*/play/index/*
// @icon         https://icons.duckduckgo.com/ip2/jwx.com.ico
// @run-at       document-start
// @grant        none
// ==/UserScript==

(() => {
  const css = `
    #pw #sfl,
    #pw #sfr,
    #pw #kbh,
    #pw #player-health { display: none !important; }
  `;

  const inject = () => {
    if (!document.getElementById('pw')) return false;
    const s = document.createElement('style');
    s.textContent = css;
    (document.head || document.documentElement).appendChild(s);
    return true;
  };

  if (inject()) return;
  const mo = new MutationObserver(() => inject() && mo.disconnect());
  mo.observe(document.documentElement, { childList: true, subtree: true });
})();
