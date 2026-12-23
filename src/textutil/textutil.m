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
#import <AppKit/AppKit.h>
#include <stdio.h>

typedef struct {
    NSString *name; // on the command line, and the file name extension
    NSString *type;
    BOOL reads, writes;
} Format;

static const Format *formats(size_t *count) {
    static Format table[9];

    if (table[0].name == nil) {
        Format all[] = {
            {@"txt", NSPlainTextDocumentType, YES, YES},
            {@"html", NSHTMLTextDocumentType, YES, NO},
            {@"rtf", NSRTFTextDocumentType, YES, YES},
            {@"rtfd", NSRTFDTextDocumentType, YES, YES},
            {@"doc", NSDocFormatTextDocumentType, NO, NO},
            {@"docx", NSOfficeOpenXMLTextDocumentType, NO, NO},
            {@"wordml", NSWordMLTextDocumentType, NO, NO},
            {@"odt", NSOpenDocumentTextDocumentType, NO, NO},
            {@"webarchive", NSWebArchiveTextDocumentType, NO, NO},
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
    fputs("\nUse textutil -help for the options.\n", stderr);
    exit(1);
}

static const Format *formatNamed(NSString *name) {
    size_t count;
    const Format *table = formats(&count);

    for (size_t i = 0; i < count; i++) {
        if ([table[i].name isEqualToString: name])
            return &table[i];
    }
    usageError("Unknown format: %s", [name UTF8String]);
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
static NSNumber *encodingNamed(NSString *name) {
    NSInteger number = [name integerValue];

    if (number <= 0) {
        CFStringEncoding encoding = CFStringConvertIANACharSetNameToEncoding((CFStringRef) name);

        if (encoding == kCFStringEncodingInvalidId)
            usageError("Unknown encoding: %s", [name UTF8String]);
        number = CFStringConvertEncodingToNSStringEncoding(encoding);
    }
    return [NSNumber numberWithUnsignedInteger: number];
}

// The format of a file without -format: by its extension, except that RTF is known by its first bytes.
static const Format *formatOfFile(NSString *path, NSData *data) {
    NSString *extension = [[path pathExtension] lowercaseString];
    size_t count;
    const Format *table = formats(&count);

    if ([data length] >= 5 && memcmp([data bytes], "{\\rtf", 5) == 0)
        return formatNamed(@"rtf");
    if ([extension isEqualToString: @"htm"])
        return formatNamed(@"html");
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

static BOOL fail(NSString *path, NSString *reason) {
    fprintf(stderr, "%s: %s\n", [path UTF8String], [reason UTF8String]);
    return NO;
}

static NSAttributedString *readFile(NSString *path, const Options *options, const Format **found) {
    BOOL isDirectory = NO;
    NSError *error = nil;
    NSData *data = nil;

    if (options->fromStdin)
        data = [[NSFileHandle fileHandleWithStandardInput] readDataToEndOfFile];
    else if (![[NSFileManager defaultManager] fileExistsAtPath: path isDirectory: &isDirectory]) {
        fail(path, @"No such file");
        return nil;
    } else if (!isDirectory && (data = [NSData dataWithContentsOfFile: path options: 0 error: &error]) == nil) {
        fail(path, [error localizedDescription]);
        return nil;
    }

    const Format *format = options->format ? options->format : formatOfFile(path, data);
    if (format != NULL && !format->reads) {
        fail(path, [NSString stringWithFormat: @"reading %@ is not supported yet", format->name]);
        return nil;
    }

    NSAttributedString *text = nil;
    if (isDirectory) {
        if (format != NULL && [format->type isEqualToString: NSRTFDTextDocumentType]) {
            NSFileWrapper *wrapper = [[[NSFileWrapper alloc] initWithURL: [NSURL fileURLWithPath: path] options: 0
                                                                   error: &error] autorelease];
            if (wrapper != nil)
                text = [[[NSAttributedString alloc] initWithRTFDFileWrapper: wrapper documentAttributes: NULL] autorelease];
        }
        *found = format;
    } else {
        NSMutableDictionary *how = [NSMutableDictionary dictionary];
        NSDictionary *attributes = nil;

        if (format != NULL)
            [how setObject: format->type forKey: NSDocumentTypeDocumentAttribute];
        if (options->inputEncoding != nil)
            [how setObject: options->inputEncoding forKey: NSCharacterEncodingDocumentOption];
        text = [[[NSAttributedString alloc] initWithData: data options: how documentAttributes: &attributes
                                                   error: &error] autorelease];
        *found = formatOfType([attributes objectForKey: NSDocumentTypeDocumentAttribute]);
    }
    if (text == nil)
        fail(path, error ? [error localizedDescription] : @"The file could not be read");
    return text;
}

static BOOL writeText(NSAttributedString *text, NSString *path, const Format *format, const Options *options) {
    NSRange all = NSMakeRange(0, [text length]);
    NSError *error = nil;
    NSDictionary *attributes = [NSDictionary dictionaryWithObjectsAndKeys: format->type, NSDocumentTypeDocumentAttribute,
        options->encoding ? options->encoding : [NSNumber numberWithUnsignedInteger: NSUTF8StringEncoding],
        NSCharacterEncodingDocumentAttribute, nil];

    if (options->toStdout) {
        NSData *data = [text dataFromRange: all documentAttributes: attributes error: &error];

        if (data == nil)
            return fail(@"stdout", [error localizedDescription]);
        if (fwrite([data bytes], 1, [data length], stdout) != [data length] || fflush(stdout) != 0)
            return fail(@"stdout", [NSString stringWithUTF8String: strerror(errno)]);
        return YES;
    }

    NSFileWrapper *wrapper = [text fileWrapperFromRange: all documentAttributes: attributes error: &error];
    if (wrapper == nil || ![wrapper writeToURL: [NSURL fileURLWithPath: path] options: NSFileWrapperWritingAtomic
                           originalContentsURL: nil error: &error])
        return fail(path, error ? [error localizedDescription] : @"The file could not be written");
    return YES;
}

// Plain text and HTML come without a font: -font and -fontsize, or AppKit's default, for them only.
static NSAttributedString *withFont(NSAttributedString *text, const Options *options) {
    NSFont *font = options->fontName
        ? [NSFont fontWithName: options->fontName size: options->fontSize]
        : [NSFont userFontOfSize: options->fontSize];

    if (font == nil)
        usageError("Unknown font: %s", [options->fontName UTF8String]);
    return [[[NSAttributedString alloc] initWithString: [text string]
        attributes: [NSDictionary dictionaryWithObject: font forKey: NSFontAttributeName]] autorelease];
}

static const char help[] =
    "usage: textutil -convert format [options] file ...\n"
    "       textutil -cat format [options] file ...\n"
    "       textutil -info [options] file ...\n"
    "\n"
    "Formats: txt, html (reading only), rtf, rtfd\n"
    "\n"
    "  -format format       the format of the input files, instead of finding it out\n"
    "  -inputencoding name  the encoding of plain text and HTML input\n"
    "  -encoding name       the encoding of plain text output (default UTF-8)\n"
    "  -output path         the output file, for one output\n"
    "  -extension ext       the extension of the output files\n"
    "  -stdin, -stdout      read standard input, write standard output\n"
    "  -font name           the font for plain text and HTML input\n"
    "  -fontsize size       its size\n"
    "  --                   the rest are files\n";

static void showInfo(NSString *path, NSAttributedString *text, const Format *format) {
    printf("File: %s\nType: %s\nLength: %lu characters\n", [path UTF8String],
        format ? [format->name UTF8String] : "unknown", (unsigned long) [text length]);
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        NSMutableArray *arguments = [[[[NSProcessInfo processInfo] arguments] mutableCopy] autorelease];
        NSMutableArray *files = [NSMutableArray array];
        Options options = {.fontSize = 12};
        const Format *target = NULL;
        enum { NONE, INFO, CONVERT, CAT } command = NONE;

        for (NSUInteger i = 1; i < [arguments count]; i++) {
            NSString *argument = [arguments objectAtIndex: i];
            NSString *next = i + 1 < [arguments count] ? [arguments objectAtIndex: i + 1] : nil;
            BOOL takesValue = [[NSArray arrayWithObjects: @"-convert", @"-cat", @"-format", @"-inputencoding", @"-encoding",
                @"-output", @"-extension", @"-font", @"-fontsize", nil] containsObject: argument];

            if (takesValue) {
                if (next == nil)
                    usageError("%s needs a value", [argument UTF8String]);
                i++;
            }
            if ([argument isEqualToString: @"-help"]) {
                fputs(help, stdout);
                return 0;
            } else if ([argument isEqualToString: @"--"]) {
                [files addObjectsFromArray: [arguments subarrayWithRange: NSMakeRange(i + 1, [arguments count] - i - 1)]];
                break;
            } else if ([argument isEqualToString: @"-info"])
                command = INFO;
            else if ([argument isEqualToString: @"-convert"]) {
                command = CONVERT;
                target = formatNamed(next);
            } else if ([argument isEqualToString: @"-cat"]) {
                command = CAT;
                target = formatNamed(next);
            } else if ([argument isEqualToString: @"-format"])
                options.format = formatNamed(next);
            else if ([argument isEqualToString: @"-inputencoding"])
                options.inputEncoding = encodingNamed(next);
            else if ([argument isEqualToString: @"-encoding"])
                options.encoding = encodingNamed(next);
            else if ([argument isEqualToString: @"-output"])
                options.output = next;
            else if ([argument isEqualToString: @"-extension"])
                options.extension = next;
            else if ([argument isEqualToString: @"-font"])
                options.fontName = next;
            else if ([argument isEqualToString: @"-fontsize"])
                options.fontSize = [next doubleValue];
            else if ([argument isEqualToString: @"-stdin"])
                options.fromStdin = YES;
            else if ([argument isEqualToString: @"-stdout"])
                options.toStdout = YES;
            else if ([argument hasPrefix: @"-"])
                usageError("Unknown option: %s", [argument UTF8String]);
            else
                [files addObject: argument];
        }

        if (command == NONE)
            usageError("One of -info, -convert and -cat is needed");
        if (options.fromStdin)
            files = [NSMutableArray arrayWithObject: @"stdin"];
        if ([files count] == 0)
            usageError("No input files");
        if (command != INFO && !target->writes)
            usageError("Writing %s is not supported yet", [target->name UTF8String]);
        if (options.fontSize <= 0)
            usageError("The font size must be positive");
        if (command == CONVERT && options.output != nil && [files count] > 1)
            usageError("-output needs one input file");
        if (options.toStdout && target != NULL && [target->type isEqualToString: NSRTFDTextDocumentType])
            usageError("rtfd is a directory and cannot go to standard output");

        NSString *extension = options.extension ? options.extension : target ? target->name : nil;
        NSMutableAttributedString *joined = [[[NSMutableAttributedString alloc] init] autorelease];
        BOOL ok = YES;

        for (NSString *path in files) {
            @autoreleasepool {
                const Format *format = NULL;
                NSAttributedString *text = readFile(path, &options, &format);

                if (text == nil) {
                    ok = NO;
                    continue;
                }
                if (command == INFO) {
                    showInfo(path, text, format);
                    continue;
                }
                if (format != NULL && ([format->name isEqualToString: @"txt"] || [format->name isEqualToString: @"html"]))
                    text = withFont(text, &options);
                if (command == CAT) {
                    [joined appendAttributedString: text];
                    continue;
                }
                NSString *output = options.output ? options.output
                    : [[path stringByDeletingPathExtension] stringByAppendingPathExtension: extension];
                ok &= writeText(text, output, target, &options);
            }
        }
        if (command == CAT)
            ok &= writeText(joined, options.output ? options.output : [@"out" stringByAppendingPathExtension: extension],
                target, &options);
        return ok ? 0 : 1;
    }
}
