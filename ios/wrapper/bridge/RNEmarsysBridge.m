@import EmarsysSDK;
#import "RNEmarsysBridge.h"
#import "ArrayUtils.h"
#import "CartItemMapper.h"
#import "FilterMapper.h"
#import "GeofenceMapper.h"
#import "LogicMapper.h"
#import "MessageMapper.h"
#import "ProductMapper.h"

@implementation RNEmarsysBridge

+ (void)setContactWithContactFieldId:(NSNumber *)contactFieldId
                   contactFieldValue:(NSString *)contactFieldValue
                     completionBlock:(RNEmarsysCompletion)completionBlock {
  [Emarsys setContactWithContactFieldId:contactFieldId contactFieldValue:contactFieldValue completionBlock:completionBlock];
}

+ (void)clearContactWithCompletionBlock:(RNEmarsysCompletion)completionBlock {
  [Emarsys clearContactWithCompletionBlock:completionBlock];
}

+ (void)trackCustomEventWithName:(NSString *)eventName
                 eventAttributes:(NSDictionary *)eventAttributes
                 completionBlock:(RNEmarsysCompletion)completionBlock {
  [Emarsys trackCustomEventWithName:eventName eventAttributes:eventAttributes completionBlock:completionBlock];
}

+ (void)trackDeepLinkWithUserActivity:(NSUserActivity *)userActivity
                        sourceHandler:(void (^)(NSString *source))sourceHandler {
  [Emarsys trackDeepLinkWithUserActivity:userActivity sourceHandler:sourceHandler];
}

@end

@implementation RNEmarsysBridgeConfig

+ (void)changeApplicationCode:(NSString *)applicationCode completionBlock:(RNEmarsysCompletion)completionBlock {
  [Emarsys.config changeApplicationCode:applicationCode completionBlock:completionBlock];
}

+ (void)changeMerchantId:(NSString *)merchantId completionBlock:(RNEmarsysCompletion)completionBlock {
  [Emarsys.config changeMerchantId:merchantId completionBlock:completionBlock];
}

+ (NSString *)applicationCode {
  return [Emarsys.config applicationCode];
}

+ (NSString *)merchantId {
  return [Emarsys.config merchantId];
}

+ (NSNumber *)contactFieldId {
  return [Emarsys.config contactFieldId];
}

+ (NSString *)clientId {
  return [Emarsys.config clientId];
}

+ (NSString *)languageCode {
  return [Emarsys.config languageCode];
}

+ (NSString *)sdkVersion {
  return [Emarsys.config sdkVersion];
}

@end

@implementation RNEmarsysBridgePush

+ (void)setPushToken:(NSData *)pushToken completionBlock:(RNEmarsysCompletion)completionBlock {
  [Emarsys.push setPushToken:pushToken completionBlock:completionBlock];
}

+ (void)clearPushTokenWithCompletionBlock:(RNEmarsysCompletion)completionBlock {
  [Emarsys.push clearPushTokenWithCompletionBlock:completionBlock];
}

+ (NSData *)pushToken {
  return [Emarsys.push pushToken];
}

@end

@implementation RNEmarsysBridgeInApp

+ (void)pause {
  [Emarsys.inApp pause];
}

+ (void)resume {
  [Emarsys.inApp resume];
}

+ (BOOL)isPaused {
  return [Emarsys.inApp isPaused];
}

@end

@implementation RNEmarsysBridgeInbox

+ (void)fetchMessagesWithResultBlock:(RNEmarsysResultCompletion)resultBlock {
  [Emarsys.messageInbox fetchMessagesWithResultBlock:^(EMSInboxResult *inboxResult, NSError *error) {
    if (error == nil) {
      resultBlock([inboxResult.messages map:MessageMapper.toDictionary], nil);
    } else {
      resultBlock(nil, error);
    }
  }];
}

+ (void)addTag:(NSString *)tag forMessage:(NSString *)messageId completionBlock:(RNEmarsysCompletion)completionBlock {
  [Emarsys.messageInbox addTag:tag forMessage:messageId completionBlock:completionBlock];
}

