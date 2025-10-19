#!/bin/bash
# Kill Chrome renderer processes to free memory
# Keeps Chrome open but closes all tabs

echo "🔪 Killing Chrome tab processes..."

CHROME_PIDS=$(ps aux | grep "Chrome Helper (Renderer)" | grep -v grep | awk '{print $2}')

if [ -z "$CHROME_PIDS" ]; then
    echo "No Chrome tabs found running"
    exit 0
fi

COUNT=$(echo "$CHROME_PIDS" | wc -l | xargs)
echo "Found $COUNT Chrome tab processes"

echo "$CHROME_PIDS" | xargs kill 2>/dev/null

sleep 2

REMAINING=$(ps aux | grep "Chrome Helper (Renderer)" | grep -v grep | wc -l | xargs)
echo "✅ Closed $((COUNT - REMAINING)) tabs"
echo "Memory freed: ~$((COUNT * 50))MB (estimated)"

# Show current memory
free_mb=$(vm_stat | perl -ne '/page size of (\d+)/ and $size=$1; /Pages free[^\d]+(\d+)/ and printf("%d", $1 * $size / 1048576);')
echo "Free memory: ${free_mb}MB"
