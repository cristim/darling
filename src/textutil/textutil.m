/*
This file is part of Darling.

Copyright (C) 2026 Lubos Dolezel

Darling is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Darling is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

// textutil(1) for the formats that AppKit has: it reads txt, html, rtf and rtfd and writes txt, rtf and rtfd.
// Output names, errors and exit codes follow the ones observed on macOS 26.7.3. Options that Darling's tool does not
// have (such as -title) are an error here.
#import <AppKit/AppKit.h>
#import <CoreGraphics/CoreGraphicsPrivate.h>
#include <stdio.h>

typedef struct {
    NSString *name; // on the command line, and the file name extension
    NSString *type;
    const char *title; // for -info
    BOOL reads, writes;
} Format;

static const Format *formats(size_t *count) {
    static Format table[9];

    if (table[0].name == nil) {
        Format all[] = {
            {@"txt", NSPlainTextDocumentType, "plain text", YES, YES},
            {@"html", NSHTMLTextDocumentType, "HTML", YES, NO},
            {@"rtf", NSRTFTextDocumentType, "rich text format (RTF)", YES, YES},
            {@"rtfd", NSRTFDTextDocumentType, "rich text format with attachments (RTFD)", YES, YES},
            {@"doc", NSDocFormatTextDocumentType, NULL, NO, NO},
            {@"docx", NSOfficeOpenXMLTextDocumentType, NULL, NO, NO},
            {@"wordml", NSWordMLTextDocumentType, NULL, NO, NO},
            {@"odt", NSOpenDocumentTextDocumentType, NULL, NO, NO},
            {@"webarchive", NSWebArchiveTextDocumentType, NULL, NO, NO},
        };
        memcpy(table, all, sizeof(all));
    }
    *count = sizeof(table) / sizeof(table[0]);
    return table;
}

static void __attribute__((format(printf, 1, 2), noreturn)) usageError(const char *format, ...) {
    va_list arguments;

    va_start(arguments, format);
    vfprintf(stderr, format, arguments);
    va_end(arguments);
    fputc('\n', stderr);
    exit(1);
}

static const Format *formatNamed(NSString *name, const char *error) {
    size_t count;
    const Format *table = formats(&count);

    for (size_t i = 0; i < count; i++) {
        if ([table[i].name caseInsensitiveCompare: name] == NSOrderedSame)
            return &table[i];
    }
    usageError("%s", error);
}

static const Format *formatOfType(NSString *type) {
    size_t count;
    const Format *table = formats(&count);

    for (size_t i = 0; i < count; i++) {
        if ([table[i].type isEqualToString: type])
            return &table[i];
    }
    return NULL;
}

// An IANA name or the number of an NSStringEncoding.
static NSNumber *encodingNamed(NSString *name, const char *error) {
    CFStringEncoding encoding = CFStringConvertIANACharSetNameToEncoding((CFStringRef) name);
    NSInteger number = [name integerValue];

    if (encoding != kCFStringEncodingInvalidId)
        number = CFStringConvertEncodingToNSStringEncoding(encoding);
    else if (number <= 0)
        usageError("%s", error);
    return [NSNumber numberWithUnsignedInteger: number];
}

// The format of a file without -format: by its extension, except that RTF is known by its first bytes.
static const Format *formatOfFile(NSString *path, NSData *data) {
    NSString *extension = [[path pathExtension] lowercaseString];
    size_t count;
    const Format *table = formats(&count);

    if ([data length] >= 5 && memcmp([data bytes], "{\\rtf", 5) == 0)
        return formatNamed(@"rtf", "");
    if ([extension isEqualToString: @"htm"])
        return formatNamed(@"html", "");
    for (size_t i = 0; i < count; i++) {
        if ([table[i].name isEqualToString: extension])
            return &table[i];
    }
    return NULL; // left to AppKit
}

typedef struct {
    const Format *format; // -format
    NSNumber *inputEncoding, *encoding;
    NSString *output, *extension, *fontName;
    double fontSize;
    BOOL toStdout, fromStdin;
} Options;

static void fail(const char *what, NSString *path, NSError *error, NSString *reason) {
    if ([error localizedFailureReason] != nil)
        reason = [error localizedFailureReason];
    else if (error != nil)
        reason = [error localizedDescription];
    fprintf(stderr, "Error %s %s.  %s\n", what, [path UTF8String], reason ? [reason UTF8String] : "");
}

static NSAttributedString *readFile(NSString *path, const Options *options, const Format **found, NSUInteger *size) {
    BOOL isDirectory = NO;
    NSError *error = nil;
    NSData *data = nil;

    if (options->fromStdin)
        data = [[NSFileHandle fileHandleWithStandardInput] readDataToEndOfFile];
    else if (![[NSFileManager defaultManager] fileExistsAtPath: path isDirectory: &isDirectory]) {
        fail("reading", path, nil, @"The file doesn’t exist.");
        return nil;
    } else if (!isDirectory && (data = [NSData dataWithContentsOfFile: path options: 0 error: &error]) == nil) {
        fail("reading", path, error, nil);
        return nil;
    }

    const Format *format = options->format ? options->format : formatOfFile(path, data);
    if (format != NULL && !format->reads) {
        fail("reading", path, nil, [NSString stringWithFormat: @"Darling cannot read %@ yet.", format->name]);
        return nil;
    }

    NSAttributedString *text = nil;
    if (isDirectory) {
        if (format != NULL && [format->type isEqualToString: NSRTFDTextDocumentType]) {
            NSFileWrapper *wrapper = [[[NSFileWrapper alloc] initWithURL: [NSURL fileURLWithPath: [path stringByResolvingSymlinksInPath]] options: 0
                                                                   error: &error] autorelease];
            if (wrapper != nil)
                text = [[[NSAttributedString alloc] initWithRTFDFileWrapper: wrapper documentAttributes: NULL] autorelease];
        }
        *found = format;
    } else {
        NSMutableDictionary *how = [NSMutableDictionary dictionary];
        NSDictionary *attributes = nil;
        NSNumber *encoding = options->inputEncoding;
        const uint8_t *bytes = [data bytes];

        *size = [data length];
        if (encoding == nil && [data length] >= 2 && (bytes[0] ^ bytes[1]) == 1 && (bytes[0] | bytes[1]) == 0xff)
            encoding = [NSNumber numberWithUnsignedInteger: NSUnicodeStringEncoding]; // a UTF-16 byte order mark
        if (format != NULL)
            [how setObject: format->type forKey: NSDocumentTypeDocumentAttribute];
        if (encoding != nil)
            [how setObject: encoding forKey: NSCharacterEncodingDocumentOption];
        text = [[[NSAttributedString alloc] initWithData: data options: how documentAttributes: &attributes
                                                   error: &error] autorelease];
        *found = formatOfType([attributes objectForKey: NSDocumentTypeDocumentAttribute]);
    }
    if (text == nil)
        fail("reading", path, error, [NSString stringWithFormat: @"The file “%@” couldn’t be opened.", [path lastPathComponent]]);
    return text;
}

// path is nil for standard output.
static BOOL writeText(NSAttributedString *text, NSString *path, const Format *format, const Options *options) {
    NSRange all = NSMakeRange(0, [text length]);
    NSError *error = nil;
    NSDictionary *attributes = [NSDictionary dictionaryWithObjectsAndKeys: format->type, NSDocumentTypeDocumentAttribute,
        options->encoding ? options->encoding : [NSNumber numberWithUnsignedInteger: NSUTF8StringEncoding],
        NSCharacterEncodingDocumentAttribute, nil];
    BOOL ok = NO;

    if (path == nil) {
        NSData *data = nil;

        if (![format->type isEqualToString: NSRTFDTextDocumentType]) // a directory
            data = [text dataFromRange: all documentAttributes: attributes error: &error];
        ok = data != nil && fwrite([data bytes], 1, [data length], stdout) == [data length] && fflush(stdout) == 0;
    } else {
        NSFileWrapper *wrapper = [text fileWrapperFromRange: all documentAttributes: attributes error: &error];

        ok = [wrapper writeToURL: [NSURL fileURLWithPath: path] options: NSFileWrapperWritingAtomic
             originalContentsURL: nil error: &error];
    }
    if (!ok)
        fail("writing", path ? path : @"to stdout", error, nil);
    return ok;
}

// Plain text and HTML come without a font, which RTF output needs.
static NSAttributedString *withFont(NSAttributedString *text, const Options *options) {
    NSFont *font = options->fontSize > 0 ? [NSFont fontWithName: options->fontName size: options->fontSize] : nil;

    if (font == nil)
        usageError("Invalid font.");
    return [[[NSAttributedString alloc] initWithString: [text string]
        attributes: [NSDictionary dictionaryWithObject: font forKey: NSFontAttributeName]] autorelease];
}

static void showInfo(NSString *path, NSAttributedString *text, const Format *format, NSUInteger size, BOOL fromStdin) {
    NSString *string = [text string];
    NSUInteger end = 0;

    [string getLineStart: NULL end: &end contentsEnd: NULL forRange: NSMakeRange(0, 0)];
    printf("File:  %s\n  Type:  %s\n", [path UTF8String], format ? format->title : "unknown");
    if (!fromStdin && size != NSNotFound)
        printf("  Size:  %lu bytes\n", (unsigned long) size);
    printf("  Length:  %lu characters\n", (unsigned long) [string length]);
    if (end < [string length])
        string = [[[string substringToIndex: end] stringByTrimmingCharactersInSet: [NSCharacterSet newlineCharacterSet]]
            stringByAppendingString: @"..."];
    if ([string length] > 0)
        printf("  Contents:  %s\n", [string UTF8String]);
}

static const char help[] =
    "usage: textutil -convert format [options] file ...\n"
    "       textutil -cat format [options] file ...\n"
    "       textutil -info [options] file ...\n"
    "\n"
    "Formats: txt, html (only for reading), rtf, rtfd\n"
    "\n"
    "  -format format       the format of the input files, instead of finding it out\n"
    "  -inputencoding name  the encoding of plain text and HTML input\n"
    "  -encoding name       the encoding of plain text output (UTF-8 by default)\n"
    "  -output path         the first output file\n"
    "  -stdout              the first output goes to standard output\n"
    "  -extension ext       the extension of the output files\n"
    "  -stdin               read standard input instead of files\n"
    "  -font name           the font for plain text and HTML input\n"
    "  -fontsize size       its size\n"
    "  --                   the rest are files\n";

enum Command { NONE, INFO, CONVERT, CAT };

static void setCommand(enum Command *command, enum Command new) {
    if (*command != NONE)
        usageError("Multiple commands specified.");
    *command = new;
}

int main(void) {
    @autoreleasepool {
        // The RTF reader looks for a display to replace a missing font, and raises an exception without one.
        CGSSetDenyWindowServerConnections(true);

        NSArray *arguments = [[NSProcessInfo processInfo] arguments];
        NSArray *withValue = [NSArray arrayWithObjects: @"-convert", @"-cat", @"-format", @"-inputencoding", @"-encoding",
            @"-output", @"-extension", @"-font", @"-fontsize", nil];
        NSMutableArray *files = [NSMutableArray array];
        Options options = {.fontName = @"Helvetica", .fontSize = 12};
        const Format *target = NULL;
        enum Command command = NONE;
        NSString *unknown = nil;

        for (NSUInteger i = 1; i < [arguments count]; i++) {
            NSString *argument = [arguments objectAtIndex: i], *value = nil;

            if ([withValue containsObject: argument] && ++i < [arguments count])
                value = [arguments objectAtIndex: i];

            if ([argument isEqualToString: @"--"]) {
                [files addObjectsFromArray: [arguments subarrayWithRange: NSMakeRange(i + 1, [arguments count] - i - 1)]];
                break;
            } else if ([argument isEqualToString: @"-info"])
                setCommand(&command, INFO);
            else if ([argument isEqualToString: @"-convert"] || [argument isEqualToString: @"-cat"]) {
                setCommand(&command, [argument isEqualToString: @"-cat"] ? CAT : CONVERT);
                if (value == nil)
                    usageError("No output format specified.");
                target = formatNamed(value, "Invalid output format.");
            } else if ([withValue containsObject: argument] && value == nil)
                usageError("%s needs a value.", [argument UTF8String]);
            else if ([argument isEqualToString: @"-format"])
                options.format = formatNamed(value, "Invalid input format.");
            else if ([argument isEqualToString: @"-inputencoding"])
                options.inputEncoding = encodingNamed(value, "Invalid input encoding.");
            else if ([argument isEqualToString: @"-encoding"])
                options.encoding = encodingNamed(value, "Invalid output encoding.");
            else if ([argument isEqualToString: @"-output"])
                options.output = value;
            else if ([argument isEqualToString: @"-extension"])
                options.extension = value;
            else if ([argument isEqualToString: @"-font"])
                options.fontName = value;
            else if ([argument isEqualToString: @"-fontsize"])
                options.fontSize = [value doubleValue];
            else if ([argument isEqualToString: @"-stdin"])
                options.fromStdin = YES;
            else if ([argument isEqualToString: @"-stdout"])
                options.toStdout = YES;
            else if ([argument hasPrefix: @"-"])
                unknown = argument;
            else
                [files addObject: argument];
        }

        if (command == NONE) {
            fputs(help, stdout);
            return 0;
        }
        if (unknown != nil)
            usageError("Darling's textutil does not have the option %s.", [unknown UTF8String]);
        if (options.fromStdin)
            files = [NSMutableArray arrayWithObject: @"stdin"];
        if ([files count] == 0)
            usageError("No input files specified.");
        if (command != INFO && !target->writes)
            usageError("Darling cannot write %s yet.", [target->name UTF8String]);

        NSString *extension = options.extension ? options.extension : target ? target->name : nil;
        NSMutableAttributedString *joined = [[[NSMutableAttributedString alloc] init] autorelease];
        BOOL first = YES;

        for (NSString *path in files) {
            @autoreleasepool {
                BOOL isFirst = first; // even if it cannot be read
                const Format *format = NULL;
                NSUInteger size = NSNotFound; // stays so for a directory
                first = NO;
                NSAttributedString *text = readFile(path, &options, &format, &size);

                // As on macOS, an unreadable file ends -cat but leaves the exit code of the others at 0.
                if (text == nil && command == CAT)
                    return 1;
                if (text == nil)
                    continue;
                if (command == INFO) {
                    showInfo(path, text, format, size, options.fromStdin);
                    continue;
                }
                if (![target->name isEqualToString: @"txt"] && format != NULL &&
                    ([format->name isEqualToString: @"txt"] || [format->name isEqualToString: @"html"]))
                    text = withFont(text, &options);
                if (command == CAT) {
                    [joined appendAttributedString: text];
                    continue;
                }

                // Not stringByAppendingPathExtension:, which would drop the second dot of "-extension .txt".
                NSString *base = options.fromStdin ? @"out" : [path stringByDeletingPathExtension];
                NSString *output = [NSString stringWithFormat: @"%@.%@", base, extension];
                if (isFirst && (options.toStdout || options.output != nil))
                    output = options.toStdout ? nil : options.output;
                if (!writeText(text, output, target, &options))
                    return 1;
            }
        }
        if (command == CAT) {
            NSString *output = options.output ? options.output : [@"out." stringByAppendingString: extension];

            return writeText(joined, options.toStdout ? nil : output, target, &options) ? 0 : 1;
        }
        return 0;
    }
}
