#import "mark.h"

// Arc electric blue with a white musical N.
// Generate only 128/256 px representations to keep the app small.
static NSColor *RGB(unsigned hex) {
    return [NSColor colorWithSRGBRed:((hex >> 16) & 255) / 255.0
                               green:((hex >> 8) & 255) / 255.0 blue:(hex & 255) / 255.0 alpha:1];
}

static BOOL Render(NSInteger pixels, NSString *path) {
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:pixels
        pixelsHigh:pixels bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO
        colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
    NSGraphicsContext *context = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
    [NSGraphicsContext saveGraphicsState];
    NSGraphicsContext.currentContext = context;
    CGContextRef cg = context.CGContext;
    CGContextClearRect(cg, CGRectMake(0, 0, pixels, pixels));
    CGContextScaleCTM(cg, pixels / 256.0, pixels / 256.0);
    NSBezierPath *tile = [NSBezierPath bezierPathWithRoundedRect:NSMakeRect(13, 13, 230, 230) xRadius:51 yRadius:51];
    [RGB(0x0047ff) setFill];
    [tile fill];
    DrawNoisMark(NSMakeRect(13, 13, 230, 230), NSColor.whiteColor);
    [NSGraphicsContext restoreGraphicsState];
    return [[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:path atomically:YES];
}

int main(int argc, const char **argv) {
    if (argc != 2) return 2;
    @autoreleasepool {
        NSString *folder = [NSString stringWithUTF8String:argv[1]];
        NSString *base = [folder stringByAppendingPathComponent:@"icon_128x128"];
        return Render(128, [base stringByAppendingString:@".png"]) &&
               Render(256, [base stringByAppendingString:@"@2x.png"]) ? 0 : 1;
    }
}
