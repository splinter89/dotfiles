// ==UserScript==
// @name         Fandom redirect
// @description  To antifandom
// @version      0.1
// @match        https://*.fandom.com/wiki/*
// @icon         https://icons.duckduckgo.com/ip2/fandom.com.ico
// ==/UserScript==

(function() {
    'use strict';

	const a = location.href;
    const b = a.replace(/https:\/\/([^.]+)\.fandom.com\/wiki\/(.*)/, 'https://antifandom.com/$1/wiki/$2');
    if (a !== b) {
        location.href = b;
    }
})();
