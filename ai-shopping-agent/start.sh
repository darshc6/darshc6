#!/bin/bash

# AI Shopping Agent - Quick Start Script

echo "🛍️  AI Shopping Agent - Starting..."
echo ""

# Check if .env exists
if [ ! -f .env ]; then
    echo "⚠️  No .env file found. Creating from .env.example..."
    cp .env.example .env
    echo "✅ Created .env file"
    echo ""
    echo "⚠️  IMPORTANT: Please edit .env and add your Anthropic API key!"
    echo "   Get your API key from: https://console.anthropic.com"
    echo ""
    read -p "Press Enter once you've added your API key to .env..."
fi

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
    echo "📦 Installing dependencies..."
    npm install
    echo ""
fi

echo "🚀 Starting development server..."
echo ""
echo "Open your browser at: http://localhost:3000"
echo ""

npm run dev
