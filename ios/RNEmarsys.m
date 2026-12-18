#import "RNEmarsys.h"
#import "EventUtils.h"

@implementation RNEmarsys

+ (void)setup {
  [EventUtils setEventHandler:nil];
}

@end
