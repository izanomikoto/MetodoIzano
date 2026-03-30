#!/usr/bin/env python3
import Cocoa
import AppKit

def create_icon():
    size = 1024
    
    view = AppKit.NSView.alloc().initWithFrame_(AppKit.NSRect(0, 0, size, size))
    
    gradient = AppKit.NSGradient.alloc().initWithStartingColor_endingColor_(
        NSColor.colorWithRed_green_blue_alpha_(1.0, 0.65, 0.0, 1.0),
        NSColor.colorWithRed_green_blue_alpha_(1.0, 0.65, 0.0, 0.7)
    )
    
    path = AppKit.NSBezierPath.bezierPathWithRoundedRect_xRadius_yRadius_(
        AppKit.NSRect(0, 0, size, size), 0, 0
    )
    gradient.drawInPath_angle_(path, 0)
    
    font = AppKit.NSFont.systemFontOfSize_weight_(60, AppKit.NSFontWeightBold)
    attrs = {
        AppKit.NSFontAttributeName: font,
        AppKit.NSForegroundColorAttributeName: AppKit.NSColor.white
    }
    
    text = "い"
    attrs2 = {
        AppKit.NSFontAttributeName: AppKit.NSFont.systemFontOfSize_weight_(60, AppKit.NSFontWeightBold),
        AppKit.NSForegroundColorAttributeName: AppKit.NSColor.white
    }
    text_size = text.sizeWithAttributes_(attrs2)
    text_point = AppKit.NSPoint((size - text_size.width) / 2, size / 2 + 20)
    text.drawAtPoint_withAttributes_(text_point, attrs2)
    
    font2 = AppKit.NSFont.systemFontOfSize_weight_(18, AppKit.NSFontWeightHeavy)
    attrs3 = {
        AppKit.NSFontAttributeName: font2,
        AppKit.NSForegroundColorAttributeName: AppKit.NSColor.white
    }
    text2 = "IZANO"
    text2_size = text2.sizeWithAttributes_(attrs3)
    text2_point = AppKit.NSPoint((size - text2_size.width) / 2, size / 2 - 50)
    text2.drawAtPoint_withAttributes_(text2_point, attrs3)
    
    bitmap = AppKit.NSBitmapImageRep.alloc()
    bitmap.initWithFocusedViewRect_(AppKit.NSRect(0, 0, size, size))
    
    return bitmap

def save_icon(bitmap, filepath):
    data = bitmap.representationUsingType_properties_(AppKit.NSBitmapImageFileTypePNG, None)
    data.writeToFile_atomically_(filepath, False)
    print(f"Created: {filepath}")

base_path = "/Users/izano/Documents/Método IZANO/IZANOApp/Resources/Assets.xcassets/AppIcon.appiconset"

sizes = [16, 32, 64, 128, 256, 512, 1024]

bitmap_full = create_icon()

for size in sizes:
    if size == 1024:
        bitmap = bitmap_full
    else:
        bitmap = AppKit.NSBitmapImageRep.alloc().initWithFocusedViewRect_(
            AppKit.NSRect(0, 0, size, size)
        )
    
    save_icon(bitmap, f"{base_path}/icon_{size}.png")

print("Icon generation complete!")
