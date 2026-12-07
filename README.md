# @seamlink/cordova-plugin-browsertab

Open URLs in an app-owned system browser tab, so the user doesn't leave your app:

- **Android:** [Chrome Custom Tabs](https://developer.chrome.com/docs/android/custom-tabs) (`androidx.browser`)
- **iOS:** [`SFSafariViewController`](https://developer.apple.com/documentation/safariservices/sfsafariviewcontroller)

Unlike an embedded WebView (such as `cordova-plugin-inappbrowser` with `_blank`), the tab runs the real system browser engine. Sites that block WebViews, such as Google sign-in, load normally, and the tab shares cookies and saved passwords with the user's browser.

The trade-off is that your app can't inject scripts, read the URL or watch navigation inside the tab.

## Install

```sh
cordova plugin add @seamlink/cordova-plugin-browsertab
```

Requires cordova-android 12+ and cordova-ios 7+.

The Android `androidx.browser` version can be overridden:

```sh
cordova plugin add @seamlink/cordova-plugin-browsertab --variable ANDROIDX_BROWSER_VERSION=1.10.0
```

## Usage

```js
const browserTab = cordova.plugins.browserTab;

if (await browserTab.isAvailable()) {
    await browserTab.open("https://example.com", {
        toolbarColor: "#ececec",
        controlColor: "#000000",
        onClosed: () => console.log("back in the app"),
    });
}
```

### `isAvailable(): Promise<boolean>`

- **Android:** `true` when a browser that supports Custom Tabs is installed. When it's `false`, `open()` still works but opens the default browser app instead.
- **iOS:** always `true`.

### `open(url, options?): Promise<void>`

Resolves once the tab is shown. Only `http` and `https` URLs are accepted.

| Option | Platform | Description |
|---|---|---|
| `toolbarColor` | both | Toolbar colour, `#RRGGBB` |
| `controlColor` | iOS | Button colour, `#RRGGBB` |
| `colorScheme` | Android | `"system"` (default), `"light"` or `"dark"` |
| `showTitle` | Android | Show the page title above the URL. Default `true` |
| `dismissButtonStyle` | iOS | `"done"` (default), `"close"` or `"cancel"` |
| `barCollapsing` | iOS | Collapse the bars while scrolling. Default `true` |
| `onLoaded` | iOS | Called when the first page finishes loading |
| `onClosed` | both | Called when the user returns to the app |

On iOS, calling `open()` while a tab is already open is rejected.

### `close(): Promise<void>`

Closes the tab and returns to the app. On Android this brings the app's activity back to the front, which removes the tab above it.

## TypeScript

Types are included (`types/index.d.ts`) and add `browserTab` to `CordovaPlugins`.

## License

MIT
