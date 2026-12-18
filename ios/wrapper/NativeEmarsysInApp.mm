#import <NativeEmarsys/NativeEmarsys.h>
#import "RNEmarsysBridge.h"
#import "WrapperUtils.h"

#define NAME @"NativeEmarsysInApp"

@interface NativeEmarsysInApp : NSObject <NativeEmarsysInAppSpec>

@end

@implementation NativeEmarsysInApp

RCT_EXPORT_MODULE()

- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:(const facebook::react::ObjCTurboModule::InitParams &)params {
  return std::make_shared<facebook::react::NativeEmarsysInAppSpecJSI>(params);
}

- (void)pause:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    [RNEmarsysBridgeInApp pause];
    resolve(nil);
  } @catch (NSException *exception) {
    reject(NAME, @"pause", [NSError errorWithException:exception]);
  }
}

- (void)resume:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    [RNEmarsysBridgeInApp resume];
    resolve(nil);
  } @catch (NSException *exception) {
    reject(NAME, @"resume", [NSError errorWithException:exception]);
  }
}

- (void)isPaused:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject {
  @try {
    BOOL isPaused = [RNEmarsysBridgeInApp isPaused];
    resolve(@(isPaused));
  } @catch (NSException *exception) {
    reject(NAME, @"isPaused", [NSError errorWithException:exception]);
  }
}

@end
