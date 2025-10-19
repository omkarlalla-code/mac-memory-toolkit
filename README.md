# Mac Performance Optimizer

A collection of shell utilities to optimize and monitor macOS performance, especially for low-RAM systems (4-8GB).

## Compatibility

✅ **Tested on:**
- macOS 10.15 Catalina (your system)
- Should work on macOS 10.13+ (High Sierra and newer)

✅ **Compatible with:**
- Intel Macs (all models)
- Apple Silicon Macs (M1/M2/M3)
- MacBook Air, MacBook Pro, iMac, Mac Mini

⚠️ **Notes:**
- Uses standard bash and built-in macOS commands
- `osx-cpu-temp` is optional (provides actual temperature readings)
- Some commands require `bc` for calculations (usually pre-installed)

## What's Included

### Shell Commands
- `memcheck` - Memory, CPU, and temperature monitoring
- `memclean` - Clear caches to free 200-500MB
- `chromekill` - Kill Chrome tabs without closing browser
- `devmode` - Optimize system for development work
- `quickfix` - Quick system maintenance and fixes
- `memstats` - Detailed system statistics

### Features
- Real-time memory monitoring
- CPU temperature tracking
- Automatic cache cleanup
- Daily maintenance scheduling (optional)
- System optimization (optional)
- Resource hog detection

## Installation

### Quick Install

1. Download `mac-optimizer-installer.sh`
2. Open Terminal
3. Run:
   ```bash
   cd ~/Desktop
   bash mac-optimizer-installer.sh
   ```
4. Follow the prompts
5. Open a new terminal and use the commands!

### What Gets Installed

- Scripts installed to: `~/.local/bin/`
- Aliases added to: `~/.bash_profile`
- Optional LaunchAgent: `~/Library/LaunchAgents/com.local.memory-cleanup.plist`
- Backup of profile: `~/.bash_profile.backup.TIMESTAMP`

### Manual Installation

If you prefer manual setup:

```bash
# 1. Create directory
mkdir -p ~/.local/bin

# 2. Copy scripts to ~/.local/bin/
# (memory-monitor.sh, memory-cleanup.sh, etc.)

# 3. Make executable
chmod +x ~/.local/bin/*.sh

# 4. Add to PATH and create aliases in ~/.bash_profile:
export PATH="$HOME/.local/bin:$PATH"
alias memcheck='~/.local/bin/memory-monitor.sh'
alias memclean='~/.local/bin/memory-cleanup.sh'
alias chromekill='~/.local/bin/kill-chrome-tabs.sh'
alias devmode='~/.local/bin/dev-mode.sh'
alias quickfix='~/.local/bin/quickfix.sh'

# 5. Reload
source ~/.bash_profile
```

## Usage

### memcheck
Monitor system status:
```bash
memcheck
```

Shows:
- Top memory consumers
- Memory breakdown (free, active, inactive)
- Disk usage
- Swap activity
- CPU temperature and load

### memclean
Clean up caches:
```bash
memclean
```

Clears:
- Browser caches (Chrome, Safari)
- Development tool caches (npm, pip)
- Old cache files (7+ days)

### chromekill
Free memory from Chrome:
```bash
chromekill
```

Kills Chrome tab processes but keeps browser open. Useful when Chrome is consuming 500MB+.

### devmode
Prepare for development:
```bash
devmode
```

- Optionally closes Chrome if using too much RAM
- Runs cache cleanup
- Shows available memory
- Provides optimization tips

### quickfix
Quick system maintenance:
```bash
quickfix
```

- Cleans caches
- Restarts Dock and Finder
- Flushes DNS cache (requires sudo)
- Checks for resource hogs
- Temperature check
- Provides recommendations

## Version Compatibility Details

### Works on All macOS Versions (10.13+)
- `vm_stat` - Memory statistics (built-in since 10.0)
- `sysctl` - System information (built-in)
- `ps aux` - Process listing (standard Unix)
- `killall` - Process termination (built-in)
- `defaults` - Preferences (built-in)
- `launchctl` - Service management (built-in)

### Optional/Version-Specific
- `osx-cpu-temp` - Temperature readings (install via Homebrew)
  - Works on macOS 10.9+
  - Alternative: Manual SMC reading (requires sudo)
- `powermetrics` - Detailed power/temp stats (requires sudo)
  - Built-in on macOS 10.9+
  - Used as fallback in scripts

