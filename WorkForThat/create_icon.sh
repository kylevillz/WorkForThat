#!/bin/bash
# Script to generate app icons for WorkForThat

echo "Creating app icons for WorkForThat..."
echo ""

# Check if Pillow is installed
python3 -c "import PIL" 2>/dev/null
if [ $? -ne 0 ]; then
    echo "Pillow is not installed. Installing..."
    pip3 install --user Pillow
    if [ $? -ne 0 ]; then
        echo "Failed to install Pillow. Please install it manually:"
        echo "  pip3 install --user Pillow"
        echo "  or"
        echo "  pip3 install Pillow"
        exit 1
    fi
fi

# Run the icon generation script
python3 generate_icon.py

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ App icons created successfully!"
    echo "Icons are located in: WorkForThat/Assets.xcassets/AppIcon.appiconset/"
else
    echo ""
    echo "✗ Failed to generate icons. Please check the error messages above."
    exit 1
fi
