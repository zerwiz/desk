#!/bin/bash
# Generate Reports Script
echo "Generating migration reports.

find lib/my_app -name "*.ex" | wc -l
mix coverage
echo "Reports generated: /reports/"
