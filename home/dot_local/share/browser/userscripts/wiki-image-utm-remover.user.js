// ==UserScript==
// @name         Wikipedia > image UTM remover
// @namespace    http://tampermonkey.net/
// @version      1.0.0
// @description  Removes utm_* params from image src/srcset on Wikipedia
// @match        https://*.wikipedia.org/*
// @icon         https://icons.duckduckgo.com/ip2/wikipedia.org.ico
// @grant        none
// @run-at       document-start
// ==/UserScript==

(function () {
    'use strict';

    const UTM_RE = /[?&]utm_[a-z]+=[^&\s]*/gi;

    const clean = str => {
        // Strip utm params, then fix a leading "&" left behind when "?utm_..." was removed
        let out = str.replace(UTM_RE, m => (m[0] === '?' ? '?' : ''));
        return out.replace(/\?&/g, '?').replace(/\?(?=\s|$|,)/g, '');
    };

    const cleanImg = img => {
        for (const attr of ['src', 'srcset']) {
            const val = img.getAttribute(attr);
            if (val && val.includes('utm_')) {
                img.setAttribute(attr, clean(val));
            }
        }
    };

    const scan = root => {
        if (root.nodeType !== 1) return;
        if (root.tagName === 'IMG') cleanImg(root);
        root.querySelectorAll?.('img[src*="utm_"], img[srcset*="utm_"]').forEach(cleanImg);
    };

    const start = () => {
        scan(document.documentElement);

        new MutationObserver(mutations => {
            for (const m of mutations) {
                if (m.type === 'childList') {
                    m.addedNodes.forEach(scan);
                } else if (m.type === 'attributes') {
                    cleanImg(m.target);
                }
            }
        }).observe(document.documentElement, {
            childList: true,
            subtree: true,
            attributes: true,
            attributeFilter: ['src', 'srcset']
        });
    };

    if (document.documentElement) start();
    else document.addEventListener('DOMContentLoaded', start);
})();
