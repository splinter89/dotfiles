// ==UserScript==
// @name         x-redirect
// @description  x.com to one of Nitter frontends
// @version      0.1
// @match        https://x.com/*
// @icon         https://icons.duckduckgo.com/ip2/x.com.ico
// ==/UserScript==

(function() {
    'use strict';

	const a = location.href;
    const b = a.replace('x.com', 'teapawt.org');
    if (a !== b) {
        location.href = b;
    }
})();
