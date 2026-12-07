declare namespace BrowserTabPlugin {
    interface OpenOptions {
        /** Toolbar colour, #RRGGBB. */
        toolbarColor?: string;
        /** Button colour, #RRGGBB. iOS only. */
        controlColor?: string;
        /** Android only. Defaults to "system". */
        colorScheme?: "system" | "light" | "dark";
        /** Show the page title above the URL. Android only. Defaults to true. */
        showTitle?: boolean;
        /** iOS only. Defaults to "done". */
        dismissButtonStyle?: "done" | "close" | "cancel";
        /** Collapse the bars while scrolling. iOS only. Defaults to true. */
        barCollapsing?: boolean;
        /** First page finished loading. iOS only. */
        onLoaded?: () => void;
        /** The user returned to the app. */
        onClosed?: () => void;
    }

    interface BrowserTab {
        isAvailable(): Promise<boolean>;
        open(url: string, options?: OpenOptions): Promise<void>;
        close(): Promise<void>;
    }
}

interface CordovaPlugins {
    browserTab: BrowserTabPlugin.BrowserTab;
}
