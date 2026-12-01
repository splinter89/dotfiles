// ==UserScript==
// @name         X redirect
// @description  x.com to xcancel.com
// @version      0.1
// @match        https://x.com/*
// @icon         https://icons.duckduckgo.com/ip2/x.com.ico
// ==/UserScript==

(function() {
    'use strict';

	const a = location.href;
    const b = a.replace('x.com', 'xcancel.com');
    if (a !== b) {
        location.href = b;
    }
})();
