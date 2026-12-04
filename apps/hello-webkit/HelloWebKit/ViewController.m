#import "ViewController.h"
#import <WebKit/WebKit.h>

// A page with a heading, a coloured card and a line the page's own script
// fills in. When it loads it posts a message to the app, which shows it in
// a native label under the web view; once the navigation finishes, the app
// reads the page's title back with evaluateJavaScript.
static NSString *const Page =
    @"<!doctype html><html><head><meta charset=utf-8>"
    @"<meta name=viewport content='width=device-width, initial-scale=1'>"
    @"<title>Hello, WebKit</title><style>"
    @"body{margin:0;padding:24px;font-family:sans-serif;background:#f2f2f7;color:#1c1c1e}"
    @"h1{font-size:34px;margin:0 0 16px}"
    @".card{background:#ff2d55;color:#fff;border-radius:16px;padding:20px;font-size:22px}"
    @"p{font-size:18px}"
    @"</style></head><body>"
    @"<h1>Hello, WebKit</h1>"
    @"<div class=card>This page is drawn by WebKit.</div>"
    @"<p id=answer>Scripts did not run.</p>"
    @"<script>"
    @"document.getElementById('answer').textContent = 'JavaScript says 6 × 7 = ' + (6 * 7);"
    @"window.webkit.messageHandlers.app.postMessage({ready: true, answer: 6 * 7});"
    @"</script></body></html>";

@interface ViewController () <WKNavigationDelegate, WKScriptMessageHandler>
@property (nonatomic, strong) WKWebView *webView;
@property (nonatomic, strong) UILabel *status;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];

    WKWebViewConfiguration *configuration = [[WKWebViewConfiguration alloc] init];
    [configuration.userContentController addScriptMessageHandler:self name:@"app"];
    self.webView = [[WKWebView alloc] initWithFrame:CGRectZero configuration:configuration];
    self.webView.navigationDelegate = self;
    [self.view addSubview:self.webView];

    self.status = [[UILabel alloc] initWithFrame:CGRectZero];
    self.status.text = @"Loading…";
    self.status.textAlignment = NSTextAlignmentCenter;
    self.status.font = [UIFont systemFontOfSize:17];
    [self.view addSubview:self.status];

    [self.webView loadHTMLString:Page baseURL:[NSURL URLWithString:@"https://pommelabs.dev/"]];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    UIEdgeInsets safe = self.view.safeAreaInsets;
    CGRect bounds = self.view.bounds;
    CGFloat bar = 56;
    CGFloat bottom = bounds.size.height - safe.bottom - bar;
    self.webView.frame = CGRectMake(0, safe.top, bounds.size.width, bottom - safe.top);
    self.status.frame = CGRectMake(0, bottom, bounds.size.width, bar);
}

- (void)userContentController:(WKUserContentController *)userContentController
      didReceiveScriptMessage:(WKScriptMessage *)message {
    NSDictionary *body = message.body;
    self.status.text = [NSString stringWithFormat:@"Page says %@", body[@"answer"]];
}

- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    [webView evaluateJavaScript:@"document.title" completionHandler:^(id result, NSError *error) {
        if ([result isKindOfClass:[NSString class]]) {
            self.title = result;
            self.status.text = [self.status.text stringByAppendingFormat:@" · %@", result];
        }
    }];
}

@end
