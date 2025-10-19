#!/bin/bash
# Aggressive memory cleanup script for low-RAM Mac
# Run this daily or when system feels sluggish

echo "🧹 Starting memory cleanup..."

# Clear user caches
echo "Clearing browser caches..."
rm -rf ~/Library/Caches/Google/Chrome/Default/Cache/* 2>/dev/null
rm -rf ~/Library/Caches/Google/Chrome/Default/Code\ Cache/* 2>/dev/null
rm -rf ~/Library/Caches/com.apple.Safari/* 2>/dev/null

# Clear dev tool caches
echo "Clearing dev tool caches..."
rm -rf ~/Library/Caches/pip/* 2>/dev/null
rm -rf ~/Library/Caches/npm/* 2>/dev/null
rm -rf ~/.npm/_cacache/* 2>/dev/null

# Clear old cache files
echo "Removing old cache files..."
find ~/Library/Caches -type f -atime +7 -delete 2>/dev/null

# Show memory stats
echo ""
echo "📊 Memory status:"
vm_stat | perl -ne '/page size of (\d+)/ and $size=$1; /Pages\s+([^:]+)[^\d]+(\d+)/ and printf("%-16s % 16.2f MB\n", "$1:", $2 * $size / 1048576);'

echo ""
du -sh ~/Library/Caches 2>/dev/null | awk '{print "Cache size: " $1}'

echo ""
echo "✅ Cleanup complete!"
