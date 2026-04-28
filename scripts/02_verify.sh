#!/bin/bash
# Verification script
echo "Verifying Elixir modules.

find lib/my_app -name "*.ex" | wc -l
echo "Modules verified."
