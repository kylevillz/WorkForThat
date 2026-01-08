#!/usr/bin/env python3
"""
Generate app icon for WorkForThat iOS app
Creates a modern, professional icon representing work, money, and time tracking
"""

from PIL import Image, ImageDraw, ImageFont
import os

def create_app_icon():
    # Create 1024x1024 image with transparent background
    size = 1024
    icon = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(icon)
    
    # Modern gradient background colors
    # Primary: Deep blue/purple gradient (professional, finance-related)
    center_x, center_y = size // 2, size // 2
    
    # Create gradient background
    for y in range(size):
        # Gradient from top to bottom: darker blue to lighter blue
        ratio = y / size
        r = int(30 + (60 - 30) * ratio)
        g = int(50 + (100 - 50) * ratio)
        b = int(120 + (180 - 120) * ratio)
        
        draw.rectangle([(0, y), (size, y + 1)], fill=(r, g, b, 255))
    
    # Add rounded rectangle overlay for modern look
    padding = 80
    corner_radius = 120
    overlay_rect = [
        padding, padding,
        size - padding, size - padding
    ]
    
    # Draw rounded rectangle with slight transparency
    overlay = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    overlay_draw = ImageDraw.Draw(overlay)
    
    # Create rounded rectangle path
    overlay_draw.rounded_rectangle(
        overlay_rect,
        radius=corner_radius,
        fill=(255, 255, 255, 240)
    )
    
    # Composite overlay onto icon
    icon = Image.alpha_composite(icon, overlay)
    draw = ImageDraw.Draw(icon)
    
    # Draw main icon elements: Clock + Dollar sign combination
    # Clock face
    clock_center_x = center_x
    clock_center_y = center_y - 40
    clock_radius = 200
    
    # Clock circle
    clock_rect = [
        clock_center_x - clock_radius,
        clock_center_y - clock_radius,
        clock_center_x + clock_radius,
        clock_center_y + clock_radius
    ]
    draw.ellipse(clock_rect, fill=(50, 100, 200, 255), outline=(30, 70, 150, 255), width=15)
    
    # Clock hands (pointing to 3 o'clock - representing time/money)
    # Hour hand (shorter)
    hour_length = clock_radius * 0.5
    hour_angle = 0  # 3 o'clock
    hour_end_x = clock_center_x + hour_length * 0.7
    hour_end_y = clock_center_y
    draw.line([(clock_center_x, clock_center_y), (hour_end_x, hour_end_y)], 
              fill=(255, 255, 255, 255), width=20)
    
    # Minute hand (longer)
    minute_length = clock_radius * 0.7
    minute_end_x = clock_center_x + minute_length * 0.9
    minute_end_y = clock_center_y
    draw.line([(clock_center_x, clock_center_y), (minute_end_x, minute_end_y)], 
              fill=(255, 255, 255, 255), width=15)
    
    # Clock center dot
    dot_radius = 20
    draw.ellipse([
        clock_center_x - dot_radius,
        clock_center_y - dot_radius,
        clock_center_x + dot_radius,
        clock_center_y + dot_radius
    ], fill=(255, 255, 255, 255))
    
    # Dollar sign below clock
    dollar_y = clock_center_y + clock_radius + 80
    dollar_size = 180
    
    # Dollar sign ($)
    # Vertical line
    draw.rectangle([
        clock_center_x - 8,
        dollar_y - dollar_size // 2,
        clock_center_x + 8,
        dollar_y + dollar_size // 2
    ], fill=(50, 200, 100, 255))
    
    # Top curve (S shape top)
    top_curve_rect = [
        clock_center_x - 60,
        dollar_y - dollar_size // 2 - 20,
        clock_center_x + 60,
        dollar_y - dollar_size // 4
    ]
    draw.arc(top_curve_rect, start=0, end=180, fill=(50, 200, 100, 255), width=16)
    
    # Bottom curve (S shape bottom)
    bottom_curve_rect = [
        clock_center_x - 60,
        dollar_y - dollar_size // 4,
        clock_center_x + 60,
        dollar_y + dollar_size // 2 + 20
    ]
    draw.arc(bottom_curve_rect, start=180, end=360, fill=(50, 200, 100, 255), width=16)
    
    # Add subtle shadow/glow effect
    shadow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    shadow_draw = ImageDraw.Draw(shadow)
    shadow_draw.ellipse(
        [center_x - 300, center_y - 300, center_x + 300, center_y + 300],
        fill=(0, 0, 0, 30)
    )
    icon = Image.alpha_composite(icon, shadow)
    
    return icon

