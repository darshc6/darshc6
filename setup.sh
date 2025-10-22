#!/bin/bash
# Setup script for Retail Product Scraper

echo "================================"
echo "Retail Product Scraper - Setup"
echo "================================"
echo ""

# Check Python version
echo "Checking Python version..."
python_version=$(python3 --version 2>&1 | awk '{print $2}')
echo "Found Python $python_version"

# Create virtual environment (optional)
echo ""
read -p "Create virtual environment? (recommended) [y/N]: " create_venv

if [[ $create_venv =~ ^[Yy]$ ]]; then
    echo "Creating virtual environment..."
    python3 -m venv venv

    echo "Activating virtual environment..."
    source venv/bin/activate

    echo "Virtual environment created and activated."
    echo "To activate it later, run: source venv/bin/activate"
fi

# Install dependencies
echo ""
echo "Installing dependencies..."
pip install -r requirements.txt

if [ $? -eq 0 ]; then
    echo ""
    echo "================================"
    echo "✓ Setup completed successfully!"
    echo "================================"
    echo ""
    echo "To get started:"
    echo "  python main.py --list-sites"
    echo "  python main.py https://www.aloyoga.com"
    echo ""
    echo "For more examples, see PROJECT_README.md"
else
    echo ""
    echo "================================"
    echo "✗ Setup failed!"
    echo "================================"
    echo "Please check the error messages above and try again."
    exit 1
fi
