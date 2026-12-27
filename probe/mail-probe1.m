// mail-probe1 <framework|none>: loads one framework, asks for the named selectors, then calls the ones found.
#import <AppKit/AppKit.h>
#import <objc/runtime.h>
#import <dlfcn.h>

static void who(Class c, SEL s, BOOL isClass) {
  Method m = isClass ? class_getClassMethod(c, s) : class_getInstanceMethod(c, s);
  Dl_info i = {0};
  dladdr((void *)method_getImplementation(m), &i);
  const char *p = i.dli_fname ? strrchr(i.dli_fname, '/') : NULL;
  printf("  types %s image %s\n", method_getTypeEncoding(m), p ? p + 1 : "?");
}

static NSString *fontDesc(NSFont *f) {
  NSDictionary *t = [f.fontDescriptor objectForKey:NSFontTraitsAttribute];
  CGFloat s = f.pointSize;
  NSMutableString *r = [NSMutableString stringWithFormat:@"size %g weight %g sym 0x%x", s, [t[NSFontWeightTrait] doubleValue], (unsigned)f.fontDescriptor.symbolicTraits];
  if ([f isEqual:[NSFont systemFontOfSize:s]]) [r appendString:@" =system"];
  if ([f isEqual:[NSFont boldSystemFontOfSize:s]]) [r appendString:@" =bold"];
  CGFloat w[] = {NSFontWeightRegular, NSFontWeightMedium, NSFontWeightSemibold, NSFontWeightBold, NSFontWeightLight, NSFontWeightHeavy};
  const char *wn[] = {"regular", "medium", "semibold", "bold", "light", "heavy"};
  for (int k = 0; k < 6; k++) {
    if ([f isEqual:[NSFont systemFontOfSize:s weight:w[k]]]) [r appendFormat:@" =systemWeight-%s", wn[k]];
    if ([f isEqual:[NSFont monospacedDigitSystemFontOfSize:s weight:w[k]]]) [r appendFormat:@" =monoDigit-%s", wn[k]];
  }
  if ([f isEqual:[NSFont controlContentFontOfSize:s]]) [r appendString:@" =controlContent"];
  if ([f isEqual:[NSFont messageFontOfSize:s]]) [r appendString:@" =message"];
  if ([f isEqual:[NSFont labelFontOfSize:s]]) [r appendString:@" =label"];
  if ([f isEqual:[NSFont userFontOfSize:s]]) [r appendString:@" =user"];
  NSFontTextStyle st[] = {NSFontTextStyleLargeTitle, NSFontTextStyleTitle1, NSFontTextStyleTitle2, NSFontTextStyleTitle3, NSFontTextStyleHeadline, NSFontTextStyleSubheadline, NSFontTextStyleBody, NSFontTextStyleCallout, NSFontTextStyleFootnote, NSFontTextStyleCaption1, NSFontTextStyleCaption2};
  const char *sn[] = {"largeTitle", "title1", "title2", "title3", "headline", "subheadline", "body", "callout", "footnote", "caption1", "caption2"};
  for (int k = 0; k < 11; k++) {
    NSFont *p = [NSFont preferredFontForTextStyle:st[k] options:@{}];
    if ([f isEqual:p]) [r appendFormat:@" =style-%s", sn[k]];
  }
  return r;
}

