// What Blood 0.0.26 has no safe API for: HTTPS (its own TLS is unaudited, so requests go through
// macOS), the GitHub command line tool's sign-in, and the "Reduce motion" setting.
#import <AppKit/AppKit.h>
#include <stdatomic.h>

static _Atomic int state;  // 0 idle, 1 loading, 2 answered
// Written before state becomes 2, read only after.
static NSData *body;
static int status;         // HTTP status, 0 when GitHub was not reached
static int left;           // questions GitHub still answers under the limit that applied; -1 if not told
static int64_t reset_at;   // when that limit starts over, in Unix seconds; 0 if not told

// The GitHub command line tool's sign-in, nil without one. It raises GitHub's limit from 60 to 5000
// questions an hour. It stays in this process's memory: never on disk, in a log or in Blood's code,
// and it is only ever sent to api.github.com. Used on `line` only.
static NSString *token;

// Asks gh for its sign-in, for at most 5 seconds. An app opened from the Finder has no PATH, so gh
// is looked for where Homebrew, MacPorts and its installer put it.
static NSString *gh_token(void) {
    for (NSString *path in @[ @"/opt/homebrew/bin/gh", @"/usr/local/bin/gh", @"/opt/local/bin/gh" ]) {
        if (![NSFileManager.defaultManager isExecutableFileAtPath:path]) continue;
        NSTask *task = [NSTask new];
        NSPipe *out = [NSPipe pipe];
        task.executableURL = [NSURL fileURLWithPath:path];
        task.arguments = @[ @"auth", @"token", @"--hostname", @"github.com" ];
        task.standardInput = NSFileHandle.fileHandleWithNullDevice;
        task.standardOutput = out;
        task.standardError = NSFileHandle.fileHandleWithNullDevice;
        dispatch_semaphore_t over = dispatch_semaphore_create(0);
        task.terminationHandler = ^(NSTask *t) { (void)t; dispatch_semaphore_signal(over); };
        if (![task launchAndReturnError:nil]) continue;
        if (dispatch_semaphore_wait(over, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC))) { [task terminate]; return nil; }
        if (task.terminationStatus != 0) return nil;
        NSString *text = [[NSString alloc] initWithData:[out.fileHandleForReading readDataToEndOfFile] encoding:NSUTF8StringEncoding];
        text = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
        NSCharacterSet *odd = [NSCharacterSet characterSetWithCharactersInString:@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-."].invertedSet;
        return text.length > 0 && text.length < 1024 && [text rangeOfCharacterFromSet:odd].location == NSNotFound ? text : nil;
    }
    return nil;
}

// GitHub sends a renamed repository's new address. One that leads to another host is not followed,
// so the sign-in can't get there.
@interface MHStay : NSObject <NSURLSessionTaskDelegate>
@end
@implementation MHStay
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task willPerformHTTPRedirection:(NSHTTPURLResponse *)response
        newRequest:(NSURLRequest *)request completionHandler:(void (^)(NSURLRequest *))go {
    (void)session; (void)task; (void)response;
    go([request.URL.scheme isEqualToString:@"https"] && [request.URL.host isEqualToString:@"api.github.com"] ? request : nil);
}
@end

static dispatch_queue_t line(void) {
    static dispatch_queue_t q;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ q = dispatch_queue_create("memehelp.github", DISPATCH_QUEUE_SERIAL); });
    return q;
}

// Sends the question and keeps the answer. On `line`.
static void ask_github(NSURL *url) {
    static NSURLSession *session;
    if (!session) {
        session = [NSURLSession sessionWithConfiguration:NSURLSessionConfiguration.ephemeralSessionConfiguration delegate:[MHStay new] delegateQueue:nil];
        token = gh_token();
    }
    NSMutableURLRequest *ask = [NSMutableURLRequest requestWithURL:url cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:40];
    [ask setValue:@"application/vnd.github+json" forHTTPHeaderField:@"Accept"];
    [ask setValue:@"2022-11-28" forHTTPHeaderField:@"X-GitHub-Api-Version"];
    [ask setValue:@"MemeHelp" forHTTPHeaderField:@"User-Agent"];
    BOOL signedIn = token != nil;
    if (signedIn) [ask setValue:[@"Bearer " stringByAppendingString:token] forHTTPHeaderField:@"Authorization"];
    [[session dataTaskWithRequest:ask completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSHTTPURLResponse *http = error ? nil : (NSHTTPURLResponse *)response;
        // The sign-in ran out, or the organization doesn't accept it: go on without.
        if (signedIn && (http.statusCode == 401 || (http.statusCode == 403 && [http valueForHTTPHeaderField:@"X-GitHub-SSO"]))) {
            dispatch_async(line(), ^{ token = nil; ask_github(url); });
            return;
        }
        body = http ? data : nil;
        status = (int)http.statusCode;
        NSString *remaining = [http valueForHTTPHeaderField:@"X-RateLimit-Remaining"];
        left = remaining ? remaining.intValue : -1;
        reset_at = [http valueForHTTPHeaderField:@"X-RateLimit-Reset"].longLongValue;
        atomic_store(&state, 2);
    }] resume];
}

// Asks api.github.com for `path`. The host is fixed here, so nothing else can be reached.
// Returns 0 when another request is still running or the path is not usable.
int mh_fetch(const uint8_t *path, size_t len) {
    @autoreleasepool {
        NSString *p = [[NSString alloc] initWithBytes:path length:len encoding:NSUTF8StringEncoding];
        NSURL *url = [p hasPrefix:@"/"] ? [NSURL URLWithString:[@"https://api.github.com" stringByAppendingString:p]] : nil;
        if (!url || ![url.host isEqualToString:@"api.github.com"]) return 0;
        int idle = 0;
        if (!atomic_compare_exchange_strong(&state, &idle, 1)) return 0;
        dispatch_async(line(), ^{ ask_github(url); });
        return 1;
    }
}

int mh_fetch_state(void) { return atomic_load(&state); }
int mh_fetch_status(void) { return status; }
int mh_fetch_left(void) { return left; }
int64_t mh_fetch_reset(void) { return reset_at; }
uint64_t mh_fetch_len(void) { return atomic_load(&state) == 2 ? body.length : 0; }

// Copies the whole answer into `out`, which must hold mh_fetch_len() bytes, and frees the line.
uint64_t mh_fetch_take(uint8_t *out, size_t cap) {
    if (atomic_load(&state) != 2) return 0;
    size_t n = body.length <= cap ? body.length : 0;
    if (n) memcpy(out, body.bytes, n);
    body = nil;
    atomic_store(&state, 0);
    return n;
}

// "Reduce motion" in the Mac's accessibility settings.
int mh_still(void) {
    @autoreleasepool { return NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion; }
}
