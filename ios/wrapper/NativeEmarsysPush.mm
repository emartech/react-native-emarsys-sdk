#import <NativeEmarsys/NativeEmarsys.h>
#import "RNEmarsysBridge.h"
#import "StringUtils.h"
#import "WrapperUtils.h"

#define NAME @"NativeEmarsysPush"

@interface NativeEmarsysPush : NSObject <NativeEmarsysPushSpec>

@end

@implementation NativeEmarsysPush

RCT_EXPORT_MODULE()

- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:(const facebook::react::ObjCTurboModule::InitParams &)params {
  return std::make_shared<facebook::react::NativeEmarsysPushSpecJSI>(params);
}

- (void)setPushToken:(NSString *)pushToken resolve:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    [RNEmarsysBridgePush setPushToken:[pushToken deviceTokenData] completionBlock:^(NSError *error) {
      if (error == nil) {
        resolve(nil);
      } else {
        reject(NAME, @"setPushToken", error);
      }
    }];
  } @catch (NSException *exception) {
    reject(NAME, @"setPushToken", [NSError errorWithException:exception]);
  }
}

- (void)clearPushToken:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    [RNEmarsysBridgePush clearPushTokenWithCompletionBlock:^(NSError *error) {
      if (error == nil) {
        resolve(nil);
      } else {
        reject(NAME, @"clearPushToken", error);
      }
    }];
  } @catch (NSException *exception) {
    reject(NAME, @"clearPushToken", [NSError errorWithException:exception]);
  }
}

- (void)getPushToken:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    NSString *pushToken = [[RNEmarsysBridgePush pushToken] deviceTokenString];
    resolve(pushToken);
  } @catch (NSException *exception) {
    reject(NAME, @"getPushToken", [NSError errorWithException:exception]);
  }
}

@end
