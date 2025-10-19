#!/bin/bash
# Quick system maintenance and fixes
# Run this when your Mac feels sluggish

echo "🔧 Running QuickFix..."
echo ""

# Memory cleanup
echo "1️⃣  Cleaning caches..."
rm -rf ~/Library/Caches/Google/Chrome/Default/Cache/* 2>/dev/null
rm -rf ~/Library/Caches/Google/Chrome/Default/Code\ Cache/* 2>/dev/null
rm -rf ~/Library/Caches/com.apple.Safari/* 2>/dev/null
rm -rf ~/Library/Caches/pip/* 2>/dev/null
rm -rf ~/Library/Caches/npm/* 2>/dev/null
find ~/Library/Caches -type f -atime +7 -delete 2>/dev/null
echo "   ✅ Caches cleared"

# Check and report swap
swap_used=$(sysctl vm.swapusage | awk '{print $7}' | sed 's/M//')
if (( $(echo "$swap_used > 200" | bc -l 2>/dev/null || echo 0) )); then
    echo "   ⚠️  High swap usage: ${swap_used}MB - Consider restarting"
fi

# Restart common services that can hang
echo ""
echo "2️⃣  Restarting services..."
killall Dock 2>/dev/null && echo "   ✅ Dock restarted"
killall Finder 2>/dev/null && echo "   ✅ Finder restarted"

# DNS cache flush
echo ""
echo "3️⃣  Flushing DNS cache..."
sudo dscacheutil -flushcache 2>/dev/null && sudo killall -HUP mDNSResponder 2>/dev/null && echo "   ✅ DNS cache flushed" || echo "   ⚠️  Requires sudo password for DNS flush"

# Check for resource hogs
echo ""
echo "4️⃣  Checking for resource hogs..."
high_cpu=$(ps aux | awk '$3 > 20 {print $11}' | grep -v "CPU" | head -3)
if [ -n "$high_cpu" ]; then
    echo "   ⚠️  High CPU processes found:"
    ps aux | awk '$3 > 20 {printf "      %s (%.1f%%)\n", $11, $3}' | head -3
else
    echo "   ✅ No CPU hogs detected"
fi

high_mem=$(ps aux | awk '$4 > 10 {print $11}' | grep -v "MEM" | head -3)
if [ -n "$high_mem" ]; then
    echo "   ⚠️  High memory processes found:"
    ps aux | awk '$4 > 10 {printf "      %s (%.1f%%)\n", $11, $4}' | head -3
else
    echo "   ✅ No memory hogs detected"
fi

# Temperature check
echo ""
echo "5️⃣  Temperature check..."
if command -v osx-cpu-temp &> /dev/null; then
    temp=$(osx-cpu-temp -c)
    temp_num=$(echo $temp | sed 's/°C//')
    if (( $(echo "$temp_num > 75" | bc -l) )); then
        echo "   🔥 Hot: $temp - Consider closing apps"
    elif (( $(echo "$temp_num > 60" | bc -l) )); then
        echo "   🟡 Warm: $temp - Normal under load"
    else
        echo "   ✅ Cool: $temp"
    fi
else
    echo "   ℹ️  Install osx-cpu-temp for temp monitoring"
fi

# Final status
echo ""
echo "6️⃣  Current system status:"
free_mb=$(vm_stat | perl -ne '/page size of (\d+)/ and $size=$1; /Pages free[^\d]+(\d+)/ and printf("%d", $1 * $size / 1048576);')
inactive_mb=$(vm_stat | perl -ne '/page size of (\d+)/ and $size=$1; /Pages inactive[^\d]+(\d+)/ and printf("%d", $1 * $size / 1048576);')
available=$((free_mb + inactive_mb))
echo "   Available RAM: ${available}MB"

load=$(uptime | awk -F'load average:' '{print $2}' | awk '{print $1}' | sed 's/,//')
echo "   Load average: $load"

# Recommendations
echo ""
echo "💡 Recommendations:"
if (( $(echo "$swap_used > 300" | bc -l 2>/dev/null || echo 0) )); then
    echo "   • Restart your Mac to clear swap"
fi
if (( $(echo "$available < 500" | bc -l) )); then
    echo "   • Low memory - close some apps or run 'chromekill'"
fi
if (( $(echo "$load > 2.5" | bc -l 2>/dev/null || echo 0) )); then
    echo "   • High load - check running processes with 'memcheck'"
fi

echo ""
echo "✨ QuickFix complete!"
