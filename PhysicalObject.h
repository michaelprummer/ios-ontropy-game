// Copyright (c) 2013 Michael Prummer. MIT License.
//  PhysicalObject.h
@interface PhysicalObject : NSObject
@property (nonatomic) CGRect frame;
@property (nonatomic) CGPoint center;
@property (nonatomic) CGPoint initalSpawnPoint;
- (id)initWithRect:(CGRect)frame_;
- (id)initWithCenter:(CGPoint)center_ andSize:(CGSize)size;
@end
