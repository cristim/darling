// CorePDF's layout and selection functions, a private framework of macOS: there is no
// documentation, and the expectations were observed by calling them on macOS 26.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>

typedef const void *Ref;
static Ref (*GetLayout)(CGPDFPageRef);
static void (*RemoveLayout)(CGPDFPageRef);
static Ref (*GetRootNode)(Ref);
static CGRect (*GetCharacterBounds)(Ref, CFIndex);
static Ref (*NodeRetain)(Ref);
static void (*NodeRelease)(Ref);
static CFIndex (*GetType)(Ref);
static CFIndex (*GetChildCount)(Ref);
static Ref (*GetChild)(Ref, CFIndex);
static CGRect (*GetBounds)(Ref);
static CGFloat (*GetRotation)(Ref);
static CFIndex (*GetZ)(Ref);
static CFRange (*GetTextRange)(Ref);
static Ref (*SelectionCreateInRect)(CGPDFPageRef, CGRect);
static void (*SelectionRelease)(Ref);
static CFIndex (*GetNumberOfTextRanges)(Ref);
static CFRange (*SelectionGetTextRange)(Ref, CFIndex);

static int failures;
#define CHECK(condition) \
    do { \
        if (!(condition)) { \
            fprintf(stderr, "line %d: %s\n", __LINE__, #condition); \
            failures++; \
        } \
    } while (0)

// A one page file with a font of which every glyph is half the size wide.
static CGPDFDocumentRef mappedDocument(const char *content, const char *toUnicode) {
    NSMutableString *widths = [NSMutableString string];
    for (int code = 32; code <= 122; code++)
        [widths appendString:@"500 "];
    NSString *file = [NSString stringWithFormat:@"%%PDF-1.4\n"
        "1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n"
        "2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n"
        "3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 612 792]"
        "/Resources<</Font<</F 5 0 R>>>>/Contents 4 0 R>>endobj\n"
        "4 0 obj<</Length %zu>>stream\n%s\nendstream endobj\n"
        "5 0 obj<</Type/Font/Subtype/Type1/BaseFont/Helvetica/Encoding/WinAnsiEncoding"
        "/FirstChar 32/LastChar 122/Widths[%@]%s>>endobj\n"
        "6 0 obj<</Length %zu>>stream\n%s\nendstream endobj\n"
        "trailer<</Root 1 0 R>>\n%%%%EOF\n", strlen(content), content, widths,
        toUnicode != NULL ? "/ToUnicode 6 0 R" : "",
        toUnicode != NULL ? strlen(toUnicode) : 0, toUnicode != NULL ? toUnicode : ""];
    NSData *data = [file dataUsingEncoding:NSASCIIStringEncoding];
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((CFDataRef)data);
    CGPDFDocumentRef result = CGPDFDocumentCreateWithProvider(provider);
    CGDataProviderRelease(provider);
    return result;
}

static CGPDFDocumentRef document(const char *content) {
    return mappedDocument(content, NULL);
}

// The first node of a type, going down from node.
static Ref find(Ref node, CFIndex type) {
    if (node == NULL || GetType(node) == type)
        return node;
    for (CFIndex i = 0; i < GetChildCount(node); i++) {
        Ref found = find(GetChild(node, i), type);
        if (found != NULL)
            return found;
    }
    return NULL;
}

static BOOL isRange(CFRange range, CFIndex location, CFIndex length) {
    return range.location == location && range.length == length;
}

static BOOL near(CGFloat a, CGFloat b) {
    return fabs(a - b) < 0.05;
}

static void testTree(void) {
    CGPDFDocumentRef pdf = document("BT /F 12 Tf 72 700 Td (ab cd) Tj 0 -14 Td (ef gh) Tj ET");
    CGPDFPageRef page = CGPDFDocumentGetPage(pdf, 1);
    Ref layout = GetLayout(page);
    CHECK(layout != NULL);
    CHECK(GetLayout(page) == layout);
    Ref root = GetRootNode(layout);
    CHECK(GetType(root) == 517);
    CHECK(GetChildCount(root) == 1);
    CHECK(GetType(GetChild(root, 0)) == 1538);
    CHECK(isRange(GetTextRange(root), 0, 11));
    CHECK(GetRotation(root) == 0);
    CHECK(GetZ(root) == 7);
    CHECK(GetChild(root, 1) == NULL);
    CHECK(GetChild(root, -1) == NULL);
    CHECK(GetChild(root, 0) == GetChild(root, 0));

    Ref paragraph = find(root, 1537);
    CHECK(GetChildCount(paragraph) == 2);
    Ref line = find(root, 514);
    CHECK(GetChildCount(line) == 2);
    CHECK(isRange(GetTextRange(line), 0, 5));
    CHECK(GetZ(line) == 3);
    CHECK(near(GetBounds(line).origin.x, 72) && near(GetBounds(line).size.width, 30));
    Ref word = GetChild(line, 1);
    CHECK(GetType(word) == 1);
    CHECK(GetChildCount(word) == 0);
    CHECK(isRange(GetTextRange(word), 3, 2));
    CHECK(near(GetBounds(word).origin.x, 90) && near(GetBounds(word).size.width, 12));
    CHECK(NodeRetain(word) == word);
    NodeRelease(word);
    NodeRelease(NULL);
    CHECK(GetType(NULL) == 0);
    CHECK(GetChildCount(NULL) == 0);

    CHECK(near(GetCharacterBounds(layout, 1).origin.x, 78));
    CHECK(near(GetCharacterBounds(layout, 1).size.width, 6));
    CHECK(CGRectIsNull(GetCharacterBounds(layout, 1000)));
    CHECK(CGRectIsNull(GetCharacterBounds(layout, -1)));
    RemoveLayout(page);
    CHECK(GetLayout(page) != NULL);
    CHECK(GetLayout(NULL) == NULL);
    CGPDFDocumentRelease(pdf);
}

// z counts glyphs: a ligature and a character outside the BMP are two units of one glyph each.
static void testGlyphOrder(void) {
    CGPDFDocumentRef pdf = mappedDocument("BT /F 12 Tf 72 700 Td (AB) Tj ET",
        "1 begincodespacerange <00> <FF> endcodespacerange "
        "2 beginbfchar <41> <00660069> <42> <D835DC00> endbfchar");
    Ref line = find(GetRootNode(GetLayout(CGPDFDocumentGetPage(pdf, 1))), 514);
    Dl_info where;
    dladdr((void *)GetZ, &where);
    printf("glyph order: length %ld z %ld ours %d\n", (long)GetTextRange(line).length, (long)GetZ(line),
        strstr(where.dli_fname, "corepdf") != NULL);
    CHECK(isRange(GetTextRange(line), 0, 4));
    CHECK(GetZ(line) == 1);
    CGPDFDocumentRelease(pdf);
}

// Text that reads upwards: a line's bounds are in the frame of the text.
static void testRotation(void) {
    CGPDFDocumentRef pdf = document("BT /F 12 Tf 0 1 -1 0 300 300 Tm (ab cd) Tj ET");
    Ref layout = GetLayout(CGPDFDocumentGetPage(pdf, 1));
    Ref line = find(GetRootNode(layout), 514);
    CHECK(near(GetRotation(line), M_PI_2));
    CHECK(near(GetRotation(GetChild(line, 0)), M_PI_2));
    CHECK(near(GetBounds(line).origin.x, 300) && near(GetBounds(line).size.width, 30));
    CHECK(near(GetCharacterBounds(layout, 1).origin.x, 306));
    CGPDFDocumentRelease(pdf);
}

// Glyphs 50 wide from x 100: their centres are at 125, 175, 225 and 275.
static void checkSelection(CGPDFPageRef page, CGRect rect, CFIndex location, CFIndex length) {
    Ref selection = SelectionCreateInRect(page, rect);
    CHECK(selection != NULL);
    CHECK(GetNumberOfTextRanges(selection) == (length > 0 ? 1 : 0));
    if (length > 0)
        CHECK(isRange(SelectionGetTextRange(selection, 0), location, length));
    SelectionRelease(selection);
}

static void testSelection(void) {
    CGPDFDocumentRef pdf = document("BT /F 100 Tf 100 300 Td (HHHH) Tj ET");
    CGPDFPageRef page = CGPDFDocumentGetPage(pdf, 1);
    checkSelection(page, CGRectMake(90, 0, 80, 792), 0, 1);
    checkSelection(page, CGRectMake(90, 0, 90, 792), 0, 2);
    checkSelection(page, CGRectMake(130, 0, 400, 792), 1, 3);
    checkSelection(page, CGRectMake(500, 792, -500, -792), 0, 4);
    checkSelection(page, CGRectMake(110, 310, 5, 5), 0, 0);
    checkSelection(page, CGRectZero, 0, 0);
    Ref selection = SelectionCreateInRect(page, CGRectMake(0, 0, 612, 792));
    CHECK(isRange(SelectionGetTextRange(selection, 7), kCFNotFound, 0));
    SelectionRelease(selection);
    SelectionRelease(NULL);
    CHECK(SelectionCreateInRect(NULL, CGRectZero) == NULL);
    CHECK(GetNumberOfTextRanges(NULL) == 0);
    CGPDFDocumentRelease(pdf);

    // One range a line; the line break takes no index.
    pdf = document("BT /F 12 Tf 72 700 Td (ab cd) Tj 0 -14 Td (ef gh) Tj ET");
    selection = SelectionCreateInRect(CGPDFDocumentGetPage(pdf, 1), CGRectMake(0, 0, 612, 792));
    CHECK(GetNumberOfTextRanges(selection) == 2);
    CHECK(isRange(SelectionGetTextRange(selection, 0), 0, 5));
    CHECK(isRange(SelectionGetTextRange(selection, 1), 5, 5));
    SelectionRelease(selection);
    CGPDFDocumentRelease(pdf);
}

int main(void) {
    void *corepdf = RTLD_DEFAULT;
    if (corepdf == NULL) {
        fprintf(stderr, "%s\n", dlerror());
        return 1;
    }
#define LOAD(variable, name) \
    do { \
        variable = dlsym(corepdf, name); \
        if (variable == NULL) { \
            fprintf(stderr, "missing %s\n", name); \
            return 1; \
        } \
    } while (0)
    LOAD(GetLayout, "CGPDFPageGetLayout");
    LOAD(RemoveLayout, "CGPDFPageRemoveLayout");
    LOAD(GetRootNode, "CGPDFLayoutGetRootNode");
    LOAD(GetCharacterBounds, "CGPDFLayoutGetCharacterBounds");
    LOAD(NodeRetain, "CGPDFNodeRetain");
    LOAD(NodeRelease, "CGPDFNodeRelease");
    LOAD(GetType, "CGPDFNodeGetType");
    LOAD(GetChildCount, "CGPDFNodeGetChildCount");
    LOAD(GetChild, "CGPDFNodeGetChild");
    LOAD(GetBounds, "CGPDFNodeGetBounds");
    LOAD(GetRotation, "CGPDFNodeGetRotation");
    LOAD(GetZ, "CGPDFNodeGetZ");
    LOAD(GetTextRange, "CGPDFNodeGetTextRange");
    LOAD(SelectionCreateInRect, "CGPDFSelectionCreateInRect");
    LOAD(SelectionRelease, "CGPDFSelectionRelease");
    LOAD(GetNumberOfTextRanges, "CGPDFSelectionGetNumberOfTextRanges");
    LOAD(SelectionGetTextRange, "CGPDFSelectionGetTextRange");
    @autoreleasepool {
        testTree();
        testRotation();
        testGlyphOrder();
        testSelection();
    }
    printf("corepdf_layout: %d failures\n", failures);
    return failures != 0;
}
