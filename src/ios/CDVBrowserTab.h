#import <Cordova/CDVPlugin.h>
#import <SafariServices/SafariServices.h>

@interface CDVBrowserTab : CDVPlugin <SFSafariViewControllerDelegate>

- (void)isAvailable:(CDVInvokedUrlCommand*)command;
- (void)open:(CDVInvokedUrlCommand*)command;
- (void)close:(CDVInvokedUrlCommand*)command;

@end
