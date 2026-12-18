#!/usr/bin/env bash
set -euo pipefail

# https://emmer.dev/blog/automate-your-macos-defaults/


# Git settings
if command -v git &> /dev/null && [[ -s ~/.gitignore_global ]]; then
    git config --global core.excludesfile ~/.gitignore_global
fi

# macOS settings
if [[ "${OSTYPE:-}" == "darwin"* ]]; then
    if ! command -v plistwatch &> /dev/null && command -v go &> /dev/null; then
        plistwatch() {
            go install github.com/catilac/plistwatch@latest
            unset -f plistwatch
            plistwatch "$@"
        }
    fi

    if ! sudo -n true &> /dev/null; then
        echo -e "\033[33mWARN:\033[0m you may be asked for your password to run 'pmset', 'chflags', and other utilities\n"
    fi

    # ***** Settings > Wi-Fi *****

    # ***** Settings > Bluetooth *****

    # ***** Settings > Network *****

    # ***** Settings > Battery *****
    # Low Power Mode: Only on Battery
    sudo pmset -b lowpowermode 1
    sudo pmset -c lowpowermode 0
    # Options... prevent automatic sleeping on power adapter when the display is off: on
    sudo pmset -c sleep 0
    # Options... wake for network access: only on power adapter
    sudo pmset -b womp 0
    sudo pmset -c womp 1

    # ***** Settings > Apple Intelligence & Siri *****
    # Siri: off
    defaults write com.apple.assistant.support "Assistant Enabled" -int 0

    # ***** Settings > General > Software Update *****
    # sudo softwareupdate --schedule ON
    # sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate.plist AutomaticCheckEnabled -bool YES

    # ***** Settings > General > Date & Time *****
    # Set time and date automatically: on
    sudo systemsetup -setusingnetworktime off
    sudo systemsetup -setusingnetworktime on
    # Source
    sudo systemsetup -setnetworktimeserver time.apple.com
    # 24-hour time: on
    defaults write .GlobalPreferences AppleICUForce24HourTime -int 1

    # ***** Settings > Accessibility *****

    # ***** Settings > Appearance *****
    # NOTE: appearance change requires restart
    # Appearance
    defaults write .GlobalPreferences AppleInterfaceStyle -string "Dark"
    defaults write .GlobalPreferences AppleInterfaceStyleSwitchesAutomatically -bool false
    # Color: orange
    defaults write .GlobalPreferences AppleAccentColor 1
    # Show scroll bars: always
    defaults write .GlobalPreferences AppleShowScrollBars -string "Always"

    # ***** Settings > Menu Bar *****
    # Bluetooth: always show in menu bar
    defaults -currentHost write com.apple.controlcenter Bluetooth -int 18
    # Sound: always show in menu bar
    defaults -currentHost write com.apple.controlcenter Sound -int 18
    # Battery - show percentage
    defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true
    # Clock options... show AM/PM: false
    defaults write com.apple.menuextra.clock Show24Hour -int 1
    # Siri: don't show in menu bar
    defaults write com.apple.Siri StatusMenuVisible -int 0
    killall SystemUIServer

    # ***** Settings > Desktop & Dock *****
    # Size: smaller
    defaults write com.apple.dock tilesize -int 45
    # Magnification: off
    defaults write com.apple.dock magnification -bool false
    # Position on screen: bottom
    defaults write com.apple.dock orientation -string "bottom"
    # Automatically hide and show the dock: false
    defaults write com.apple.dock autohide -bool false
    # Show indicators for open applications: true
    defaults write com.apple.dock show-process-indicators -bool true
    # Click wallpaper to reveal desktop: always
    defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -int 1
    killall Dock

    # ***** Settings > Displays *****
    # Enable subpixel font rendering on non-Apple LCDs
    defaults write NSGlobalDomain AppleFontSmoothing -int 1
    # Automatically adjust brightness: off
    sudo defaults write /Library/Preferences/com.apple.iokit.AmbientLightSensor "Automatic Display Enabled" -int 0
    # TODO: True Tone: off (set manually; stored under user-specific UUID in com.apple.CoreBrightness)
    # TODO: Night Shift schedule: sunset to sunrise (set manually; stored under user-specific UUID in com.apple.CoreBrightness)

    # ***** Settings > Spotlight *****
    # Disable Spotlight indexing on external volumes
    while read -r volume; do
        [[ -z "${volume}" ]] && continue
        if grep -xq "enabled" < <(mdutil -s "${volume}"); then
            sudo mdutil -i off -d "${volume}"
            sudo killall DesktopServicesHelper
            sudo killall mds
            sudo killall mdsync
        fi
        if [[ ! -f "${volume}/.metadata_never_index" ]]; then
            touch "${volume}/.metadata_never_index" || true
        fi
    done <<< "$(find /Volumes -type d -mindepth 1 -maxdepth 1)"

    # ***** Settings > Wallpaper *****

    # ***** Settings > Notifications *****

    # ***** Settings > Sound *****
    # Alert sound: Boop
    defaults write .GlobalPreferences com.apple.sound.beep.sound -string "/System/Library/Sounds/Tink.aiff"
    # Alert volume
    defaults write .GlobalPreferences com.apple.sound.beep.volume -float 0.5
    # Play feedback when volume is changed
    defaults write .GlobalPreferences com.apple.sound.beep.feedback -bool true

    # ***** Settings > Focus *****
    # TODO: Focus schedules & Do Not Disturb: disable (set manually; Focus profiles have complex per-user state)

    # ***** Settings > Screen Time *****

    # ***** Settings > Lock Screen *****
    # Turn display off on battery when inctive: for 10 minutes
    sudo pmset -b displaysleep 10
    # Turn display off on power adapter when inctive: for 10 minutes
    sudo pmset -c displaysleep 10
    # Start screen saver when inactive for X seconds
    defaults -currentHost write com.apple.screensaver idleTime -int 300
    # Require password after screen saver begins or display is turned off: 1 minute
    defaults write com.apple.screensaver askForPassword -int 1
    defaults write com.apple.screensaver askForPasswordDelay -int 60
    killall "System Settings" || true

    # ***** Settings > Privacy & Security *****

    # ***** Settings > Touch ID & Password *****

    # ***** Settings > Users & Groups *****

    # ***** Settings > Internet Accounts *****

    # ***** Settings > Game Center *****

    # ***** Settings > Game Center *****

    # ***** Settings > Wallet & Apple Pay *****

    # ***** Settings > Keyboard *****
    # Key repeat rate: fast (requires restart?)
    defaults write .GlobalPreferences KeyRepeat -int 2
    # Input Sources > Correct spelling automatically: off
    defaults write .GlobalPreferences NSAutomaticSpellingCorrectionEnabled -bool false
    defaults write .GlobalPreferences WebAutomaticSpellingCorrectionEnabled -bool false
    # Input Sources > Add period with double-space: off
    defaults write .GlobalPreferences NSAutomaticPeriodSubstitutionEnabled -bool false
    # Turn off text replacements (requires restart?)
    defaults write .GlobalPreferences WebAutomaticTextReplacementEnabled -bool false
    # TODO: Keyboard brightness (set manually; hardware-controlled; no defaults equivalent)
    # macOS Sonoma v14 "redesigned insertion point"
    sudo defaults write /Library/Preferences/FeatureFlags/Domain/UIKit.plist redesigned_text_cursor -dict-add Enabled -bool YES

    # ***** Settings > Mouse *****
    # Tracking speed
    defaults write .GlobalPreferences com.apple.mouse.scaling 0.6875

    # ***** Settings > Trackpad *****
    # More gestures... app exposé: swipe down with three fingers
    defaults write com.apple.dock showAppExposeGestureEnabled -bool true

    # ***** Settings > Game Controllers *****

    # ***** Settings > Printers & Scanners *****

    # ***** Activity Monitor *****
    # Columns & sorting preferences
    defaults write com.apple.ActivityMonitor UserColumnSortPerTab "{0={direction=1;sort=Command;};1={direction=0;sort=anonymousMemory;};2={direction=0;sort=12HRPower;};3={direction=0;sort=CPUUsage;};4={direction=0;sort=txBytes;};5={direction=0;sort=Name;};6={direction=0;sort=GPUUsage;};}"
    # View > Dock Icon > Show CPU History
    defaults write com.apple.ActivityMonitor IconType "6"
    # View > Update Frequency > Often (2 sec)
    defaults write com.apple.ActivityMonitor UpdatePeriod "2"
    # View > All Processes, Hierarchically
    defaults write com.apple.ActivityMonitor ShowCategory "101"

    # ***** Finder *****
    # Settings > General > show these items on the desktop: hard drives, external disks, CDs/DVDs/iPods, connected servers
    defaults write com.apple.finder ShowHardDrivesOnDesktop -bool true
    defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
    defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true
    defaults write com.apple.finder ShowMountedServersOnDesktop -bool true
    # Settings > Sidebar > recent tags
    defaults write com.apple.finder ShowRecentTags -bool false
    # Settings > Advanced > Show all filename extensions
    defaults write .GlobalPreferences AppleShowAllExtensions -bool true
    # Settings > Avanced > Show warning before changing an extension: false
    defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
    # Settings > Advanced > Keep folders on top: In windows when sorting by name
    defaults write com.apple.finder _FXSortFoldersFirst "1"
    # Settings > Advanced > When performing a search: Search the Current Folder
    defaults write com.apple.finder FXDefaultSearchScope "SCcf"
    # View > as List
    defaults write com.apple.finder FXPreferredViewStyle -string "nlsv"
    # View > Show Path Bar
    defaults write com.apple.finder ShowPathbar -bool true
    # View > Show Status Bar
    defaults write com.apple.finder ShowStatusBar -bool true
    # Show all hidden files (cmd+shift+.)
    defaults write com.apple.finder AppleShowAllFiles true
    # Use stacks on the desktop
    defaults write com.apple.finder DesktopViewSettings -dict-add GroupBy Kind
    # Don't create some .DS_Store files
    defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true
    defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
    # Show some normally hidden folders
    chflags nohidden ~/Library
    sudo chflags nohidden /Volumes
    killall Finder
fi
