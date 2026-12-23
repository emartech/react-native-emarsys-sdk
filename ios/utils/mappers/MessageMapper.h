@import EmarsysSDK;
#import "ArrayUtils.h"
#import "Mapper.h"

@interface MessageMapper : NSObject

+ (Mapper)toDictionary;
+ (Mapper)toActionModelDictionary;

@end
