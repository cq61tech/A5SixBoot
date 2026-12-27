#import "Wizard.h"
#import "Log.h"
#import "Runner.h"
#import "Style.h"

enum { StepMode, StepSource, StepPartition, StepOptions, StepCheck };

static NSString * const kMedia = @"/var/mobile/Media/A5SixBoot";

@implementation A5Wizard {
    NSInteger _step;
    NSMutableDictionary *_o;
    NSArray *_versions;
    NSArray *_files;
    NSMutableString *_report;
    BOOL _passed, _ackData, _ackPass;
}

- (instancetype)initWithStep:(NSInteger)step options:(NSMutableDictionary *)options {
    if ((self = [super initWithStyle:UITableViewStyleGrouped])) {
        _step = step;
        _o = options;
    }
    return self;
}

- (BOOL)dual {
    return [_o[@"mode"] isEqualToString:@"dualboot"];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    NSArray *titles = @[@"Çalışma Modu", @"Hedef ve Kaynak", @"Bölümleme", @"Yapılandırma", @"Ön Kontrol"];
    self.title = titles[_step];
    A5StyleTable(self.tableView);
    _versions = @[@"6.1.3", @"6.1.2", @"6.1", @"6.0.1", @"6.0"];
    NSArray *all = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:kMedia error:NULL];
    _files = [all filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"self ENDSWITH '.ipsw' OR self ENDSWITH '.plist'"]] ?: @[];
    NSString *nextTitle = _step == StepCheck ? @"Çalıştır" : @"İleri";
    UIBarButtonItem *back = [[UIBarButtonItem alloc] initWithTitle:@"Geri" style:UIBarButtonItemStyleBordered target:self action:@selector(back)];
    UIBarButtonItem *space = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:NULL];
    UIBarButtonItem *next = [[UIBarButtonItem alloc] initWithTitle:nextTitle style:UIBarButtonItemStyleDone target:self action:@selector(next)];
    self.toolbarItems = @[back, space, next];
    if (_step == StepCheck) [self runPlan];
    [self refresh];
}

- (NSArray *)planArguments {
    return @[@"plan-dry-run", _o[@"mode"], [_o[@"system"] stringValue], [_o[@"data"] stringValue],
             [_o[@"jailbreak"] stringValue], [_o[@"hacktivate"] stringValue], [_o[@"verbose"] stringValue], _o[@"bootargs"]];
}

- (void)runPlan {
    _report = [NSMutableString string];
    A5Run([self planArguments], ^(NSString *s) {
        [_report appendString:s];
        [self.tableView reloadData];
    }, ^(int code) {
        _passed = code == 0;
        if (code != 0) [_report appendFormat:@"çıkış: %d", code];
        [self.tableView reloadData];
        [self refresh];
    });
}

- (void)refresh {
    UIBarButtonItem *next = self.toolbarItems.lastObject;
    if (_step == StepSource) next.enabled = _o[@"file"] != nil;
    if (_step == StepCheck) next.enabled = _passed && _ackData && _ackPass;
}

- (void)back {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)next {
    [self.view endEditing:YES];
    if (_step == StepCheck) {
        UIAlertController *a = [UIAlertController alertControllerWithTitle:@"DRY_RUN" message:@"Salt okunur kontrol çalıştırılacak." preferredStyle:UIAlertControllerStyleAlert];
        [a addAction:[UIAlertAction actionWithTitle:@"Vazgeç" style:UIAlertActionStyleCancel handler:nil]];
        [a addAction:[UIAlertAction actionWithTitle:@"Çalıştır" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
            NSString *path = [kMedia stringByAppendingPathComponent:_o[@"file"]];
            NSArray *cmds = @[@[@"inspect-ipsw", path, _o[@"version"]], @[@"inspect-disks"], [self planArguments]];
            [self.navigationController pushViewController:[[A5Log alloc] initWithTitle:@"Canlı Log" commands:cmds] animated:YES];
        }]];
        [self presentViewController:a animated:YES completion:nil];
        return;
    }
    NSInteger step = _step + 1;
    if (step == StepPartition && ![self dual]) step++;
    [self.navigationController pushViewController:[[A5Wizard alloc] initWithStep:step options:_o] animated:YES];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)t {
    return (_step == StepSource || _step == StepCheck) ? 2 : 1;
}

- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s {
    switch (_step) {
        case StepMode: return 2;
        case StepSource: return s == 0 ? _versions.count : MAX(_files.count, (NSUInteger)1);
        case StepPartition: return 2;
        case StepOptions: return 4;
        default: return s == 0 ? 1 : 2;
    }
}

- (NSString *)tableView:(UITableView *)t titleForHeaderInSection:(NSInteger)s {
    if (_step == StepSource) return s == 0 ? @"iOS Sürümü" : kMedia;
    if (_step == StepCheck) return s == 0 ? @"Rapor" : @"Onaylar";
    return nil;
}

