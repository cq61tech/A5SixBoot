#import "Home.h"
#import "Log.h"
#import "Runner.h"
#import "Style.h"
#import "Wizard.h"

@implementation A5Home {
    UITextView *_status;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"A5SixBoot";
    self.edgesForExtendedLayout = UIRectEdgeNone;
    self.view.backgroundColor = A5Pinstripe();
    CGFloat w = self.view.bounds.size.width;
    _status = [[UITextView alloc] initWithFrame:CGRectMake(20, 16, w - 40, 210)];
    _status.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    _status.editable = NO;
    _status.font = [UIFont boldSystemFontOfSize:17];
    [self.view addSubview:_status];
    NSArray *buttons = @[A5Button(@"Sihirbazı Başlat", self, @selector(start)),
                         A5Button(@"Disk Raporu", self, @selector(disks))];
    CGFloat y = 240;
    for (UIButton *b in buttons) {
        b.frame = CGRectMake(20, y, w - 40, 48);
        b.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        [self.view addSubview:b];
        y += 60;
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setToolbarHidden:YES animated:animated];
    _status.text = @"";
    A5Run(@[@"status"], ^(NSString *s) {
        _status.text = [_status.text stringByAppendingString:s];
    }, ^(int code) {
        if (code != 0) _status.text = [_status.text stringByAppendingFormat:@"Helper hatası: %d", code];
    });
}

- (void)start {
    NSMutableDictionary *o = [@{@"mode": @"dualboot", @"version": @"6.1.3", @"system": @1536, @"data": @2048,
                               @"jailbreak": @0, @"hacktivate": @0, @"verbose": @0, @"bootargs": @""} mutableCopy];
    [self.navigationController setToolbarHidden:NO animated:YES];
    [self.navigationController pushViewController:[[A5Wizard alloc] initWithStep:0 options:o] animated:YES];
}

- (void)disks {
    A5Log *log = [[A5Log alloc] initWithTitle:@"Disk Raporu" commands:@[@[@"inspect-disks"]]];
    [self.navigationController pushViewController:log animated:YES];
}
@end
