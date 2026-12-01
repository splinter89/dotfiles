// ==UserScript==
// @name         Youtube > watch later
// @version      1.0.0
// @description  Adds buttons to "watch later" playlist with clean URLs to each video
// @match        https://www.youtube.com/playlist?list=WL
// @icon         https://icons.duckduckgo.com/ip2/youtube.com.ico
// @grant        none
// @run-at       document-idle
// ==/UserScript==

(function () {
  'use strict';

  const CLASS = 'wl-open-btn';

  const style = document.createElement('style');
  style.textContent = `
    a.${CLASS} {
      display: inline-block;
      align-self: flex-start;
      margin-top: 2px;
      color: rgb(96, 96, 96);
      font-family: Roboto, Arial, sans-serif;
      font-size: 1.2rem;
      font-weight: 400;
      line-height: 1.8rem;
      text-decoration: none;
      cursor: pointer;
    }
    a.${CLASS}:hover { color: rgb(15, 15, 15); }
  `;
  document.head.appendChild(style);

  // Stop ancestors' handlers; never preventDefault so native link behavior still works.
  const stop = (e) => e.stopPropagation();

  function process() {
    document.querySelectorAll('ytd-playlist-video-renderer').forEach((item) => {
      const title = item.querySelector('a#video-title');
      if (!title) return;

      const id = new URL(title.href, location.origin).searchParams.get('v');
      if (!id) return;

      const url = `https://www.youtube.com/watch?v=${id}`;
      let btn = item.querySelector(`a.${CLASS}`);

      if (!btn) {
        const meta = item.querySelector('#meta');
        if (!meta) return;

        btn = document.createElement('a');
        btn.className = CLASS;
        btn.textContent = 'Open';
        btn.target = '_blank';
        btn.rel = 'noopener';
        ['click', 'auxclick', 'mousedown', 'mouseup', 'pointerdown', 'pointerup', 'dblclick']
          .forEach((ev) => btn.addEventListener(ev, stop));

        const block = meta.querySelector('ytd-video-meta-block');
        if (block) block.after(btn);
        else meta.appendChild(btn);
      }

      // Rows get recycled as the list loads/scrolls, so keep href in sync
      if (btn.href !== url) btn.href = url;
    });
  }

  let queued = false;
  const schedule = () => {
    if (queued) return;
    queued = true;
    requestAnimationFrame(() => {
      queued = false;
      process();
    });
  };

  // Still needed: the playlist lazy-loads more rows as you scroll
  new MutationObserver(schedule).observe(document.body, { childList: true, subtree: true });
  schedule();
})();
