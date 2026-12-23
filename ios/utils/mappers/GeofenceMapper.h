@import EmarsysSDK;
#import "ArrayUtils.h"
#import "Mapper.h"

@interface GeofenceMapper : NSObject

+ (Mapper)toDictionary;
+ (Mapper)toTriggerDictionary;

@end
