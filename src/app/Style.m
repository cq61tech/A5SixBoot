#import "Style.h"

static UIColor *rgb(CGFloat r, CGFloat g, CGFloat b) {
    return [UIColor colorWithRed:r / 255.0f green:g / 255.0f blue:b / 255.0f alpha:1.0f];
}

UIColor *A5Pinstripe(void) {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(7, 4), YES, 0);
    [rgb(197, 204, 212) setFill];
    UIRectFill(CGRectMake(0, 0, 7, 4));
    [rgb(203, 210, 216) setFill];
    UIRectFill(CGRectMake(0, 0, 2, 4));
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return [UIColor colorWithPatternImage:img];
}

UIImage *A5Gradient(UIColor *top, UIColor *bottom, CGFloat radius) {
    CGRect r = CGRectMake(0, 0, radius * 2 + 1, 44);
    UIGraphicsBeginImageContextWithOptions(r.size, NO, 0);
    CGContextRef c = UIGraphicsGetCurrentContext();
    [[UIBezierPath bezierPathWithRoundedRect:r cornerRadius:radius] addClip];
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    NSArray *colors = @[(__bridge id)top.CGColor, (__bridge id)bottom.CGColor];
    CGGradientRef g = CGGradientCreateWithColors(space, (__bridge CFArrayRef)colors, NULL);
    CGContextDrawLinearGradient(c, g, CGPointZero, CGPointMake(0, 44), 0);
    CGContextSetRGBFillColor(c, 1, 1, 1, 0.18f);
    CGContextFillRect(c, CGRectMake(0, 0, r.size.width, 22));
    CGGradientRelease(g);
    CGColorSpaceRelease(space);
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return [img resizableImageWithCapInsets:UIEdgeInsetsMake(0, radius, 0, radius)];
}

UIButton *A5Button(NSString *title, id target, SEL action) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    [b setTitle:title forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    b.titleLabel.shadowOffset = CGSizeMake(0, -1);
    [b setTitleShadowColor:[UIColor darkGrayColor] forState:UIControlStateNormal];
    [b setBackgroundImage:A5Gradient(rgb(110, 160, 235), rgb(30, 80, 180), 8) forState:UIControlStateNormal];
    [b setBackgroundImage:A5Gradient(rgb(60, 100, 170), rgb(20, 55, 130), 8) forState:UIControlStateHighlighted];
    [b addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    return b;
}

void A5StyleCell(UITableViewCell *cell) {
    cell.backgroundView = [[UIImageView alloc] initWithImage:A5Gradient(rgb(255, 255, 255), rgb(232, 234, 238), 0)];
    cell.textLabel.backgroundColor = [UIColor clearColor];
    cell.textLabel.font = [UIFont boldSystemFontOfSize:17];
    cell.textLabel.shadowColor = [UIColor whiteColor];
    cell.textLabel.shadowOffset = CGSizeMake(0, 1);
    cell.detailTextLabel.backgroundColor = [UIColor clearColor];
}

void A5StyleTable(UITableView *table) {
    UIView *v = [[UIView alloc] init];
    v.backgroundColor = A5Pinstripe();
    table.backgroundView = v;
}
