#!/bin/bash

# AWS Security Group Exporter - Installation Script
# This script installs Python 3 (if needed) and all required dependencies

set -e

echo "=== AWS Security Group Exporter - Installation ==="
echo ""

# Detect OS
OS="unknown"
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="linux"
fi

# Check for Python 3
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
    echo "✓ Python 3 found: $PYTHON_VERSION"
else
    echo "✗ Python 3 not found. Installing..."
    
    if [[ "$OS" == "macos" ]]; then
        if command -v brew &> /dev/null; then
            echo "  Installing Python 3 via Homebrew..."
            brew install python3
        else
            echo "  Error: Homebrew not found. Please install Python 3 manually:"
            echo "    - Install Homebrew: /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
            echo "    - Then run: brew install python3"
            exit 1
        fi
    elif [[ "$OS" == "linux" ]]; then
        if command -v apt-get &> /dev/null; then
            echo "  Installing Python 3 via apt..."
            sudo apt-get update
            sudo apt-get install -y python3 python3-pip python3-venv
        elif command -v yum &> /dev/null; then
            echo "  Installing Python 3 via yum..."
            sudo yum install -y python3 python3-pip
        elif command -v dnf &> /dev/null; then
            echo "  Installing Python 3 via dnf..."
            sudo dnf install -y python3 python3-pip
        else
            echo "  Error: Could not detect package manager. Please install Python 3 manually."
            exit 1
        fi
    else
        echo "  Error: Unsupported OS. Please install Python 3 manually."
        exit 1
    fi
    
    echo "✓ Python 3 installed successfully"
fi

# Check for pip
if command -v pip3 &> /dev/null; then
    echo "✓ pip3 found"
else
    echo "✗ pip3 not found. Installing..."
    python3 -m ensurepip --upgrade 2>/dev/null || {
        if [[ "$OS" == "macos" ]]; then
            curl https://bootstrap.pypa.io/get-pip.py -o get-pip.py
            python3 get-pip.py
            rm get-pip.py
        elif [[ "$OS" == "linux" ]]; then
            sudo apt-get install -y python3-pip 2>/dev/null || sudo yum install -y python3-pip 2>/dev/null
        fi
    }
    echo "✓ pip3 installed"
fi

echo ""
echo "=== Installing Python Dependencies ==="

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Install requirements
pip3 install -r "$SCRIPT_DIR/requirements.txt"

echo ""
echo "=== Installation Complete ==="
echo ""
echo "Next steps:"
echo "  1. Copy .env.example to .env and add your AWS credentials:"
echo "     cp .env.example .env"
echo ""
echo "  2. Edit .env with your AWS credentials"
echo ""
echo "  3. Run the script:"
echo "     python3 export_security_groups.py"
echo ""