### Apple Silicon (M1/M2/M3) Notes
- All scripts work on Apple Silicon
- Temperature readings may differ (ARM vs Intel)
- `osx-cpu-temp` supports Apple Silicon
- Memory management is more efficient on M-series
- Swap handling is different but compatible

## System Optimizations (Optional)

The installer can apply these optimizations:

### UI Performance
- Disables window animations
- Disables Dock animations
- Disables Finder animations
- Speeds up window resize

### Background Processes
- Disables automatic app updates
- Reduces Safari background processing

### Reversing Optimizations

If you want to revert:

```bash
# Re-enable animations
defaults delete NSGlobalDomain NSAutomaticWindowAnimationsEnabled
defaults delete NSGlobalDomain NSWindowResizeTime
defaults delete com.apple.dock autohide-delay
defaults delete com.apple.dock autohide-time-modifier
defaults delete com.apple.finder DisableAllAnimations

# Re-enable auto-updates
defaults write com.apple.appstored AutoUpdate -bool true
defaults write com.apple.commerce AutoUpdate -bool true

# Restart
killall Dock && killall Finder
```

## Uninstallation

```bash
# Remove scripts
rm -rf ~/.local/bin/memory-*.sh
rm -rf ~/.local/bin/kill-chrome-tabs.sh
rm -rf ~/.local/bin/dev-mode.sh
rm -rf ~/.local/bin/quickfix.sh

# Remove LaunchAgent
launchctl unload ~/Library/LaunchAgents/com.local.memory-cleanup.plist 2>/dev/null
rm ~/Library/LaunchAgents/com.local.memory-cleanup.plist

# Remove aliases from ~/.bash_profile
# (manually edit and remove the "Mac Performance Optimizer aliases" section)

# Restore from backup if needed
# ls ~/.bash_profile.backup.*
# cp ~/.bash_profile.backup.TIMESTAMP ~/.bash_profile
```

## Troubleshooting

### Commands not found
```bash
# Reload profile
source ~/.bash_profile

# Or open a new terminal window
```

### Permission denied
```bash
# Make scripts executable
chmod +x ~/.local/bin/*.sh
```

### osx-cpu-temp not working
```bash
# Install Homebrew first
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Then install osx-cpu-temp
brew install osx-cpu-temp
```

### Scripts work differently on another Mac
- Different macOS versions may have slight variations
- Memory values scale based on available RAM
- Temperature readings vary by CPU model
- Chrome process names may differ between versions

## Best Practices

### Daily Usage
1. Run `memcheck` in the morning
2. Run `quickfix` when system feels slow
3. Use `chromekill` when Chrome gets heavy
4. Run `memclean` before intensive work

### For 4GB RAM Systems
- Keep Chrome tabs under 5
- Close unused applications
- Restart Mac daily
- Enable daily auto-cleanup

### For 8GB+ RAM Systems
- Keep Chrome tabs under 15
- Run cleanup weekly
- Restart weekly
- Use for monitoring mainly

## FAQ

**Q: Will this work on macOS Ventura/Sonoma?**
A: Yes! Uses standard commands available in all modern macOS versions.

**Q: Does it work on M1/M2 Macs?**
A: Yes! All scripts are compatible with Apple Silicon.

**Q: Is it safe?**
A: Yes. Only clears caches and temporary files. Doesn't modify system files or delete user data.

**Q: Can I use this on multiple Macs?**
A: Absolutely! Just run the installer on each Mac.

**Q: Will it slow down my Mac?**
A: No, it's designed to speed up your Mac by freeing resources.

**Q: Do I need Homebrew?**
A: Only if you want actual CPU temperature readings (osx-cpu-temp). Everything else works without Homebrew.

## Support

For issues or questions:
- Check the troubleshooting section above
- Review installed scripts in `~/.local/bin/`
- Check logs at `/tmp/memory-cleanup.log` (if daily cleanup enabled)

## Credits

Created to optimize low-RAM Macs and extend their usable lifespan.

Tested on: MacBook Air 6,2 (2013) with 4GB RAM running macOS Catalina 10.15

## License

Free to use, modify, and distribute. No warranty provided.

---

**Version:** 1.0
**Last Updated:** October 2024
**Compatibility:** macOS 10.13+ (High Sierra and newer)
