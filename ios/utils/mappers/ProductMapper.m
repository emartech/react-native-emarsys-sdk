#import "ProductMapper.h"

@interface RNEmarsysProduct : NSObject <EMSProductProtocol>

@property(nonatomic, readonly) NSString *productId;
@property(nonatomic, readonly) NSString *title;
@property(nonatomic, readonly) NSURL *linkUrl;
@property(nonatomic, readonly) NSDictionary<NSString *, id> *customFields;
@property(nonatomic, readonly) NSString *feature;
@property(nonatomic, readonly) NSString *cohort;
@property(nonatomic, readonly, nullable) NSURL *imageUrl;
@property(nonatomic, readonly, nullable) NSURL *zoomImageUrl;
@property(nonatomic, readonly, nullable) NSString *categoryPath;
@property(nonatomic, readonly, nullable) NSNumber *available;
@property(nonatomic, readonly, nullable) NSString *productDescription;
@property(nonatomic, readonly, nullable) NSNumber *price;
@property(nonatomic, readonly, nullable) NSNumber *msrp;
@property(nonatomic, readonly, nullable) NSString *album;
@property(nonatomic, readonly, nullable) NSString *actor;
@property(nonatomic, readonly, nullable) NSString *artist;
@property(nonatomic, readonly, nullable) NSString *author;
@property(nonatomic, readonly, nullable) NSString *brand;
@property(nonatomic, readonly, nullable) NSNumber *year;

- (instancetype)initWithDictionary:(NSDictionary *)dictionary;

@end

@implementation RNEmarsysProduct

- (instancetype)initWithDictionary:(NSDictionary *)dictionary {
  if (self = [super init]) {
    _productId = dictionary[@"productId"];
    _title = dictionary[@"title"];
    _linkUrl = [NSURL URLWithString:dictionary[@"linkUrl"]];
    _feature = dictionary[@"feature"];
    _cohort = dictionary[@"cohort"];
    _customFields = dictionary[@"customFields"];
    _imageUrl = dictionary[@"imageUrl"] != nil ? [NSURL URLWithString:dictionary[@"imageUrl"]] : nil;
    _zoomImageUrl = dictionary[@"zoomImageUrl"] != nil ? [NSURL URLWithString:dictionary[@"zoomImageUrl"]] : nil;
    _categoryPath = dictionary[@"categoryPath"];
    _available = [NSNumber numberWithBool:dictionary[@"available"]];
    _productDescription = dictionary[@"productDescription"];
    _price = dictionary[@"price"];
    _msrp = dictionary[@"msrp"];
    _album = dictionary[@"album"];
    _actor = dictionary[@"actor"];
    _artist = dictionary[@"artist"];
    _author = dictionary[@"author"];
    _brand = dictionary[@"brand"];
    _year = dictionary[@"year"];
  }
  return self;
}

@end

@implementation ProductMapper

static Mapper _toDictionary = ^NSDictionary *(id<EMSProductProtocol> product) {
  NSMutableDictionary<NSString *, NSObject *> *dictionary = [NSMutableDictionary dictionary];
  dictionary[@"productId"] = product.productId;
  dictionary[@"title"] = product.title;
  dictionary[@"linkUrl"] = product.linkUrl.absoluteString;
  dictionary[@"feature"] = product.feature;
  dictionary[@"cohort"] = product.cohort;
  dictionary[@"customFields"] = product.customFields;
  dictionary[@"imageUrl"] = product.imageUrl.absoluteString;
  dictionary[@"zoomImageUrl"] = product.zoomImageUrl.absoluteString;
  dictionary[@"categoryPath"] = product.categoryPath;
  dictionary[@"available"] = product.available;
  dictionary[@"productDescription"] = product.productDescription;
  dictionary[@"price"] = product.price;
  dictionary[@"msrp"] = product.msrp;
  dictionary[@"album"] = product.album;
  dictionary[@"actor"] = product.actor;
  dictionary[@"artist"] = product.artist;
  dictionary[@"author"] = product.author;
  dictionary[@"brand"] = product.brand;
  dictionary[@"year"] = product.year;

  return dictionary;
};

+ (Mapper)toDictionary {
  return _toDictionary;
}

+ (id<EMSProductProtocol>)toModel:(NSDictionary *)dictionary {
  if (dictionary == nil) {
    return nil;
  }

  return [[RNEmarsysProduct alloc] initWithDictionary:dictionary];
}

@end
