// ==UserScript==
// @name         github-compare (compare commit to HEAD)
// @namespace    local
// @version      1.0
// @description  Adds a "Compare to HEAD" button next to "Browse files" on commit pages
// @match        https://github.com/*
// @icon         https://icons.duckduckgo.com/ip2/github.com.ico
// @run-at       document-idle
// @grant        none
// ==/UserScript==

(function () {
  'use strict';

  const BTN_ID = 'compare-to-head-btn';
  const COMPARE_ICON = '<svg aria-hidden="true" data-component="Octicon" class="octicon octicon-git-compare" viewBox="0 0 16 16" width="16" height="16" fill="currentColor" display="inline-block" overflow="visible" style="vertical-align:text-bottom"><path d="M9.573.677A.25.25 0 0 1 10 .854V2.5h1A2.5 2.5 0 0 1 13.5 5v5.628a2.251 2.251 0 1 1-1.5 0V5a1 1 0 0 0-1-1h-1v1.646a.25.25 0 0 1-.427.177L7.177 3.427a.25.25 0 0 1 0-.354ZM6 12v-1.646a.25.25 0 0 1 .427-.177l2.396 2.396a.25.25 0 0 1 0 .354l-2.396 2.396A.25.25 0 0 1 6 15.146V13.5H5A2.5 2.5 0 0 1 2.5 11V5.372a2.25 2.25 0 1 1 1.5 0V11a1 1 0 0 0 1 1ZM4 3.25a.75.75 0 1 0-1.5 0 .75.75 0 0 0 1.5 0ZM12.75 12a.75.75 0 1 0 0 1.5.75.75 0 0 0 0-1.5Z"></path></svg>';
  const COMMIT_RE = /^\/([^/]+)\/([^/]+)\/commit\/([0-9a-f]{7,40})\/?$/i;

  function update() {
    const m = location.pathname.match(COMMIT_RE);
    const existing = document.getElementById(BTN_ID);
    if (!m) {
      if (existing) existing.remove();
      return;
    }
    const [, user, repo, sha] = m;
    const href = `/${user}/${repo}/compare/${sha}..HEAD`;

    if (existing) {
      if (existing.getAttribute('href') !== href) existing.setAttribute('href', href);
      return;
    }

    // Desktop "Browse files" link: has text, unlike the icon-only mobile one
    const browse = [...document.querySelectorAll('[data-component="PH_Actions"] a')]
      .find(a => a.textContent.trim() === 'Browse files');
    if (!browse) return;

    const btn = browse.cloneNode(true);
    btn.id = BTN_ID;
    btn.setAttribute('href', href);
    btn.classList.remove('browseFilesTooltip__LKPP5o');

    const icon = btn.querySelector('[data-component="leadingVisual"]');
    if (icon) icon.innerHTML = COMPARE_ICON;
    const label = btn.querySelector('[data-component="text"]');
    if (label) label.textContent = 'Compare to HEAD';

    // Reuse GitHub's own tooltip element for matching styling
    const origTip = document.getElementById(browse.getAttribute('aria-describedby'));
    const anchor = origTip && origTip.previousElementSibling === browse ? origTip : browse;
    anchor.insertAdjacentElement('afterend', btn);

    if (origTip) {
      const tip = origTip.cloneNode(true);
      tip.id = BTN_ID + '-tip';
      tip.textContent = 'Show changes from this commit to HEAD';
      tip.removeAttribute('style');
      btn.setAttribute('aria-describedby', tip.id);
      btn.insertAdjacentElement('afterend', tip);

      const show = () => {
        tip.showPopover();
        const r = btn.getBoundingClientRect();
        tip.style.top = `${r.bottom + 4}px`;
        tip.style.left = `${Math.max(4, r.right - tip.offsetWidth)}px`;
        tip.setAttribute('aria-hidden', 'false');
      };
      const hide = () => {
        if (tip.matches(':popover-open')) tip.hidePopover();
        tip.setAttribute('aria-hidden', 'true');
      };
      btn.addEventListener('mouseenter', show);
      btn.addEventListener('mouseleave', hide);
      btn.addEventListener('focus', show);
      btn.addEventListener('blur', hide);
    } else {
      btn.removeAttribute('aria-describedby');
      btn.title = 'Show changes from this commit to HEAD';
    }
  }

  // GitHub is an SPA and the header is rendered by React, so watch for changes
  let queued = false;
  const schedule = () => {
    if (queued) return;
    queued = true;
    requestAnimationFrame(() => { queued = false; update(); });
  };

  new MutationObserver(schedule).observe(document.body, { childList: true, subtree: true });
  document.addEventListener('turbo:render', schedule);
  window.addEventListener('popstate', schedule);
  schedule();
})();
