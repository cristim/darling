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


static NSImage *hint(NSString *n, NSInteger sc, NSFont *f) {
  SEL s = NSSelectorFromString(@"mf_imageWithSystemSymbolName:hintScale:hintFont:");
  return ((id (*)(id, SEL, id, NSInteger, id))[NSImage methodForSelector:s])([NSImage class], s, n, sc, f);
}
static NSString *sz(NSImage *i) { return i ? [NSString stringWithFormat:@"%g %g", i.size.width, i.size.height] : @"nil"; }

static void fonts(void) {
  NSString *names[] = {@"mailboxListFont", @"messageListSenderFont", @"messageListColumnFontBold", @"messageListFont", @"messageListColumnFont"};
  NSFontTextStyle st[] = {NSFontTextStyleSubheadline, NSFontTextStyleBody, NSFontTextStyleHeadline, NSFontTextStyleCallout, NSFontTextStyleFootnote};
  const char *sn[] = {"subheadline", "body", "headline", "callout", "footnote"};
  for (int k = 0; k < 5; k++) {
    NSFont *f = [NSFont performSelector:NSSelectorFromString(names[k])];
    printf("%s line %g", names[k].UTF8String, f.ascender - f.descender + f.leading);
    for (int j = 0; j < 5; j++) {
      NSFont *p = [NSFont preferredFontForTextStyle:st[j] options:@{}];
      NSFont *b = [NSFont fontWithDescriptor:[p.fontDescriptor fontDescriptorWithSymbolicTraits:p.fontDescriptor.symbolicTraits | NSFontDescriptorTraitBold] size:p.pointSize];
      if ([f isEqual:b]) printf(" =boldTrait-%s", sn[j]);
      NSFont *m = [[NSFontManager sharedFontManager] convertFont:p toHaveTrait:NSBoldFontMask];
      if ([f isEqual:m]) printf(" =managerBold-%s", sn[j]);
    }
    NSFont *sys = [NSFont systemFontOfSize:f.pointSize];
    if ([f isEqual:[[NSFontManager sharedFontManager] convertFont:sys toHaveTrait:NSBoldFontMask]]) printf(" =managerBoldSystem");
    if ([f isEqual:[NSFont fontWithDescriptor:[sys.fontDescriptor fontDescriptorWithSymbolicTraits:NSFontDescriptorTraitBold] size:f.pointSize]]) printf(" =boldTraitSystem");
    for (CGFloat s = 9; s <= 14; s++) if ([f isEqual:[NSFont boldSystemFontOfSize:s]]) printf(" =bold%g", s);
    printf("\n");
  }
}

static void cmpcfg(NSImage *i, NSFont *f) {
  NSImage *base = [NSImage imageWithSystemSymbolName:@"envelope" accessibilityDescription:nil];
  if ([i.symbolConfiguration isEqual:base.symbolConfiguration]) printf(" cfg=publicDefault");
  if ([i.accessibilityDescription isEqual:base.accessibilityDescription]) printf(" desc=public");
  printf(" sameClass %d", [i class] == [base class]);
  if (!f) return;
  double fw = [[f.fontDescriptor objectForKey:NSFontTraitsAttribute][NSFontWeightTrait] doubleValue];
  double w[] = {fw, NSFontWeightRegular, NSFontWeightMedium, NSFontWeightSemibold, NSFontWeightBold};
  const char *wn[] = {"fontW", "regular", "medium", "semibold", "bold"};
  double p[] = {f.pointSize, f.capHeight, f.xHeight, f.ascender - f.descender};
  const char *pn[] = {"point", "cap", "xheight", "line"};
  for (int a = 0; a < 4; a++) for (int b = 0; b < 5; b++) {
    for (int sc = 0; sc <= 3; sc++) {
      NSImageSymbolConfiguration *c = sc ? [NSImageSymbolConfiguration configurationWithPointSize:p[a] weight:w[b] scale:sc] : [NSImageSymbolConfiguration configurationWithPointSize:p[a] weight:w[b]];
      if ([i.symbolConfiguration isEqual:c]) printf(" cfg=%s,%s,scale%d", pn[a], wn[b], sc);
    }
  }
}

int main(int argc, char **argv) { @autoreleasepool {
  setvbuf(stdout, NULL, _IONBF, 0);
  [NSApplication sharedApplication];
  dlopen("/System/Library/PrivateFrameworks/MailUI.framework/MailUI", RTLD_NOW);
  NSString *mode = @(argv[1]);
  if ([mode isEqual:@"font"]) fonts();
  if ([mode isEqual:@"pin"]) {
    const char *t = method_getTypeEncoding(class_getInstanceMethod([NSView class], NSSelectorFromString(@"mf_pinToView:")));
    for (int k = 0; k < 5; k++) pin(k, t);
  }
  if ([mode isEqual:@"img"]) {
    NSString *n = @"envelope";
    SEL s1 = NSSelectorFromString(@"mf_imageWithSystemSymbolName:");
    NSImage *i = [NSImage performSelector:s1 withObject:n];
    printf("one:"); cmpcfg(i, nil); printf("\n");
    NSImage *pub = [NSImage imageWithSystemSymbolName:n accessibilityDescription:nil];
    printf("public fresh same object %d\n", pub == [NSImage imageWithSystemSymbolName:n accessibilityDescription:nil]);
    for (int sc = 1; sc <= 3; sc++)
      printf("public scale%d size %s\n", sc, sz([pub imageWithSymbolConfiguration:[NSImageSymbolConfiguration configurationWithScale:sc]]).UTF8String);
    for (int ps = 11; ps <= 26; ps += ps == 11 ? 2 : 13) for (int sc = 0; sc <= 3; sc++) {
      NSImageSymbolConfiguration *r = sc ? [NSImageSymbolConfiguration configurationWithPointSize:ps weight:NSFontWeightRegular scale:sc] : [NSImageSymbolConfiguration configurationWithPointSize:ps weight:NSFontWeightRegular];
      NSImageSymbolConfiguration *b = sc ? [NSImageSymbolConfiguration configurationWithPointSize:ps weight:NSFontWeightBold scale:sc] : [NSImageSymbolConfiguration configurationWithPointSize:ps weight:NSFontWeightBold];
      printf("public point%d scale%d regular %s bold %s\n", ps, sc, sz([pub imageWithSymbolConfiguration:r]).UTF8String, sz([pub imageWithSymbolConfiguration:b]).UTF8String);
    }
  }
  if ([mode isEqual:@"hint"]) {
    NSInteger sc = atoi(argv[2]); int fk = atoi(argv[3]);
    NSFont *f = fk == 0 ? nil : fk == 1 ? [NSFont systemFontOfSize:13] : fk == 2 ? [NSFont systemFontOfSize:26] : fk == 3 ? [NSFont boldSystemFontOfSize:13] : [NSFont systemFontOfSize:11];
    @try {
      NSImage *i = hint(@"envelope", sc, f);
      printf("hint scale %ld font %d size %s template %d", (long)sc, fk, sz(i).UTF8String, i.isTemplate);
      cmpcfg(i, f);
      printf(" again=%d", i == hint(@"envelope", sc, f));
      printf(" unknown %s", sz(hint(@"darling.no.such.symbol", sc, f)).UTF8String);
      printf(" nil %s\n", sz(hint(nil, sc, f)).UTF8String);
    } @catch (NSException *e) { printf("hint scale %ld font %d exception %s\n", (long)sc, fk, e.name.UTF8String); }
  }
} return 0; }