static NSString *comps(NSColor *c, NSAppearanceName a) {
  __block NSString *r = @"none";
  [[NSAppearance appearanceNamed:a] performAsCurrentDrawingAppearance:^{
    NSColor *s = [c colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
    if (s) r = [NSString stringWithFormat:@"%.3f %.3f %.3f %.3f", s.redComponent, s.greenComponent, s.blueComponent, s.alphaComponent];
  }];
  return r;
}

static void colorDesc(NSColor *c) {
  NSString *names[] = {@"labelColor", @"secondaryLabelColor", @"tertiaryLabelColor", @"quaternaryLabelColor", @"quinaryLabelColor", @"systemGrayColor", @"disabledControlTextColor", @"placeholderTextColor", @"headerTextColor", @"controlTextColor", @"textColor"};
  printf("  type %ld", (long)c.type);
  for (int k = 0; k < 11; k++) {
    SEL s = NSSelectorFromString(names[k]);
    if ([NSColor respondsToSelector:s] && [c isEqual:[NSColor performSelector:s]]) printf(" =%s", names[k].UTF8String);
  }
  printf("\n");
  NSAppearanceName a[] = {NSAppearanceNameAqua, NSAppearanceNameDarkAqua, NSAppearanceNameVibrantLight, NSAppearanceNameVibrantDark, NSAppearanceNameAccessibilityHighContrastAqua, NSAppearanceNameAccessibilityHighContrastDarkAqua};
  const char *an[] = {"aqua", "dark", "vibLight", "vibDark", "hcAqua", "hcDark"};
  for (int k = 0; k < 6; k++)
    printf("  %s: it %s | tertiary %s | secondary %s\n", an[k], comps(c, a[k]).UTF8String, comps(NSColor.tertiaryLabelColor, a[k]).UTF8String, comps(NSColor.secondaryLabelColor, a[k]).UTF8String);
}

static void imageDesc(const char *tag, NSImage *i, NSString *name) {
  if (!i) { printf("  %s: nil\n", tag); return; }
  NSString *d = i.accessibilityDescription;
  printf("  %s: size %g %g template %d desc %s", tag, i.size.width, i.size.height, i.isTemplate, !d ? "nil" : [d isEqual:name] ? "=name" : d.length ? "other" : "empty");
  NSImageSymbolConfiguration *c = i.symbolConfiguration;
  printf(" config %s", c ? "set" : "nil");
  NSImageSymbolScale sc[] = {NSImageSymbolScaleSmall, NSImageSymbolScaleMedium, NSImageSymbolScaleLarge};
  for (int k = 0; k < 3; k++) if ([c isEqual:[NSImageSymbolConfiguration configurationWithScale:sc[k]]]) printf(" =scale%ld", (long)sc[k]);
  for (int p = 9; p <= 30; p++) for (int k = 0; k < 3; k++) {
    CGFloat w[] = {NSFontWeightRegular, NSFontWeightSemibold, NSFontWeightBold};
    for (int j = 0; j < 3; j++)
      if ([c isEqual:[NSImageSymbolConfiguration configurationWithPointSize:p weight:w[j] scale:sc[k]]]) printf(" =point%d-w%d-scale%ld", p, j, (long)sc[k]);
  }
  printf("\n");
}

static NSString *item(id o, NSView *a, NSView *b, NSView *sup) {
  if (!o) return @"nil";
  if (o == a) return @"self";
  if (o == b) return @"arg";
  if (o == sup) return @"super";
  if ([o isKindOfClass:[NSLayoutGuide class]]) return [NSString stringWithFormat:@"guideOf-%@", item([(NSLayoutGuide *)o owningView], a, b, sup)];
  return @"other";
}

static void constraints(const char *tag, NSArray *cs, NSView *a, NSView *b, NSView *sup) {
  for (NSLayoutConstraint *c in cs)
    printf("    %s %s.%ld %ld %s.%ld x%g %+g prio %g active %d id %s\n", tag, item(c.firstItem, a, b, sup).UTF8String, (long)c.firstAttribute, (long)c.relation, item(c.secondItem, a, b, sup).UTF8String, (long)c.secondAttribute, c.multiplier, c.constant, c.priority, c.isActive, c.identifier ? "set" : "nil");
}

static void pin(int kind, const char *types) {
  NSView *sup = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 200, 100)];
  NSView *a = [[NSView alloc] initWithFrame:NSMakeRect(10, 20, 30, 40)];
  NSView *b = [[NSView alloc] initWithFrame:NSMakeRect(1, 2, 3, 4)];
  const char *kn[] = {"argIsSuper", "siblings", "argIsChild", "unrelated", "argNil"};
  NSView *arg = b;
  if (kind == 0) { [b addSubview:a]; [sup addSubview:b]; }
  if (kind == 1) { [sup addSubview:a]; [sup addSubview:b]; }
  if (kind == 2) { [sup addSubview:a]; [a addSubview:b]; }
  if (kind == 4) { [sup addSubview:a]; arg = nil; }
  printf("  pin %s: before tamic self %d arg %d\n", kn[kind], a.translatesAutoresizingMaskIntoConstraints, b.translatesAutoresizingMaskIntoConstraints);
  @try {
    SEL s = NSSelectorFromString(@"mf_pinToView:");
    IMP imp = [a methodForSelector:s];
    if (types[0] == 'v') ((void (*)(id, SEL, id))imp)(a, s, arg);
    else if (types[0] == '@') {
      id r = ((id (*)(id, SEL, id))imp)(a, s, arg);
      printf("    result %s", !r ? "nil" : r == a ? "self" : [r isKindOfClass:[NSArray class]] ? "array" : "object");
      if ([r isKindOfClass:[NSArray class]]) { printf(" count %lu\n", (unsigned long)[r count]); constraints("result", r, a, b, sup); }
      else printf("\n");
    }
    printf("    after tamic self %d arg %d\n", a.translatesAutoresizingMaskIntoConstraints, b.translatesAutoresizingMaskIntoConstraints);
    constraints("onSuper", sup.constraints, a, b, sup);
    constraints("onSelf", a.constraints, a, b, sup);
    constraints("onArg", b.constraints, a, b, sup);
    printf("    counts %lu %lu %lu\n", (unsigned long)sup.constraints.count, (unsigned long)a.constraints.count, (unsigned long)b.constraints.count);
  } @catch (NSException *e) { printf("    exception %s\n", e.name.UTF8String); }
}

