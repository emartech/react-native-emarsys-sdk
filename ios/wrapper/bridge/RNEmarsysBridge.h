#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "EventUtils.h"

// Foundation-only facade over the Emarsys SDK for iOS. The SDK is a Swift package that is only importable as a clang
// module, which Objective-C++ (.mm) files cannot use, so every Emarsys call lives in the matching .m file.
// Method names match the Emarsys ones. Emarsys model types are replaced by their dictionary form, mapped in the bridge.

NS_ASSUME_NONNULL_BEGIN

typedef void (^RNEmarsysCompletion)(NSError *_Nullable error);
typedef void (^RNEmarsysResultCompletion)(NSArray *_Nullable result, NSError *_Nullable error);

@interface RNEmarsysBridge : NSObject

+ (void)setContactWithContactFieldId:(NSNumber *)contactFieldId
                   contactFieldValue:(NSString *)contactFieldValue
                     completionBlock:(RNEmarsysCompletion)completionBlock;
+ (void)clearContactWithCompletionBlock:(RNEmarsysCompletion)completionBlock;
+ (void)trackCustomEventWithName:(NSString *)eventName
                 eventAttributes:(nullable NSDictionary *)eventAttributes
                 completionBlock:(RNEmarsysCompletion)completionBlock;
+ (void)trackDeepLinkWithUserActivity:(NSUserActivity *)userActivity
                        sourceHandler:(void (^)(NSString *_Nullable source))sourceHandler;

@end

@interface RNEmarsysBridgeConfig : NSObject

+ (void)changeApplicationCode:(nullable NSString *)applicationCode completionBlock:(RNEmarsysCompletion)completionBlock;
+ (void)changeMerchantId:(nullable NSString *)merchantId completionBlock:(RNEmarsysCompletion)completionBlock;
+ (nullable NSString *)applicationCode;
+ (nullable NSString *)merchantId;
+ (nullable NSNumber *)contactFieldId;
+ (nullable NSString *)clientId;
+ (nullable NSString *)languageCode;
+ (nullable NSString *)sdkVersion;

@end

@interface RNEmarsysBridgePush : NSObject

+ (void)setPushToken:(NSData *)pushToken completionBlock:(RNEmarsysCompletion)completionBlock;
+ (void)clearPushTokenWithCompletionBlock:(RNEmarsysCompletion)completionBlock;
+ (nullable NSData *)pushToken;

@end

@interface RNEmarsysBridgeInApp : NSObject

+ (void)pause;
+ (void)resume;
+ (BOOL)isPaused;

@end

@interface RNEmarsysBridgeInbox : NSObject

+ (void)fetchMessagesWithResultBlock:(RNEmarsysResultCompletion)resultBlock;
+ (void)addTag:(NSString *)tag forMessage:(NSString *)messageId completionBlock:(RNEmarsysCompletion)completionBlock;
+ (void)removeTag:(NSString *)tag fromMessage:(NSString *)messageId completionBlock:(RNEmarsysCompletion)completionBlock;

@end

@interface RNEmarsysBridgePredict : NSObject

+ (void)trackCartWithCartItems:(NSArray *)cartItems;
+ (void)trackPurchaseWithOrderId:(NSString *)orderId items:(NSArray *)items;
+ (void)trackItemViewWithItemId:(NSString *)itemId;
+ (void)trackCategoryViewWithCategoryPath:(NSString *)categoryPath;
+ (void)trackSearchWithSearchTerm:(NSString *)searchTerm;
+ (void)trackTag:(NSString *)tag withAttributes:(nullable NSDictionary *)attributes;
+ (void)recommendProductsWithLogic:(NSDictionary *)logic
                           filters:(nullable NSArray *)filters
                             limit:(NSNumber *)limit
                  availabilityZone:(nullable NSString *)availabilityZone
                     productsBlock:(RNEmarsysResultCompletion)productsBlock;
+ (void)trackRecommendationClick:(NSDictionary *)product;

@end

@interface RNEmarsysBridgeGeofence : NSObject

+ (void)requestAlwaysAuthorization;
+ (void)enableWithCompletionBlock:(RNEmarsysCompletion)completionBlock;
+ (void)disable;
+ (BOOL)isEnabled;
+ (void)setInitialEnterTriggerEnabled:(BOOL)initialEnterTriggerEnabled;
+ (NSArray *)registeredGeofences;

@end

@interface RNEmarsysBridgeInlineInAppView : NSObject

@property(nonatomic, readonly) UIView *view;
@property(nonatomic, copy, nullable) RNEmarsysEventHandler eventHandler;
@property(nonatomic, copy, nullable) void (^completionBlock)(NSError *_Nullable error);
@property(nonatomic, copy, nullable) void (^closeBlock)(void);

- (void)loadInAppWithViewId:(NSString *)viewId;

@end

NS_ASSUME_NONNULL_END
