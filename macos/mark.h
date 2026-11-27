#pragma once
#import <AppKit/AppKit.h>

// One N and two note heads: a double-note monogram, drawn in a 64-unit square.
static inline void DrawNoisMark(NSRect frame, NSColor *ink) {
    [NSGraphicsContext saveGraphicsState];
    NSAffineTransform *transform = [NSAffineTransform transform];
    [transform translateXBy:NSMinX(frame) yBy:NSMaxY(frame)];
    [transform scaleXBy:NSWidth(frame) / 64.0 yBy:-NSHeight(frame) / 64.0];
    [transform concat];
    NSBezierPath *stem = [NSBezierPath bezierPath];
    [stem moveToPoint:NSMakePoint(19, 45)];
    [stem lineToPoint:NSMakePoint(19, 18)];
    [stem lineToPoint:NSMakePoint(45, 43)];
    [stem lineToPoint:NSMakePoint(45, 16)];
    stem.lineWidth = 5.4;
    stem.lineCapStyle = NSLineCapStyleRound;
    stem.lineJoinStyle = NSLineJoinStyleRound;
    [ink setStroke];
    [stem stroke];
    [ink setFill];
    [[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(11, 42, 11, 8)] fill];
    [[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(37, 40, 11, 8)] fill];
    [NSGraphicsContext restoreGraphicsState];
}