+ (void)removeTag:(NSString *)tag fromMessage:(NSString *)messageId completionBlock:(RNEmarsysCompletion)completionBlock {
  [Emarsys.messageInbox removeTag:tag fromMessage:messageId completionBlock:completionBlock];
}

@end

@implementation RNEmarsysBridgePredict

+ (void)trackCartWithCartItems:(NSArray *)cartItems {
  [Emarsys.predict trackCartWithCartItems:[cartItems map:CartItemMapper.toModel]];
}

+ (void)trackPurchaseWithOrderId:(NSString *)orderId items:(NSArray *)items {
  [Emarsys.predict trackPurchaseWithOrderId:orderId items:[items map:CartItemMapper.toModel]];
}

+ (void)trackItemViewWithItemId:(NSString *)itemId {
  [Emarsys.predict trackItemViewWithItemId:itemId];
}

+ (void)trackCategoryViewWithCategoryPath:(NSString *)categoryPath {
  [Emarsys.predict trackCategoryViewWithCategoryPath:categoryPath];
}

+ (void)trackSearchWithSearchTerm:(NSString *)searchTerm {
  [Emarsys.predict trackSearchWithSearchTerm:searchTerm];
}

+ (void)trackTag:(NSString *)tag withAttributes:(NSDictionary *)attributes {
  [Emarsys.predict trackTag:tag withAttributes:attributes];
}

+ (void)recommendProductsWithLogic:(NSDictionary *)logic
                           filters:(NSArray *)filters
                             limit:(NSNumber *)limit
                  availabilityZone:(NSString *)availabilityZone
                     productsBlock:(RNEmarsysResultCompletion)productsBlock {
  [Emarsys.predict recommendProductsWithLogic:[LogicMapper toModel:logic]
                                      filters:[filters map:FilterMapper.toModel]
                                        limit:limit
                             availabilityZone:availabilityZone
                                productsBlock:^(NSArray<id<EMSProductProtocol>> *products, NSError *error) {
    if (error == nil) {
      productsBlock([products map:ProductMapper.toDictionary], nil);
    } else {
      productsBlock(nil, error);
    }
  }];
}

+ (void)trackRecommendationClick:(NSDictionary *)product {
  [Emarsys.predict trackRecommendationClick:[ProductMapper toModel:product]];
}

@end

@implementation RNEmarsysBridgeGeofence

+ (void)requestAlwaysAuthorization {
  [Emarsys.geofence requestAlwaysAuthorization];
}

+ (void)enableWithCompletionBlock:(RNEmarsysCompletion)completionBlock {
  [Emarsys.geofence enableWithCompletionBlock:completionBlock];
}

+ (void)disable {
  [Emarsys.geofence disable];
}

+ (BOOL)isEnabled {
  return [Emarsys.geofence isEnabled];
}

+ (void)setInitialEnterTriggerEnabled:(BOOL)initialEnterTriggerEnabled {
  Emarsys.geofence.initialEnterTriggerEnabled = initialEnterTriggerEnabled;
}

+ (NSArray *)registeredGeofences {
  return [Emarsys.geofence.registeredGeofences map:GeofenceMapper.toDictionary];
}

@end

@implementation RNEmarsysBridgeInlineInAppView {
  EMSInlineInAppView *_inlineInAppView;
}

- (instancetype)init {
  if (self = [super init]) {
    _inlineInAppView = [[EMSInlineInAppView alloc] init];

    __weak RNEmarsysBridgeInlineInAppView *weakSelf = self;
    _inlineInAppView.eventHandler = ^(NSString *eventName, NSDictionary<NSString *, id> *payload) {
      RNEmarsysEventHandler handler = weakSelf.eventHandler;
      if (handler) {
        handler(eventName, payload);
      }
    };
    _inlineInAppView.completionBlock = ^(NSError *error) {
      void (^block)(NSError *) = weakSelf.completionBlock;
      if (block) {
        block(error);
      }
    };
    _inlineInAppView.closeBlock = ^{
      void (^block)(void) = weakSelf.closeBlock;
      if (block) {
        block();
      }
    };
  }
  return self;
}

- (UIView *)view {
  return _inlineInAppView;
}

- (void)loadInAppWithViewId:(NSString *)viewId {
  [_inlineInAppView loadInAppWithViewId:viewId];
}

@end
