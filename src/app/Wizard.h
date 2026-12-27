#import <UIKit/UIKit.h>

@interface A5Wizard : UITableViewController <UITextFieldDelegate>
- (instancetype)initWithStep:(NSInteger)step options:(NSMutableDictionary *)options;
@end