- (CGFloat)tableView:(UITableView *)t heightForRowAtIndexPath:(NSIndexPath *)p {
    return (_step == StepCheck && p.section == 0) ? 240.0f : 52.0f;
}

- (UISwitch *)switchWithTag:(NSInteger)tag on:(BOOL)on {
    UISwitch *s = [[UISwitch alloc] init];
    s.tag = tag;
    s.on = on;
    [s addTarget:self action:@selector(toggled:) forControlEvents:UIControlEventValueChanged];
    return s;
}

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)p {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    A5StyleCell(c);
    NSInteger r = p.row;
    if (_step == StepMode) {
        c.textLabel.text = r == 0 ? @"Yeniden Bölümlemeli Dual-Boot" : @"Sadece RAM'den Boot";
        if ([self dual] == (r == 0)) c.accessoryType = UITableViewCellAccessoryCheckmark;
    } else if (_step == StepSource) {
        BOOL isVersion = p.section == 0;
        if (!isVersion && !_files.count) {
            c.textLabel.text = @"Dosya yok";
        } else {
            NSString *value = isVersion ? _versions[r] : _files[r];
            c.textLabel.text = value;
            if ([_o[isVersion ? @"version" : @"file"] isEqualToString:value]) c.accessoryType = UITableViewCellAccessoryCheckmark;
        }
    } else if (_step == StepPartition) {
        NSString *key = r == 0 ? @"system" : @"data";
        c.textLabel.text = [NSString stringWithFormat:@"%@  %@ MB", r == 0 ? @"iOS 6 Sistem" : @"iOS 6 Data", _o[key]];
        UIStepper *st = [[UIStepper alloc] init];
        st.minimumValue = r == 0 ? 1280 : 1024;
        st.maximumValue = r == 0 ? 3072 : 8192;
        st.stepValue = 256;
        st.value = [_o[key] doubleValue];
        st.tag = r;
        [st addTarget:self action:@selector(stepped:) forControlEvents:UIControlEventValueChanged];
        c.accessoryView = st;
    } else if (_step == StepOptions) {
        if (r < 3) {
            NSArray *names = @[@"Jailbreak", @"Hacktivate (deneysel)", @"Verbose boot (-v)"];
            NSArray *keys = @[@"jailbreak", @"hacktivate", @"verbose"];
            c.textLabel.text = names[r];
            c.accessoryView = [self switchWithTag:r on:[_o[keys[r]] boolValue]];
        } else {
            c.textLabel.text = @"boot-args";
            UITextField *f = [[UITextField alloc] initWithFrame:CGRectMake(0, 0, MIN(340.0f, t.bounds.size.width - 130.0f), 30)];
            f.borderStyle = UITextBorderStyleRoundedRect;
            f.autocorrectionType = UITextAutocorrectionTypeNo;
            f.autocapitalizationType = UITextAutocapitalizationTypeNone;
            f.text = _o[@"bootargs"];
            f.delegate = self;
            [f addTarget:self action:@selector(typed:) forControlEvents:UIControlEventEditingChanged];
            c.accessoryView = f;
        }
    } else if (p.section == 1) {
        c.textLabel.font = [UIFont boldSystemFontOfSize:13];
        c.textLabel.numberOfLines = 0;
        c.textLabel.text = r == 0 ? @"Bölümleme veri kaybına yol açabilir" : @"iOS 6'da parola koyma, cihazı sıfırlama";
        c.accessoryView = [self switchWithTag:10 + r on:r == 0 ? _ackData : _ackPass];
    } else {
        c.textLabel.font = [UIFont fontWithName:@"Courier" size:14];
        c.textLabel.numberOfLines = 0;
        c.textLabel.text = _report;
    }
    return c;
}

- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)p {
    [t deselectRowAtIndexPath:p animated:YES];
    if (_step == StepMode) {
        _o[@"mode"] = p.row == 0 ? @"dualboot" : @"ram";
    } else if (_step == StepSource) {
        if (p.section == 0) _o[@"version"] = _versions[p.row];
        else if (_files.count) _o[@"file"] = _files[p.row];
    } else {
        return;
    }
    [t reloadData];
    [self refresh];
}

- (void)toggled:(UISwitch *)s {
    if (s.tag == 10) _ackData = s.on;
    else if (s.tag == 11) _ackPass = s.on;
    else _o[@[@"jailbreak", @"hacktivate", @"verbose"][s.tag]] = @(s.on ? 1 : 0);
    [self refresh];
}

- (void)stepped:(UIStepper *)s {
    _o[s.tag == 0 ? @"system" : @"data"] = @((int)s.value);
    [self.tableView reloadData];
}

- (void)typed:(UITextField *)f {
    _o[@"bootargs"] = f.text ?: @"";
}

- (BOOL)textFieldShouldReturn:(UITextField *)f {
    [f resignFirstResponder];
    return YES;
}
@end
