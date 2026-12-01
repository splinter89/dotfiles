// ==UserScript==
// @name       Intercept shortcuts
// @description Stops websites from hijacking keyboard shortcuts.
// @version    0.6
// @match      *://*/*
// @run-at     document-start
// ==/UserScript==

(function() {
    'use strict';

    const keycodes = [9, 13, 16, 20, 27, 32, 37, 38, 39, 40]; // tab, enter, shift, caps-lock, escape, space, and all arrow keys
    document.addEventListener('keydown', e => {
        console.log(e.keyCode);
        if (keycodes.indexOf(e.keyCode) === -1) {
            e.cancelBubble = true;
            e.stopImmediatePropagation();
        }
        return false;
    });

    document.addEventListener('keypress', e => {
        console.log(e.keyCode);
    });
})();
