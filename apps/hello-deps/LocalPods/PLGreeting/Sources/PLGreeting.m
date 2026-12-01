#import "PLGreeting.h"

@implementation PLGreeting
+ (NSString *)greetingForName:(NSString *)name {
    return [NSString stringWithFormat:@"Hello from %@", name];
}
@end
