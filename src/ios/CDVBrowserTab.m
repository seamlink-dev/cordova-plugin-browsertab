#import "CDVBrowserTab.h"

@interface CDVBrowserTab ()
@property (nonatomic, strong) SFSafariViewController* safariViewController;
@property (nonatomic, copy) NSString* openCallbackId;
@end

@implementation CDVBrowserTab

- (void)isAvailable:(CDVInvokedUrlCommand*)command
{
    CDVPluginResult* result = [CDVPluginResult resultWithStatus:CDVCommandStatus_OK messageAsBool:YES];
    [self.commandDelegate sendPluginResult:result callbackId:command.callbackId];
}

- (void)open:(CDVInvokedUrlCommand*)command
{
    NSString* urlString = [command argumentAtIndex:0 withDefault:nil andClass:[NSString class]];
    NSDictionary* options = [command argumentAtIndex:1 withDefault:@{} andClass:[NSDictionary class]];

    NSURL* url = urlString != nil ? [NSURL URLWithString:urlString] : nil;
    NSString* scheme = url.scheme.lowercaseString;
    // SFSafariViewController throws for anything other than http(s).
    if (url == nil || !([scheme isEqualToString:@"http"] || [scheme isEqualToString:@"https"])) {
        [self sendError:@"Only http(s) URLs are supported" callbackId:command.callbackId];
        return;
    }

    if (self.safariViewController != nil) {
        [self sendError:@"A browser tab is already open" callbackId:command.callbackId];
        return;
    }

    SFSafariViewControllerConfiguration* config = [[SFSafariViewControllerConfiguration alloc] init];
    config.entersReaderIfAvailable = NO;
    id barCollapsing = options[@"barCollapsing"];
    config.barCollapsingEnabled = [barCollapsing isKindOfClass:[NSNumber class]] ? [barCollapsing boolValue] : YES;

    SFSafariViewController* vc = [[SFSafariViewController alloc] initWithURL:url configuration:config];
    vc.delegate = self;
    vc.modalPresentationStyle = UIModalPresentationFullScreen;

    UIColor* barColor = [self colorFromHex:options[@"toolbarColor"]];
    if (barColor != nil) {
        vc.preferredBarTintColor = barColor;
    }
    UIColor* controlColor = [self colorFromHex:options[@"controlColor"]];
    if (controlColor != nil) {
        vc.preferredControlTintColor = controlColor;
    }

    NSString* dismissStyle = options[@"dismissButtonStyle"];
    if ([dismissStyle isEqualToString:@"close"]) {
        vc.dismissButtonStyle = SFSafariViewControllerDismissButtonStyleClose;
    } else if ([dismissStyle isEqualToString:@"cancel"]) {
        vc.dismissButtonStyle = SFSafariViewControllerDismissButtonStyleCancel;
    } else {
        vc.dismissButtonStyle = SFSafariViewControllerDismissButtonStyleDone;
    }

    self.safariViewController = vc;
    self.openCallbackId = command.callbackId;

    [self.viewController presentViewController:vc animated:YES completion:^{
        [self sendEvent:@"opened" keepCallback:YES];
    }];
}

- (void)close:(CDVInvokedUrlCommand*)command
{
    if (self.safariViewController == nil) {
        [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_OK] callbackId:command.callbackId];
        return;
    }
    // Closing from code does not call safariViewControllerDidFinish, so report it here.
    [self.safariViewController dismissViewControllerAnimated:YES completion:^{
        [self finish];
        [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_OK] callbackId:command.callbackId];
    }];
}

#pragma mark - SFSafariViewControllerDelegate

- (void)safariViewController:(SFSafariViewController*)controller didCompleteInitialLoad:(BOOL)didLoadSuccessfully
{
    [self sendEvent:@"loaded" keepCallback:YES];
}

- (void)safariViewControllerDidFinish:(SFSafariViewController*)controller
{
    [self finish];
}

#pragma mark - Helpers

- (void)finish
{
    [self sendEvent:@"closed" keepCallback:NO];
    self.safariViewController = nil;
    self.openCallbackId = nil;
}

- (void)sendEvent:(NSString*)event keepCallback:(BOOL)keepCallback
{
    if (self.openCallbackId == nil) {
        return;
    }
    CDVPluginResult* result = [CDVPluginResult resultWithStatus:CDVCommandStatus_OK messageAsDictionary:@{ @"event": event }];
    [result setKeepCallbackAsBool:keepCallback];
    [self.commandDelegate sendPluginResult:result callbackId:self.openCallbackId];
}

- (void)sendError:(NSString*)message callbackId:(NSString*)callbackId
{
    CDVPluginResult* result = [CDVPluginResult resultWithStatus:CDVCommandStatus_ERROR messageAsString:message];
    [self.commandDelegate sendPluginResult:result callbackId:callbackId];
}

- (UIColor*)colorFromHex:(id)value
{
    if (![value isKindOfClass:[NSString class]]) {
        return nil;
    }
    NSString* hex = [[(NSString*)value stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] stringByReplacingOccurrencesOfString:@"#" withString:@""];
    if (hex.length == 3) {
        hex = [NSString stringWithFormat:@"%C%C%C%C%C%C",
               [hex characterAtIndex:0], [hex characterAtIndex:0],
               [hex characterAtIndex:1], [hex characterAtIndex:1],
               [hex characterAtIndex:2], [hex characterAtIndex:2]];
    }
    if (hex.length != 6 && hex.length != 8) {
        return nil;
    }
    unsigned int rgb = 0;
    if (![[NSScanner scannerWithString:hex] scanHexInt:&rgb]) {
        return nil;
    }
    CGFloat alpha = 1.0;
    if (hex.length == 8) {
        // #AARRGGBB, same order as Android's Color.parseColor
        alpha = ((rgb >> 24) & 0xFF) / 255.0;
    }
    return [UIColor colorWithRed:((rgb >> 16) & 0xFF) / 255.0
                           green:((rgb >> 8) & 0xFF) / 255.0
                            blue:(rgb & 0xFF) / 255.0
                           alpha:alpha];
}

@end
