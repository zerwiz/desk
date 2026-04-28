#!/bin/bash
# Discovery script for desk project
echo "Discovering project structure..."

find . -type f -name "*.ex" -o -name "*.exs" -o -name "*.tsx" -o -name "*.ts" | head -100
