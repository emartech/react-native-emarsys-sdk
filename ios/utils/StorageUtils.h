#import <Foundation/Foundation.h>

@interface StorageUtils : NSObject

+ (NSString *)stringForKey:(NSString *)key;
+ (NSString *)userDefaultsStringForKey:(NSString *)key;
+ (NSString *)infoPListStringForKey:(NSString *)key;
+ (void)setUserDefaultsString:(NSString *)value forKey:(NSString *)key;

@end
