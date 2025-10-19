#!/bin/bash
# Memory monitoring script - shows what's consuming RAM

echo "🔍 Top memory consumers:"
echo ""

# Show top 10 processes by memory
ps aux | sort -rk 4,4 | head -n 11 | awk 'NR==1 {print $0} NR>1 {printf "%-20s %6.1f%% %s\n", substr($11,1,20), $4, $11}'

echo ""
echo "📊 Memory breakdown:"
vm_stat | perl -ne '/page size of (\d+)/ and $size=$1; /Pages\s+([^:]+)[^\d]+(\d+)/ and printf("%-16s % 16.2f MB\n", "$1:", $2 * $size / 1048576);'

echo ""
echo "💾 Disk usage:"
df -h / | awk 'NR==2 {print "Used: "$3" / "$2" ("$5")"}'

echo ""
echo "🔄 Swap activity:"
sysctl vm.swapusage | awk '{print $0}'

echo ""
echo "🌡️  Temperature & CPU:"
# CPU load averages
uptime | awk -F'load average:' '{print "Load avg: " $2}'

# Try to get CPU temperature (may require sudo)
if command -v osx-cpu-temp &> /dev/null; then
    osx-cpu-temp
elif sudo -n powermetrics --samplers smc -i1 -n1 2>/dev/null | grep -q "CPU"; then
    sudo powermetrics --samplers smc -i1 -n1 2>&1 | grep "CPU die temperature" | head -1
else
    # Fallback: estimate stress from CPU usage
    cpu_usage=$(top -l 1 | grep "CPU usage" | awk '{print $3}' | sed 's/%//')
    idle=$(top -l 1 | grep "CPU usage" | awk '{print $7}' | sed 's/%//')
    echo "CPU usage: ${cpu_usage}% user, ${idle}% idle"

    # Rough heat indicator based on load
    load=$(uptime | awk -F'load average:' '{print $2}' | awk '{print $1}' | sed 's/,//')
    heat_level=$(echo "$load" | awk '{
        if ($1 > 3) print "🔥 HIGH (system under stress)"
        else if ($1 > 2) print "🟡 MODERATE"
        else print "✅ NORMAL"
    }')
    echo "Heat estimate: $heat_level"
    echo ""
    echo "Note: For actual temp readings, install osx-cpu-temp:"
    echo "  brew install osx-cpu-temp"
fi
