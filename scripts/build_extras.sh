#!/bin/bash
# Build extras script
echo "Building additional project components..."
mix deps.get
mix compile
echo "Build completed!"
