#!/bin/bash
# Start DESK UI - desk Phoenix App
# Executes: deps.get → compile → server
# All files should be in /home/zerwiz/desk/root

set -e

PROJECT_ROOT="/home/zerwiz/desk/root"
cd "$PROJECT_ROOT"

echo "🚀 Starting DESK UI (desk Phoenix App)"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "📁 Project root: $PROJECT_ROOT"
echo "📦 Total files: $(find . -type f -not -path './.git/*' -not -path '*/node_modules/*' | wc -l)"
echo ""
echo "═══════════════════════════════════════════════════════════"
echo ""

# Step 1: Format code
echo "🔧 Formatting code with mix format..."
mix format --check
if [ $? -ne 0 ]; then
  echo "⚠️  Formatting completed with warnings"
fi

# Step 2: Fetch dependencies
echo ""
echo "📦 Fetching dependencies (mix deps.get)..."
mix deps.get

# Step 3: Compile
echo ""
echo "🔨 Compiling project (mix compile)..."
mix compile

# Step 4: Start server
echo ""
echo "🚀 Starting Phoenix server..."
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "📡 Opening http://localhost:4000 in browser..."
echo "⏳ Server will run in background on port 4000"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""
echo "═══════════════════════════════════════════════════════════"
echo ""

# Start server
mix phx.server &
SERVER_PID=$!

# Wait for server to start
sleep 3

# Open browser
xdg-open "http://localhost:4000" &
BROWSER_PID=$!

echo ""
echo "✅ Server started successfully!"
echo "🌐 Access: http://localhost:4000"
echo ""
echo "To stop server, press Ctrl+C"
echo ""

# Handle Ctrl+C
trap "kill $SERVER_PID; kill $BROWSER_PID; exit" SIGINT SIGTERM

wait $SERVER_PID
