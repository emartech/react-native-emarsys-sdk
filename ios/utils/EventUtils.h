#import <Foundation/Foundation.h>

typedef void (^RNEmarsysEventHandler)(NSString *_Nonnull eventName, NSDictionary<NSString *, id> *_Nullable payload);

@interface EventUtils : NSObject

+ (void)setEventHandler:(nullable RNEmarsysEventHandler)eventHandler;
+ (void)setSilentMessageEventHandler:(nullable RNEmarsysEventHandler)eventHandler;

@end
