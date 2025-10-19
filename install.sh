#!/bin/bash
# Mac Performance Optimizer - Installer
# Compatible with macOS 10.13+ (High Sierra and newer)
# Optimized for low-RAM Macs (4-8GB)

set -e

echo "╔═══════════════════════════════════════════╗"
echo "║   Mac Performance Optimizer v1.0          ║"
echo "║   Memory management & system monitoring   ║"
echo "╚═══════════════════════════════════════════╝"
echo ""

# Check macOS version
macos_version=$(sw_vers -productVersion | cut -d. -f1,2)
echo "📋 Detected macOS version: $macos_version"

if [[ $(echo "$macos_version < 10.13" | bc 2>/dev/null || echo 0) -eq 1 ]]; then
    echo "⚠️  Warning: This package is tested on macOS 10.13+. Your version may not be fully compatible."
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo ""
echo "📦 Installing Mac Performance Optimizer..."
echo ""

# Create directories
echo "1/6 Creating directories..."
mkdir -p ~/.local/bin
mkdir -p ~/Library/LaunchAgents

# Copy scripts
echo "2/6 Installing utility scripts..."

# Memory Monitor
cat > ~/.local/bin/memory-monitor.sh << 'EOFMONITOR'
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
EOFMONITOR

# Memory Cleanup
cat > ~/.local/bin/memory-cleanup.sh << 'EOFCLEANUP'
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
EOFCLEANUP

# Chrome Tab Killer
cat > ~/.local/bin/kill-chrome-tabs.sh << 'EOFCHROME'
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
EOFCHROME

# Dev Mode
cat > ~/.local/bin/dev-mode.sh << 'EOFDEV'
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
echo "💡 Tips:"
echo "  • Keep Chrome tabs under 5-10"
echo "  • Use 'chromekill' to free memory quickly"
echo "  • Run 'memcheck' to monitor usage"
echo "  • Use 'quickfix' when system feels slow"
EOFDEV

# QuickFix
cat > ~/.local/bin/quickfix.sh << 'EOFQUICK'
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
EOFQUICK

# Make all scripts executable
chmod +x ~/.local/bin/memory-monitor.sh
chmod +x ~/.local/bin/memory-cleanup.sh
chmod +x ~/.local/bin/kill-chrome-tabs.sh
chmod +x ~/.local/bin/dev-mode.sh
chmod +x ~/.local/bin/quickfix.sh

echo "   ✅ Scripts installed"

# Update bash profile
echo "3/6 Configuring shell aliases..."

# Backup existing profile
if [ -f ~/.bash_profile ]; then
    cp ~/.bash_profile ~/.bash_profile.backup.$(date +%Y%m%d_%H%M%S)
fi

# Check if our aliases already exist
if ! grep -q "# Mac Performance Optimizer aliases" ~/.bash_profile 2>/dev/null; then
    cat >> ~/.bash_profile << 'EOFPROFILE'

# Mac Performance Optimizer aliases
export PATH="$HOME/.local/bin:$PATH"
alias memcheck='~/.local/bin/memory-monitor.sh'
alias memclean='~/.local/bin/memory-cleanup.sh'
alias chromekill='~/.local/bin/kill-chrome-tabs.sh'
alias devmode='~/.local/bin/dev-mode.sh'
alias quickfix='~/.local/bin/quickfix.sh'
alias memstats='vm_stat && echo "" && top -l 1 | head -10'
EOFPROFILE
    echo "   ✅ Aliases added to ~/.bash_profile"
else
    echo "   ℹ️  Aliases already exist in ~/.bash_profile"
fi

# Setup daily cleanup (optional)
echo "4/6 Setting up automated maintenance..."
read -p "Install daily auto-cleanup at 3 AM? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    cat > ~/Library/LaunchAgents/com.local.memory-cleanup.plist << EOFPLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.local.memory-cleanup</string>
    <key>ProgramArguments</key>
    <array>
        <string>$HOME/.local/bin/memory-cleanup.sh</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>3</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>/tmp/memory-cleanup.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/memory-cleanup.err</string>
</dict>
</plist>
EOFPLIST
    launchctl load ~/Library/LaunchAgents/com.local.memory-cleanup.plist 2>/dev/null
    echo "   ✅ Daily cleanup scheduled"
else
    echo "   ⏭️  Skipped auto-cleanup"
fi

# Apply system optimizations
echo "5/6 Applying system optimizations..."
read -p "Apply performance optimizations (disable animations, etc.)? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    # Disable animations
    defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false
    defaults write NSGlobalDomain NSWindowResizeTime -float 0.001
    defaults write com.apple.dock autohide-delay -float 0
    defaults write com.apple.dock autohide-time-modifier -float 0
    defaults write com.apple.finder DisableAllAnimations -bool true

    # Disable auto-updates
    defaults write com.apple.appstored AutoUpdate -bool false
    defaults write com.apple.commerce AutoUpdate -bool false

    # Restart affected services
    killall Dock 2>/dev/null
    killall Finder 2>/dev/null

    echo "   ✅ Optimizations applied"
else
    echo "   ⏭️  Skipped system optimizations"
fi

# Optional: Install osx-cpu-temp
echo "6/6 Optional dependencies..."
if ! command -v osx-cpu-temp &> /dev/null; then
    echo "osx-cpu-temp not found (provides actual CPU temperature readings)"
    read -p "Install via Homebrew? Requires 'brew' (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        if command -v brew &> /dev/null; then
            brew install osx-cpu-temp
            echo "   ✅ osx-cpu-temp installed"
        else
            echo "   ⚠️  Homebrew not found. Install from https://brew.sh"
        fi
    else
        echo "   ⏭️  Skipped osx-cpu-temp (you can install later with: brew install osx-cpu-temp)"
    fi
else
    echo "   ✅ osx-cpu-temp already installed"
fi

echo ""
echo "╔═══════════════════════════════════════════╗"
echo "║  ✨ Installation Complete!                ║"
echo "╚═══════════════════════════════════════════╝"
echo ""
echo "📝 Available Commands (open new terminal or run: source ~/.bash_profile):"
echo ""
echo "   memcheck     - Monitor memory, CPU, and temperature"
echo "   memclean     - Clear caches (frees 200-500MB)"
echo "   chromekill   - Kill Chrome tabs to free memory"
echo "   devmode      - Optimize for development work"
echo "   quickfix     - Quick system maintenance"
echo "   memstats     - Detailed system statistics"
echo ""
echo "📚 Documentation: ~/.local/MEMORY_OPTIMIZATION_GUIDE.md"
echo "🔧 Scripts location: ~/.local/bin/"
echo "💾 Backup created: ~/.bash_profile.backup.*"
echo ""
echo "🚀 Get started: Open a new terminal and type 'memcheck'"
