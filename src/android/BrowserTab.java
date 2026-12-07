package com.seamlink.cordova.browsertab;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.graphics.Color;
import android.net.Uri;

import androidx.browser.customtabs.CustomTabColorSchemeParams;
import androidx.browser.customtabs.CustomTabsClient;
import androidx.browser.customtabs.CustomTabsIntent;

import org.apache.cordova.CallbackContext;
import org.apache.cordova.CordovaPlugin;
import org.apache.cordova.PluginResult;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/**
 * Opens URLs in a Chrome Custom Tab. The tab runs on top of the app's task,
 * so the user never leaves the app and returns to it with the back/close button.
 */
public class BrowserTab extends CordovaPlugin {

    private CallbackContext openCallback;
    private boolean tabOpen = false;

    @Override
    public boolean execute(String action, JSONArray args, CallbackContext callbackContext) throws JSONException {
        switch (action) {
            case "isAvailable":
                callbackContext.sendPluginResult(new PluginResult(PluginResult.Status.OK, getCustomTabsPackage() != null));
                return true;
            case "open":
                final String url = args.getString(0);
                final JSONObject options = args.optJSONObject(1) != null ? args.optJSONObject(1) : new JSONObject();
                cordova.getActivity().runOnUiThread(() -> open(url, options, callbackContext));
                return true;
            case "close":
                cordova.getActivity().runOnUiThread(() -> close(callbackContext));
                return true;
            default:
                return false;
        }
    }

    private String getCustomTabsPackage() {
        // Returns the default browser if it supports Custom Tabs, otherwise the first one that does, or null.
        return CustomTabsClient.getPackageName(cordova.getContext(), null);
    }

    private void open(String url, JSONObject options, CallbackContext callbackContext) {
        Uri uri = Uri.parse(url);
        String scheme = uri.getScheme();
        if (scheme == null || !(scheme.equalsIgnoreCase("http") || scheme.equalsIgnoreCase("https"))) {
            callbackContext.error("Only http(s) URLs are supported");
            return;
        }

        CustomTabsIntent.Builder builder = new CustomTabsIntent.Builder();
        builder.setShowTitle(options.optBoolean("showTitle", true));

        String toolbarColor = options.optString("toolbarColor", null);
        if (toolbarColor != null && !toolbarColor.isEmpty()) {
            try {
                int color = Color.parseColor(toolbarColor);
                builder.setDefaultColorSchemeParams(new CustomTabColorSchemeParams.Builder()
                        .setToolbarColor(color)
                        .setNavigationBarColor(color)
                        .build());
            } catch (IllegalArgumentException e) {
                callbackContext.error("Invalid toolbarColor: " + toolbarColor);
                return;
            }
        }

        switch (options.optString("colorScheme", "system")) {
            case "light":
                builder.setColorScheme(CustomTabsIntent.COLOR_SCHEME_LIGHT);
                break;
            case "dark":
                builder.setColorScheme(CustomTabsIntent.COLOR_SCHEME_DARK);
                break;
            default:
                builder.setColorScheme(CustomTabsIntent.COLOR_SCHEME_SYSTEM);
                break;
        }

        CustomTabsIntent customTabsIntent = builder.build();
        // Without a Custom Tabs browser the intent still opens, in the default browser app.
        String packageName = getCustomTabsPackage();
        if (packageName != null) {
            customTabsIntent.intent.setPackage(packageName);
        }

        // A previous tab that never reported closing is finished now.
        sendClosed();

        try {
            tabOpen = true;
            openCallback = callbackContext;
            customTabsIntent.launchUrl(cordova.getActivity(), uri);
            sendEvent("opened", true);
        } catch (ActivityNotFoundException e) {
            tabOpen = false;
            openCallback = null;
            callbackContext.error("No browser available to open the URL");
        }
    }

    private void close(CallbackContext callbackContext) {
        if (tabOpen) {
            // Bring the Cordova activity back to the front; this removes the tab stacked above it.
            Activity activity = cordova.getActivity();
            Intent intent = new Intent(activity, activity.getClass());
            intent.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP | Intent.FLAG_ACTIVITY_SINGLE_TOP);
            activity.startActivity(intent);
        }
        callbackContext.success();
    }

    @Override
    public void onResume(boolean multitasking) {
        super.onResume(multitasking);
        // The app only resumes while a tab is open when the user has left the tab.
        sendClosed();
    }

    private void sendClosed() {
        if (tabOpen && openCallback != null) {
            sendEvent("closed", false);
        }
        tabOpen = false;
        openCallback = null;
    }

    private void sendEvent(String event, boolean keepCallback) {
        if (openCallback == null) {
            return;
        }
        try {
            JSONObject payload = new JSONObject();
            payload.put("event", event);
            PluginResult result = new PluginResult(PluginResult.Status.OK, payload);
            result.setKeepCallback(keepCallback);
            openCallback.sendPluginResult(result);
        } catch (JSONException ignored) {
        }
    }
}
