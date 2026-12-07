var exec = require('cordova/exec');

var SERVICE = 'BrowserTab';

/**
 * Returns a Promise<boolean>: true when the device can show an app-owned browser tab
 * (a Custom Tabs capable browser on Android, always true on iOS).
 */
exports.isAvailable = function () {
    return new Promise(function (resolve) {
        exec(function (result) {
            resolve(result === true || result === 1 || result === 'true');
        }, function () {
            resolve(false);
        }, SERVICE, 'isAvailable', []);
    });
};

/**
 * Opens a URL in an app-owned browser tab.
 *
 * @param {string} url  http(s) URL
 * @param {object} [options]
 * @param {string} [options.toolbarColor]  hex colour (#RRGGBB) for the tab's toolbar
 * @param {string} [options.controlColor]  hex colour for buttons (iOS only)
 * @param {string} [options.colorScheme]   "system" | "light" | "dark" (Android only)
 * @param {boolean} [options.showTitle=true]  show the page title instead of only the URL (Android only)
 * @param {string} [options.dismissButtonStyle]  "done" | "close" | "cancel" (iOS only)
 * @param {boolean} [options.barCollapsing=true]  collapse the bars while scrolling (iOS only)
 * @param {function} [options.onLoaded]  called when the first page finishes loading (iOS only)
 * @param {function} [options.onClosed]  called when the user returns to the app
 * @returns {Promise<void>} resolves once the tab has been shown
 */
exports.open = function (url, options) {
    options = options || {};
    var nativeOptions = {};
    Object.keys(options).forEach(function (key) {
        if (typeof options[key] !== 'function') {
            nativeOptions[key] = options[key];
        }
    });

    return new Promise(function (resolve, reject) {
        if (typeof url !== 'string' || !/^https?:\/\//i.test(url)) {
            reject(new Error('BrowserTab: only http(s) URLs are supported'));
            return;
        }
        exec(function (result) {
            var event = result && result.event;
            if (event === 'opened') {
                resolve();
            } else if (event === 'loaded' && typeof options.onLoaded === 'function') {
                options.onLoaded();
            } else if (event === 'closed' && typeof options.onClosed === 'function') {
                options.onClosed();
            }
        }, function (error) {
            reject(error instanceof Error ? error : new Error(String(error)));
        }, SERVICE, 'open', [url, nativeOptions]);
    });
};

/**
 * Closes the tab opened by this plugin, if any, and returns to the app.
 */
exports.close = function () {
    return new Promise(function (resolve, reject) {
        exec(resolve, reject, SERVICE, 'close', []);
    });
};
