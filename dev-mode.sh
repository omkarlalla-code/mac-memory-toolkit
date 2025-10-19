#!/bin/bash
# Optimize system for development work
# Kills non-essential processes to maximize available RAM

echo "🚀 Entering dev mode - optimizing for development..."

# Kill Chrome if it's using too much memory
CHROME_MEM=$(ps aux | grep "Google Chrome" | grep -v grep | awk '{sum+=$4} END {print sum}')
if (( $(echo "$CHROME_MEM > 15" | bc -l) )); then
    echo "⚠️  Chrome is using ${CHROME_MEM}% of RAM"
    read -p "Kill Chrome? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        killall "Google Chrome" 2>/dev/null
        echo "✅ Chrome killed"
    fi
fi

# Run cleanup
~/.local/bin/memory-cleanup.sh

# Show available memory for dev work
echo ""
echo "💻 System ready for development:"
free_mb=$(vm_stat | perl -ne '/page size of (\d+)/ and $size=$1; /Pages free[^\d]+(\d+)/ and printf("%d", $1 * $size / 1048576);')
inactive_mb=$(vm_stat | perl -ne '/page size of (\d+)/ and $size=$1; /Pages inactive[^\d]+(\d+)/ and printf("%d", $1 * $size / 1048576);')
available=$((free_mb + inactive_mb))
echo "Available RAM: ${available}MB"
echo ""
echo "Recommended for your 4GB system:"
echo "  • Keep Chrome tabs under 5"
echo "  • Use 'chromekill' to free memory quickly"
echo "  • Run 'memcheck' to monitor usage"
echo "  • Restart daily if possible"
