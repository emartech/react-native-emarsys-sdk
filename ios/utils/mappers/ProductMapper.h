@import EmarsysSDK;
#import "Mapper.h"

@interface ProductMapper : NSObject

+ (Mapper)toDictionary;
+ (id<EMSProductProtocol>)toModel:(NSDictionary *)dictionary;

@end
