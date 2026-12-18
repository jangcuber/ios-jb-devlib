#import "__NAME__RootViewController.h"
#import "DLErrorHandling.h"
#include <sys/utsname.h>

// Sections: 0 = environment (read-only info), 1 = safe dynamic-call demo, 2 = items (persisted)
typedef NS_ENUM(NSInteger, Section) { SectionEnv = 0, SectionDemo, SectionItems, SectionCount };

static NSString *const kItemsKey = @"items";

@interface __NAME__RootViewController ()
@property (nonatomic, copy) NSArray<NSArray<NSString *> *> *envRows;   // [title, value]
@property (nonatomic, copy) NSArray<NSArray<NSString *> *> *demoRows;
@property (nonatomic, strong) NSMutableArray<NSDate *> *items;
@end

@implementation __NAME__RootViewController

#pragma mark - Environment

// Where is this bundle installed? Path-based only; no private API.
static NSString *InstallKind(NSString *bundlePath) {
	if ([bundlePath hasPrefix:@"/var/jb/"] || [bundlePath hasPrefix:@"/private/var/jb/"]) return @"rootless jailbreak (/var/jb)";
	if ([bundlePath containsString:@"/.jbroot-"]) return @"roothide jailbreak (jbroot)";
	if ([bundlePath hasPrefix:@"/Applications/"]) return @"rootful jailbreak (/Applications)";
	if ([bundlePath containsString:@"/Containers/Bundle/Application/"]) return @"app container (App Store / TrollStore / sideload)";
	return @"unknown";
}

static NSString *MachineName(void) {
	struct utsname u;
	if (uname(&u) != 0) return @"?";
	return [NSString stringWithUTF8String:u.machine] ?: @"?";
}

- (void)reloadEnvironment {
	NSBundle *b = NSBundle.mainBundle;
	UIDevice *d = UIDevice.currentDevice;
	self.envRows = @[
		@[@"iOS", [NSString stringWithFormat:@"%@ %@", d.systemName, d.systemVersion]],
		@[@"Device", MachineName()],
		@[@"Bundle ID", b.bundleIdentifier ?: @"?"],
		@[@"Version", [b objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"?"],
		@[@"Install", InstallKind(b.bundlePath)],
		@[@"Bundle path", b.bundlePath],
		@[@"Home", NSHomeDirectory()],
	];
}

- (void)runDemo {
	NSMutableArray *rows = [NSMutableArray array];
	NSError *err = nil;
	// 1) existing public class + selector -> works
	id dev = DLInvokeClass(@"UIDevice", @"currentDevice", nil, &err);
	id name = dev ? DLInvoke(dev, @"model", nil, &err) : nil;
	[rows addObject:@[@"UIDevice.currentDevice.model", name ? [name description] : err.localizedDescription]];
	// 2) missing class -> NSError, no crash
	err = nil;
	id missing = DLInvokeClass(@"DLDoesNotExist", @"sharedInstance", nil, &err);
	[rows addObject:@[@"missing class", missing ? @"?!" : err.localizedDescription]];
	// 3) missing selector -> NSError, no crash
	err = nil;
	id badSel = DLInvoke(UIDevice.currentDevice, @"definitelyNotASelector", nil, &err);
	[rows addObject:@[@"missing selector", badSel ? @"?!" : err.localizedDescription]];
	// 4) exception inside a guarded block -> caught + logged
	err = nil;
	BOOL ok = DLTry(@"demo.outOfBounds", ^{
		NSArray *a = @[];
		(void)[a objectAtIndex:3];
	}, &err);
	[rows addObject:@[@"@[] objectAtIndex:3", ok ? @"?!" : err.localizedDescription]];
	self.demoRows = rows;
}

#pragma mark - Lifecycle

- (void)viewDidLoad {
	[super viewDidLoad];
	self.title = @"__NAME__";
	self.navigationItem.leftBarButtonItem = self.editButtonItem;
	self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd
	                                                                                       target:self action:@selector(addItem:)];
	NSArray *saved = [NSUserDefaults.standardUserDefaults arrayForKey:kItemsKey];
	self.items = [NSMutableArray array];
	for (id o in saved) if ([o isKindOfClass:NSDate.class]) [self.items addObject:o];
	[self reloadEnvironment];
	[self runDemo];
}

- (void)persist {
	[NSUserDefaults.standardUserDefaults setObject:self.items forKey:kItemsKey];
}

- (void)addItem:(id)sender {
	[self.items insertObject:[NSDate date] atIndex:0];
	[self persist];
	[self.tableView insertRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:0 inSection:SectionItems]]
	                      withRowAnimation:UITableViewRowAnimationAutomatic];
}

#pragma mark - Table

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return SectionCount; }

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
	switch (section) {
		case SectionEnv: return @"Environment";
		case SectionDemo: return @"error-handling demo";
		default: return @"Items";
	}
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
	switch (section) {
		case SectionEnv: return (NSInteger)self.envRows.count;
		case SectionDemo: return (NSInteger)self.demoRows.count;
		default: return (NSInteger)self.items.count;
	}
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)ip {
	static NSString *const kCell = @"cell";
	UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:kCell];
	if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:kCell];
	cell.detailTextLabel.numberOfLines = 0;
	cell.detailTextLabel.textColor = UIColor.secondaryLabelColor;
	cell.selectionStyle = UITableViewCellSelectionStyleNone;
	if (ip.section == SectionItems) {
		cell.textLabel.text = [NSDateFormatter localizedStringFromDate:self.items[(NSUInteger)ip.row]
		                                                     dateStyle:NSDateFormatterMediumStyle
		                                                     timeStyle:NSDateFormatterMediumStyle];
		cell.detailTextLabel.text = nil;
	} else {
		NSArray<NSString *> *row = (ip.section == SectionEnv ? self.envRows : self.demoRows)[(NSUInteger)ip.row];
		cell.textLabel.text = row[0];
		cell.detailTextLabel.text = row[1];
	}
	return cell;
}

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)ip {
	return ip.section == SectionItems;
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)style
                                            forRowAtIndexPath:(NSIndexPath *)ip {
	if (style != UITableViewCellEditingStyleDelete || ip.section != SectionItems) return;
	[self.items removeObjectAtIndex:(NSUInteger)ip.row];
	[self persist];
	[tableView deleteRowsAtIndexPaths:@[ip] withRowAnimation:UITableViewRowAnimationAutomatic];
}

@end
