#import "Log.h"
#import "Runner.h"

@implementation A5Log {
    NSArray *_commands;
    UITextView *_text;
}

- (instancetype)initWithTitle:(NSString *)title commands:(NSArray *)commands {
    if ((self = [super init])) {
        self.title = title;
        _commands = [commands copy];
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.edgesForExtendedLayout = UIRectEdgeNone;
    _text = [[UITextView alloc] initWithFrame:self.view.bounds];
    _text.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _text.editable = NO;
    _text.backgroundColor = [UIColor blackColor];
    _text.textColor = [UIColor greenColor];
    _text.font = [UIFont fontWithName:@"Courier" size:15];
    [self.view addSubview:_text];
    [self runFrom:0];
}

- (void)append:(NSString *)s {
    _text.text = [_text.text stringByAppendingString:s];
    [_text scrollRangeToVisible:NSMakeRange(_text.text.length, 0)];
}

- (void)runFrom:(NSUInteger)index {
    if (index >= _commands.count) return;
    NSArray *cmd = _commands[index];
    [self append:[NSString stringWithFormat:@"> %@\n", cmd[0]]];
    A5Run(cmd, ^(NSString *s) {
        [self append:s];
    }, ^(int code) {
        [self append:[NSString stringWithFormat:@"çıkış: %d\n\n", code]];
        if (code == 0) [self runFrom:index + 1];
    });
}
@end