def create_dark_icon():
    """Create dark mode variant"""
    size = 1024
    icon = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(icon)
    
    # Dark background gradient
    for y in range(size):
        ratio = y / size
        r = int(15 + (25 - 15) * ratio)
        g = int(20 + (35 - 20) * ratio)
        b = int(30 + (50 - 30) * ratio)
        draw.rectangle([(0, y), (size, y + 1)], fill=(r, g, b, 255))
    
    # Rounded rectangle overlay (darker)
    padding = 80
    corner_radius = 120
    overlay_rect = [padding, padding, size - padding, size - padding]
    
    overlay = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    overlay_draw = ImageDraw.Draw(overlay)
    overlay_draw.rounded_rectangle(
        overlay_rect,
        radius=corner_radius,
        fill=(30, 30, 35, 250)
    )
    
    icon = Image.alpha_composite(icon, overlay)
    draw = ImageDraw.Draw(icon)
    
    # Same clock and dollar design but with lighter colors
    center_x, center_y = size // 2, size // 2
    clock_center_x = center_x
    clock_center_y = center_y - 40
    clock_radius = 200
    
    clock_rect = [
        clock_center_x - clock_radius,
        clock_center_y - clock_radius,
        clock_center_x + clock_radius,
        clock_center_y + clock_radius
    ]
    draw.ellipse(clock_rect, fill=(80, 150, 255, 255), outline=(60, 120, 220, 255), width=15)
    
    hour_length = clock_radius * 0.5
    hour_end_x = clock_center_x + hour_length * 0.7
    hour_end_y = clock_center_y
    draw.line([(clock_center_x, clock_center_y), (hour_end_x, hour_end_y)], 
              fill=(255, 255, 255, 255), width=20)
    
    minute_length = clock_radius * 0.7
    minute_end_x = clock_center_x + minute_length * 0.9
    minute_end_y = clock_center_y
    draw.line([(clock_center_x, clock_center_y), (minute_end_x, minute_end_y)], 
              fill=(255, 255, 255, 255), width=15)
    
    dot_radius = 20
    draw.ellipse([
        clock_center_x - dot_radius,
        clock_center_y - dot_radius,
        clock_center_x + dot_radius,
        clock_center_y + dot_radius
    ], fill=(255, 255, 255, 255))
    
    dollar_y = clock_center_y + clock_radius + 80
    dollar_size = 180
    
    draw.rectangle([
        clock_center_x - 8,
        dollar_y - dollar_size // 2,
        clock_center_x + 8,
        dollar_y + dollar_size // 2
    ], fill=(100, 255, 150, 255))
    
    top_curve_rect = [
        clock_center_x - 60,
        dollar_y - dollar_size // 2 - 20,
        clock_center_x + 60,
        dollar_y - dollar_size // 4
    ]
    draw.arc(top_curve_rect, start=0, end=180, fill=(100, 255, 150, 255), width=16)
    
    bottom_curve_rect = [
        clock_center_x - 60,
        dollar_y - dollar_size // 4,
        clock_center_x + 60,
        dollar_y + dollar_size // 2 + 20
    ]
    draw.arc(bottom_curve_rect, start=180, end=360, fill=(100, 255, 150, 255), width=16)
    
    return icon

def create_tinted_icon():
    """Create tinted variant (for iOS tinted appearance)"""
    # Start with base icon and apply tint
    icon = create_app_icon()
    
    # Apply a subtle blue tint overlay
    tint = Image.new('RGBA', icon.size, (100, 150, 255, 40))
    icon = Image.alpha_composite(icon, tint)
    
    return icon

if __name__ == '__main__':
    # Create output directory if it doesn't exist
    output_dir = 'WorkForThat/Assets.xcassets/AppIcon.appiconset'
    os.makedirs(output_dir, exist_ok=True)
    
    # Generate icons
    print("Generating app icons...")
    
    # Main icon
    main_icon = create_app_icon()
    main_icon.save(f'{output_dir}/AppIcon-1024.png', 'PNG')
    print("✓ Created AppIcon-1024.png")
    
    # Dark mode icon
    dark_icon = create_dark_icon()
    dark_icon.save(f'{output_dir}/AppIcon-1024-dark.png', 'PNG')
    print("✓ Created AppIcon-1024-dark.png")
    
    # Tinted icon
    tinted_icon = create_tinted_icon()
    tinted_icon.save(f'{output_dir}/AppIcon-1024-tinted.png', 'PNG')
    print("✓ Created AppIcon-1024-tinted.png")
    
    print("\nAll icons generated successfully!")
    print(f"Icons saved to: {output_dir}")
