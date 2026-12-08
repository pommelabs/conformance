#import "ViewController.h"

// A feed to measure how fast a simulator draws a busy, scrolling screen:
// 200 cards, each with a rounded, shadowed background, a gradient avatar
// and two labels, under a blurred header whose progress bar animates on
// every frame. From the 60th frame the feed scrolls itself 6 points a
// frame for 240 frames (as a fling would, but the same on every run),
// then stays still.

static const NSInteger kRows = 200;

@interface BenchCell : UITableViewCell
@property (nonatomic, strong) UIView *card;
@property (nonatomic, strong) CAGradientLayer *avatar;
@property (nonatomic, strong) UILabel *title;
@property (nonatomic, strong) UILabel *detail;
@end

@implementation BenchCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.selectionStyle = UITableViewCellSelectionStyleNone;

        _card = [[UIView alloc] init];
        _card.backgroundColor = [UIColor whiteColor];
        _card.layer.cornerRadius = 14;
        _card.layer.shadowColor = [UIColor blackColor].CGColor;
        _card.layer.shadowOpacity = 0.12;
        _card.layer.shadowRadius = 6;
        _card.layer.shadowOffset = CGSizeMake(0, 2);
        [self.contentView addSubview:_card];

        _avatar = [CAGradientLayer layer];
        _avatar.cornerRadius = 22;
        _avatar.masksToBounds = YES;
        _avatar.startPoint = CGPointMake(0, 0);
        _avatar.endPoint = CGPointMake(1, 1);
        [_card.layer addSublayer:_avatar];

        _title = [[UILabel alloc] init];
        _title.font = [UIFont boldSystemFontOfSize:17];
        _title.textColor = [UIColor labelColor];
        [_card addSubview:_title];

        _detail = [[UILabel alloc] init];
        _detail.font = [UIFont systemFontOfSize:14];
        _detail.textColor = [UIColor secondaryLabelColor];
        _detail.numberOfLines = 2;
        [_card addSubview:_detail];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGRect b = self.contentView.bounds;
    self.card.frame = CGRectInset(b, 16, 6);
    CGFloat w = self.card.bounds.size.width;
    self.avatar.frame = CGRectMake(14, 14, 44, 44);
    self.title.frame = CGRectMake(70, 12, w - 84, 22);
    self.detail.frame = CGRectMake(70, 36, w - 84, 40);
}

- (void)showRow:(NSInteger)row {
    CGFloat hue = (CGFloat)(row % 12) / 12.0;
    self.avatar.colors = @[
        (id)[UIColor colorWithHue:hue saturation:0.7 brightness:0.95 alpha:1].CGColor,
        (id)[UIColor colorWithHue:fmod(hue + 0.15, 1.0) saturation:0.8 brightness:0.7 alpha:1].CGColor,
    ];
    self.title.text = [NSString stringWithFormat:@"Card %ld", (long)row + 1];
    self.detail.text = [NSString stringWithFormat:@"Row %ld of %ld. A two-line description that wraps, so text layout is part of every card.", (long)row + 1, (long)kRows];
}

@end

@interface ViewController () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UITableView *table;
@property (nonatomic, strong) UIView *progress;
@property (nonatomic, strong) CADisplayLink *link;
@property (nonatomic) NSInteger ticks;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.94 green:0.94 blue:0.96 alpha:1];

    self.table = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    self.table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.table.backgroundColor = [UIColor clearColor];
    self.table.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.table.rowHeight = 96;
    self.table.contentInset = UIEdgeInsetsMake(60, 0, 0, 0);
    self.table.dataSource = self;
    self.table.delegate = self;
    [self.table registerClass:[BenchCell class] forCellReuseIdentifier:@"card"];
    [self.view addSubview:self.table];

    UIVisualEffectView *header = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial]];
    header.frame = CGRectMake(0, 0, self.view.bounds.size.width, 120);
    header.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.view addSubview:header];

    UILabel *heading = [[UILabel alloc] initWithFrame:CGRectMake(20, 66, 300, 34)];
    heading.text = @"Feed";
    heading.font = [UIFont boldSystemFontOfSize:30];
    [header.contentView addSubview:heading];

    UIView *track = [[UIView alloc] initWithFrame:CGRectMake(20, 108, self.view.bounds.size.width - 40, 4)];
    track.backgroundColor = [UIColor colorWithWhite:0 alpha:0.1];
    track.layer.cornerRadius = 2;
    [header.contentView addSubview:track];
    self.progress = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, 4)];
    self.progress.backgroundColor = [UIColor systemBlueColor];
    self.progress.layer.cornerRadius = 2;
    [track addSubview:self.progress];

    self.link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick:)];
    [self.link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
}

- (void)tick:(CADisplayLink *)link {
    self.ticks += 1;
    CGFloat width = self.progress.superview.bounds.size.width;
    CGFloat t = (CGFloat)(self.ticks % 120) / 120.0;
    self.progress.frame = CGRectMake(0, 0, width * t, 4);
    if (self.ticks > 60 && self.ticks <= 300) {
        CGPoint offset = self.table.contentOffset;
        offset.y += 6;
        self.table.contentOffset = offset;
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return kRows;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    BenchCell *cell = [tableView dequeueReusableCellWithIdentifier:@"card" forIndexPath:indexPath];
    [cell showRow:indexPath.row];
    return cell;
}

@end
