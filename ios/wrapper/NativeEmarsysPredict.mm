#import <NativeEmarsys/NativeEmarsys.h>
#import "RNEmarsysBridge.h"
#import "WrapperUtils.h"

#define NAME @"NativeEmarsysPredict"

@interface NativeEmarsysPredict : NSObject <NativeEmarsysPredictSpec>

@end

@implementation NativeEmarsysPredict

RCT_EXPORT_MODULE()

- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:(const facebook::react::ObjCTurboModule::InitParams &)params {
  return std::make_shared<facebook::react::NativeEmarsysPredictSpecJSI>(params);
}

- (void)trackCart:(NSArray *)items resolve:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    [RNEmarsysBridgePredict trackCartWithCartItems:items];
    resolve(nil);
  } @catch (NSException *exception) {
    reject(NAME, @"trackCart", [NSError errorWithException:exception]);
  }
}

- (void)trackPurchase:(NSString *)orderId items:(NSArray *)items
  resolve:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    [RNEmarsysBridgePredict trackPurchaseWithOrderId:orderId items:items];
    resolve(nil);
  } @catch (NSException *exception) {
    reject(NAME, @"trackPurchase", [NSError errorWithException:exception]);
  }
}

- (void)trackItemView:(NSString *)itemId resolve:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    [RNEmarsysBridgePredict trackItemViewWithItemId:itemId];
    resolve(nil);
  } @catch (NSException *exception) {
    reject(NAME, @"trackItemView", [NSError errorWithException:exception]);
  }
}

- (void)trackCategoryView:(NSString *)categoryPath resolve:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    [RNEmarsysBridgePredict trackCategoryViewWithCategoryPath:categoryPath];
    resolve(nil);
  } @catch (NSException *exception) {
    reject(NAME, @"trackCategoryView", [NSError errorWithException:exception]);
  }
}

- (void)trackSearchTerm:(NSString *)searchTerm resolve:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    [RNEmarsysBridgePredict trackSearchWithSearchTerm:searchTerm];
    resolve(nil);
  } @catch (NSException *exception) {
    reject(NAME, @"trackSearchTerm", [NSError errorWithException:exception]);
  }
}

- (void)trackTag:(NSString *)tag attributes:(NSDictionary * _Nullable)attributes
  resolve:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    [RNEmarsysBridgePredict trackTag:tag withAttributes:attributes];
    resolve(nil);
  } @catch (NSException *exception) {
    reject(NAME, @"trackTag", [NSError errorWithException:exception]);
  }
}

- (void)recommendProducts:(NSDictionary *)logic filters:(NSArray * _Nullable)filters
  limit:(NSNumber *)limit availabilityZone:(NSString * _Nullable)availabilityZone
  resolve:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    [RNEmarsysBridgePredict recommendProductsWithLogic:logic
      filters:filters limit:limit availabilityZone:availabilityZone
      productsBlock:^(NSArray *products, NSError *error) {
      if (error == nil) {
        resolve(products);
      } else {
        reject(NAME, @"recommendProducts", error);
      }
    }];
  } @catch (NSException *exception) {
    reject(NAME, @"recommendProducts", [NSError errorWithException:exception]);
  }
}

- (void)trackRecommendationClick:(NSDictionary *)product
  resolve:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    [RNEmarsysBridgePredict trackRecommendationClick:product];
    resolve(nil);
  } @catch (NSException *exception) {
    reject(NAME, @"trackRecommendationClick", [NSError errorWithException:exception]);
  }
}

@end
