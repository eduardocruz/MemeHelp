// What Blood 0.0.19 has no safe API for: HTTPS (its own TLS is unaudited, so requests go through
// macOS) and the system appearance.
#import <AppKit/AppKit.h>
#include <stdatomic.h>

static _Atomic int state;  // 0 idle, 1 loading, 2 answered
// Written before state becomes 2, read only after.
static NSData *body;
static int status;         // HTTP status, 0 when GitHub was not reached
static int64_t reset_at;   // when the hourly limit starts over, in Unix seconds; 0 if not told

// Asks api.github.com for `path`. The host is fixed here, so nothing else can be reached.
// Returns 0 when another request is still running or the path is not usable.
int mh_fetch(const uint8_t *path, size_t len) {
    @autoreleasepool {
        NSString *p = [[NSString alloc] initWithBytes:path length:len encoding:NSUTF8StringEncoding];
        NSURL *url = [p hasPrefix:@"/"] ? [NSURL URLWithString:[@"https://api.github.com" stringByAppendingString:p]] : nil;
        if (!url || ![url.host isEqualToString:@"api.github.com"]) return 0;
        int idle = 0;
        if (!atomic_compare_exchange_strong(&state, &idle, 1)) return 0;
        static NSURLSession *session;
        if (!session) session = [NSURLSession sessionWithConfiguration:NSURLSessionConfiguration.ephemeralSessionConfiguration];
        NSMutableURLRequest *ask = [NSMutableURLRequest requestWithURL:url cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:20];
        [ask setValue:@"application/vnd.github+json" forHTTPHeaderField:@"Accept"];
        [ask setValue:@"2022-11-28" forHTTPHeaderField:@"X-GitHub-Api-Version"];
        [ask setValue:@"MemeHelp" forHTTPHeaderField:@"User-Agent"];
        [[session dataTaskWithRequest:ask completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            NSHTTPURLResponse *http = error ? nil : (NSHTTPURLResponse *)response;
            body = http ? data : nil;
            status = (int)http.statusCode;
            reset_at = [[http valueForHTTPHeaderField:@"X-RateLimit-Remaining"] isEqualToString:@"0"] ? [http valueForHTTPHeaderField:@"X-RateLimit-Reset"].longLongValue : 0;
            atomic_store(&state, 2);
        }] resume];
        return 1;
    }
}

int mh_fetch_state(void) { return atomic_load(&state); }
int mh_fetch_status(void) { return status; }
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

// Read from the preference, because Blood pins the window's own appearance.
int mh_is_dark(void) {
    @autoreleasepool {
        return [[NSUserDefaults.standardUserDefaults stringForKey:@"AppleInterfaceStyle"] isEqualToString:@"Dark"];
    }
}
