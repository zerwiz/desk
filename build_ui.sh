#!/bin/bash

# Build Way of Pi Terminal UI
# Migrated from React to Phoenix + Ash

set -e

cd "$HOME/CodeP/root"

# Setup fresh build
if [ ! -d ".build" ]; then
  echo "Creating build directory..."
  mkdir -p build
fi

# Compile Phoenix
echo "Compiling Phoenix application..."
mix compile

# Create release
echo "Creating release..."
mix release

echo "✅ Build complete!"
echo "Release located at: build/term_release"