int main(int argc, char **argv) { @autoreleasepool {
  [NSApplication sharedApplication];
  if (strcmp(argv[1], "none")) {
    NSString *p = [NSString stringWithFormat:@"/System/Library/PrivateFrameworks/%s.framework/%s", argv[1], argv[1]];
    printf("load %s: %d\n", argv[1], dlopen(p.UTF8String, RTLD_NOW) != NULL);
  }
  BOOL calls = argc > 2;
  NSString *fonts[] = {@"mailboxListFont", @"messageListFont", @"messageListSenderFont", @"messageListColumnFont", @"messageListColumnFontBold", @"messageListInstantAnswerButtonFont"};
  for (int k = 0; k < 6; k++) {
    SEL s = NSSelectorFromString(fonts[k]);
    BOOL r = [NSFont respondsToSelector:s];
    printf("NSFont %s %d\n", fonts[k].UTF8String, r);
    if (!r || !calls) continue;
    who([NSFont class], s, YES);
    @try { NSFont *f = [NSFont performSelector:s]; printf("  %s same %d\n", f ? fontDesc(f).UTF8String : "nil", f == [NSFont performSelector:s]); }
    @catch (NSException *e) { printf("  exception %s\n", e.name.UTF8String); }
  }
  SEL cs = NSSelectorFromString(@"mailTertiaryLabelVibrantColor");
  printf("NSColor mailTertiaryLabelVibrantColor %d\n", [NSColor respondsToSelector:cs]);
  if (calls && [NSColor respondsToSelector:cs]) {
    who([NSColor class], cs, YES);
    @try { colorDesc([NSColor performSelector:cs]); } @catch (NSException *e) { printf("  exception %s\n", e.name.UTF8String); }
  }
  SEL i1 = NSSelectorFromString(@"mf_imageWithSystemSymbolName:"), i3 = NSSelectorFromString(@"mf_imageWithSystemSymbolName:hintScale:hintFont:"), ps = NSSelectorFromString(@"mf_pinToView:");
  printf("NSImage mf_imageWithSystemSymbolName: %d\n", [NSImage respondsToSelector:i1]);
  printf("NSImage mf_imageWithSystemSymbolName:hintScale:hintFont: %d\n", [NSImage respondsToSelector:i3]);
  printf("NSView mf_pinToView: %d\n", [[NSView new] respondsToSelector:ps]);
  if (calls && [NSImage respondsToSelector:i1]) {
    who([NSImage class], i1, YES);
    for (NSString *n in @[@"envelope", @"flag.fill", @"paperclip", @"darling.no.such.symbol", @""]) {
      printf(" name %s\n", n.UTF8String);
      @try {
        imageDesc("public", [NSImage imageWithSystemSymbolName:n accessibilityDescription:nil], n);
        NSImage *i = [NSImage performSelector:i1 withObject:n];
        imageDesc("mf", i, n);
        printf("  same %d\n", i == [NSImage performSelector:i1 withObject:n]);
      } @catch (NSException *e) { printf("  exception %s\n", e.name.UTF8String); }
    }
    @try { imageDesc("nilName", [NSImage performSelector:i1 withObject:nil], @""); } @catch (NSException *e) { printf("  nil exception %s\n", e.name.UTF8String); }
  }
  if (calls && [NSImage respondsToSelector:i3]) {
    who([NSImage class], i3, YES);
    const char *t = method_getTypeEncoding(class_getClassMethod([NSImage class], i3));
    char *scaleType = method_copyArgumentType(class_getClassMethod([NSImage class], i3), 3);
    printf("  scale type %s\n", scaleType);
    IMP imp = [NSImage methodForSelector:i3];
    for (int sc = -1; sc <= 4; sc++) for (int fk = 0; fk < 5; fk++) {
      NSFont *f = fk == 0 ? nil : fk == 1 ? [NSFont systemFontOfSize:13] : fk == 2 ? [NSFont systemFontOfSize:26] : fk == 3 ? [NSFont boldSystemFontOfSize:13] : [NSFont systemFontOfSize:11];
      printf(" scale %d font %d\n", sc, fk);
      @try {
        NSImage *i = nil;
        if (strchr("qQiIlL", scaleType[0])) i = ((id (*)(id, SEL, id, NSInteger, id))imp)([NSImage class], i3, @"envelope", sc, f);
        else if (scaleType[0] == 'd') i = ((id (*)(id, SEL, id, double, id))imp)([NSImage class], i3, @"envelope", sc, f);
        else continue;
        imageDesc("mf", i, @"envelope");
        if (sc >= 1 && sc <= 3 && f) {
          NSImage *base = [NSImage imageWithSystemSymbolName:@"envelope" accessibilityDescription:nil];
          CGFloat w = fk == 3 ? NSFontWeightBold : NSFontWeightRegular;
          imageDesc("publicPointScale", [base imageWithSymbolConfiguration:[NSImageSymbolConfiguration configurationWithPointSize:f.pointSize weight:w scale:sc]], @"envelope");
        }
      } @catch (NSException *e) { printf("  exception %s\n", e.name.UTF8String); }
    }
    (void)t;
  }
  if (calls && [[NSView new] respondsToSelector:ps]) {
    who([NSView class], ps, NO);
    const char *t = method_getTypeEncoding(class_getInstanceMethod([NSView class], ps));
    for (int k = 0; k < 5; k++) pin(k, t);
  }
} return 0; }
