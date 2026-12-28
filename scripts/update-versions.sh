#!/bin/bash

# Interactive Version Updater for React Native Emarsys SDK
# This script walks you through updating versions step by step

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Options
SKIP_GIT=false
usage() {
    echo "Usage: ./update [--skip-git]"
    echo ""
    echo "  --skip-git   Do not require a clean git working tree and skip the review (git diff) and"
    echo "               commit steps. The files are updated but nothing is staged or committed."
}
for arg in "$@"; do
    case "$arg" in
        --skip-git) SKIP_GIT=true ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $arg"; usage; exit 1 ;;
    esac
done

# File paths
PACKAGE_JSON_PATH="$PROJECT_ROOT/package.json"
ANDROID_GRADLE_PATH="$PROJECT_ROOT/android/build.gradle"
IOS_PODSPEC_PATH="$PROJECT_ROOT/ios/RNEmarsysSDK.podspec"
IOS_EXPO_PLUGIN_PATH="$PROJECT_ROOT/src/expo/ios/withEmarsysXcodeProject.ts"
IOS_PACKAGE_SWIFT_PATH="$PROJECT_ROOT/ios/Package.swift"
IOS_EXAMPLE_COCOAPODS_PBXPROJ_PATH="$PROJECT_ROOT/example/react-native-cocoapods/ios/reactnativeemarsyssdkexample.xcodeproj/project.pbxproj"
IOS_EXAMPLE_SPM_PBXPROJ_PATH="$PROJECT_ROOT/example/react-native-spm/ios/reactnativeemarsyssdkexample.xcodeproj/project.pbxproj"
CHANGELOG_PATH="$PROJECT_ROOT/CHANGELOG.md"

# Function to get current versions
get_current_versions() {
    echo -e "${CYAN}📋 Current Versions:${NC}"
    
    # Get current package version
    if [ -f "$PACKAGE_JSON_PATH" ]; then
        CURRENT_PACKAGE=$(grep '"version":' "$PACKAGE_JSON_PATH" | head -1 | sed 's/.*"version": "\(.*\)".*/\1/')
        echo -e "${WHITE}   📦 Package: ${YELLOW}$CURRENT_PACKAGE${NC}"
    fi
    
    # Get current Android version info
    if [ -f "$ANDROID_GRADLE_PATH" ]; then
        CURRENT_ANDROID_VERSION_CODE=$(grep 'versionCode' "$ANDROID_GRADLE_PATH" | sed 's/.*versionCode \(.*\)/\1/')
        CURRENT_ANDROID_VERSION_NAME=$(grep 'versionName' "$ANDROID_GRADLE_PATH" | sed 's/.*versionName "\(.*\)".*/\1/')
        CURRENT_ANDROID_SDK=$(grep 'com.emarsys:emarsys-sdk:' "$ANDROID_GRADLE_PATH" | sed 's/.*com.emarsys:emarsys-sdk:\(.*\)".*/\1/')
        # Project version in the Expo plugin block
        CURRENT_ANDROID_EXPO_PLUGIN_VERSION=$(grep -E "^version = '" "$ANDROID_GRADLE_PATH" | head -1 | sed "s/^version = '\(.*\)'.*/\1/")
        
        echo -e "${WHITE}   🤖 Android versionCode: ${YELLOW}$CURRENT_ANDROID_VERSION_CODE${NC}"
        echo -e "${WHITE}   🤖 Android versionName: ${YELLOW}$CURRENT_ANDROID_VERSION_NAME${NC}"
        echo -e "${WHITE}   🤖 Android SDK: ${YELLOW}$CURRENT_ANDROID_SDK${NC}"
    fi
    
    # Get current iOS SDK version
    if [ -f "$IOS_PODSPEC_PATH" ]; then
        CURRENT_IOS_SDK=$(grep -oE "minimumVersion: '[^']*'" "$IOS_PODSPEC_PATH" | head -1 | sed "s/minimumVersion: '\(.*\)'/\1/")
        echo -e "${WHITE}   🍎 iOS SDK: ${YELLOW}$CURRENT_IOS_SDK${NC}"
    fi
    echo ""
}

# Function to extract major.minor version from a version string
get_major_minor() {
    local version=$1
    # Remove any .+ suffix first
    version=${version%.+}
    local major=$(echo "$version" | cut -d. -f1)
    local minor=$(echo "$version" | cut -d. -f2)
    echo "${major}.${minor}"
}

# Function to determine if Android SDK should be updated
should_update_android_sdk() {
    local current=$1
    local latest=$2
    
    # Extract major.minor from both versions
    local current_major_minor=$(get_major_minor "$current")
    local latest_major_minor=$(get_major_minor "$latest")
    
    # Only update if major.minor has changed
    if [ "$current_major_minor" != "$latest_major_minor" ]; then
        echo "true"
    else
        echo "false"
    fi
}

# Function to fetch latest SDK versions from GitHub
fetch_latest_sdk_versions() {
    echo -e "${CYAN}🔍 Fetching latest SDK versions from GitHub...${NC}"
    
    # Fetch latest Android SDK version
    if command -v curl >/dev/null 2>&1; then
        LATEST_ANDROID=$(curl -s "https://api.github.com/repos/emartech/android-emarsys-sdk/releases/latest" 2>/dev/null | grep '"tag_name"' | sed 's/.*"tag_name": "\([^"]*\)".*/\1/' || echo "")
        if [ -n "$LATEST_ANDROID" ]; then
            echo -e "${WHITE}   🤖 Latest Android SDK: ${GREEN}$LATEST_ANDROID${NC}"
        else
            echo -e "${YELLOW}   ⚠️  Could not fetch latest Android SDK version${NC}"
        fi
        
        # Fetch latest iOS SDK version
        LATEST_IOS=$(curl -s "https://api.github.com/repos/emartech/ios-emarsys-sdk/releases/latest" 2>/dev/null | grep '"tag_name"' | sed 's/.*"tag_name": "\([^"]*\)".*/\1/' || echo "")
        if [ -n "$LATEST_IOS" ]; then
            echo -e "${WHITE}   🍎 Latest iOS SDK: ${GREEN}$LATEST_IOS${NC}"
        else
            echo -e "${YELLOW}   ⚠️  Could not fetch latest iOS SDK version${NC}"
        fi
    else
        echo -e "${YELLOW}   ⚠️  curl not available - cannot fetch latest versions${NC}"
        LATEST_ANDROID=""
        LATEST_IOS=""
    fi
    echo ""
}

# Function to derive Android version info from package version
derive_android_versions() {
    local package_version=$1
    local current_version_code=$2

    # versionName mirrors the full package version including any prerelease suffix
    local version_name="$package_version"

    # versionCode is simply incremented by 1
    local version_code=$((current_version_code + 1))

    echo "$version_code $version_name"
}

# Function to calculate next package version suggestions
calculate_package_versions() {
    local current_version="$1"

    # Parse stable version (e.g., "0.2.0")
    if [[ "$current_version" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]]; then
        local major="${BASH_REMATCH[1]}"
        local minor="${BASH_REMATCH[2]}"
        local patch="${BASH_REMATCH[3]}"

        SUGGESTED_PATCH="$major.$minor.$((patch + 1))"
        SUGGESTED_MINOR="$major.$((minor + 1)).0"
        SUGGESTED_BETA="$major.$minor.$patch-beta.0"
        SUGGESTED_PROMOTE=""
    # Parse beta version (e.g., "2.0.0-beta.3")
    elif [[ "$current_version" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)-beta\.([0-9]+)$ ]]; then
        local major="${BASH_REMATCH[1]}"
        local minor="${BASH_REMATCH[2]}"
        local patch="${BASH_REMATCH[3]}"
        local beta="${BASH_REMATCH[4]}"

        SUGGESTED_PATCH="$major.$minor.$patch-beta.$((beta + 1))"
        SUGGESTED_MINOR="$major.$((minor + 1)).0-beta.0"
        SUGGESTED_BETA=""
        SUGGESTED_PROMOTE=""
    else
        SUGGESTED_PATCH=""
        SUGGESTED_MINOR=""
        SUGGESTED_BETA=""
        SUGGESTED_PROMOTE=""
    fi
}

# Function to prompt for package version with smart suggestions
prompt_for_package_version() {
    local current_version="$1"
    local variable_name="$2"

    # Calculate smart version suggestions
    calculate_package_versions "$current_version"

    echo -e "${BLUE}${BOLD}📦 Package Version Update${NC}"
    echo -e "${WHITE}Current: ${YELLOW}$current_version${NC}"

    echo -e "${WHITE}Suggestions:${NC}"
    if [ -n "$SUGGESTED_PATCH" ]; then
        echo -e "${WHITE}   🔧 Patch / next prerelease: ${GREEN}$SUGGESTED_PATCH${NC}"
    fi
    if [ -n "$SUGGESTED_MINOR" ]; then
        echo -e "${WHITE}   📈 Minor bump:              ${GREEN}$SUGGESTED_MINOR${NC}"
    fi

    echo -e "${WHITE}Example: ${CYAN}0.2.0${NC} or ${CYAN}2.0.0-beta.1${NC}"
    echo ""

    local prompt_msg="? Enter new version (or press Enter to keep current"
    if [ -n "$SUGGESTED_PATCH" ]; then
        prompt_msg="$prompt_msg, 'p' for patch/next prerelease"
    fi
    if [ -n "$SUGGESTED_MINOR" ]; then
        prompt_msg="$prompt_msg, 'm' for minor"
    fi
    prompt_msg="$prompt_msg): "

    while true; do
        read -p $'\033[1;32m'"$prompt_msg"$'\033[0m' input

        if [ -z "$input" ]; then
            eval "$variable_name='$current_version'"
            echo -e "${WHITE}   → Keeping: ${YELLOW}$current_version${NC}"
            break
        elif [ "$input" = "p" ] && [ -n "$SUGGESTED_PATCH" ]; then
            eval "$variable_name='$SUGGESTED_PATCH'"
            echo -e "${WHITE}   → ${GREEN}$SUGGESTED_PATCH${NC}"
            break
        elif [ "$input" = "m" ] && [ -n "$SUGGESTED_MINOR" ]; then
            eval "$variable_name='$SUGGESTED_MINOR'"
            echo -e "${WHITE}   → ${GREEN}$SUGGESTED_MINOR${NC}"
            break
        elif [[ "$input" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-beta\.[0-9]+)?$ ]]; then
            eval "$variable_name='$input'"
            echo -e "${WHITE}   → New version: ${GREEN}$input${NC}"
            break
        else
            echo -e "${RED}   ✗ Invalid format. Use e.g. 0.2.0 or 2.0.0-beta.1${NC}"
        fi
    done
    echo ""
}

# Function to check if changelog needs updating
needs_changelog_update() {
    local new_package_version="$1"
    local current_package_version="$2"
    local current_android="$3"
    local new_android="$4"
    local current_ios="$5"
    local new_ios="$6"
    
    # Need update if package version changed OR any SDK version changed
    if [ "$new_package_version" != "$current_package_version" ] || 
       [ "$current_android" != "$new_android" ] || 
       [ "$current_ios" != "$new_ios" ]; then
        echo "true"
    else
        echo "false"
    fi
}

# Function to generate changelog entry
generate_changelog_entry() {
    local new_package_version="$1"
    local current_package="$2"
    local current_android="$3"
    local new_android="$4"
    local current_ios="$5"
    local new_ios="$6"
    
    local entry=""
    
    # Version header
    entry="# $new_package_version\n"
    
    # SDK Updates section (if any)
    if [ "$current_android" != "$new_android" ] || [ "$current_ios" != "$new_ios" ]; then
        entry="${entry}## What's changed\n"
        
        if [ "$current_android" != "$new_android" ]; then
            entry="${entry}* Updated underlying Android Emarsys SDK to $new_android\n"
        fi
        
        if [ "$current_ios" != "$new_ios" ]; then
            entry="${entry}* Updated underlying iOS Emarsys SDK to $new_ios\n"
        fi
        
        entry="${entry}\n"
    fi
    
    # Placeholder sections for manual additions
    entry="${entry}<!-- Uncomment and fill in the sections you need:\n\n"
    entry="${entry}## What's new\n"
    entry="${entry}* Description of new features\n\n"
    entry="${entry}## What's fixed\n"
    entry="${entry}* Description of bug fixes\n\n"
    entry="${entry}## What's changed\n"
    entry="${entry}* Description of changes or improvements\n\n"
    entry="${entry}-->\n\n"
    
    echo -e "$entry"
}

# Function to update changelog
update_changelog() {
    local new_package_version="$1"
    local current_package="$2"
    local current_android="$3"
    local new_android="$4"
    local current_ios="$5"
    local new_ios="$6"

    local changelog_entry=$(generate_changelog_entry "$new_package_version" "$current_package" "$current_android" "$new_android" "$current_ios" "$new_ios")

    # Prepend new entry, preserving existing history
    if [ -f "$CHANGELOG_PATH" ]; then
        local existing=$(cat "$CHANGELOG_PATH")
        printf '%s\n%s\n' "$(echo -e "$changelog_entry")" "$existing" > "$CHANGELOG_PATH"
    else
        echo -e "$changelog_entry" > "$CHANGELOG_PATH"
    fi
}

# Function to prompt for changelog update
prompt_for_changelog_update() {
    local new_package_version="$1"
    local current_package="$2"
    local current_android="$3"
    local new_android="$4"
    local current_ios="$5"
    local new_ios="$6"
    
    echo -e "${BLUE}${BOLD}📝 CHANGELOG.md Update${NC}"
    echo -e "${WHITE}A new package version requires updating the changelog.${NC}"
    echo ""
    
    # Show preview of what will be added
    echo -e "${WHITE}Preview of changelog entry:${NC}"
    echo -e "${CYAN}----------------------------------------${NC}"
    generate_changelog_entry "$new_package_version" "$current_package" "$current_android" "$new_android" "$current_ios" "$new_ios"
    echo -e "${CYAN}----------------------------------------${NC}"
    echo ""
    
    echo -e "${WHITE}This entry includes SDK updates and package version change.${NC}"
    echo -e "${WHITE}After the update, you can manually add any additional changes.${NC}"
    echo ""
    
    while true; do
        read -p $'\033[1;32m? Update CHANGELOG.md with this entry? (Y/n): \033[0m' changelog_update
        changelog_update=${changelog_update:-y}  # Default to yes
        
        if [[ "$changelog_update" =~ ^[Yy]$ ]]; then
            return 0  # Yes, update changelog
        elif [[ "$changelog_update" =~ ^[Nn]$ ]]; then
            echo -e "${YELLOW}   → Skipping changelog update${NC}"
            return 1  # No, skip changelog update
        else
            echo -e "${RED}   ✗ Please answer 'y' for yes or 'n' for no${NC}"
        fi
    done
}

# Function to check git status
check_git_status() {
    echo -e "${CYAN}🔍 Checking git status...${NC}"
    
    # Check if we're in a git repository
    if ! git rev-parse --git-dir > /dev/null 2>&1; then
        echo -e "${RED}❌ Not in a git repository. Please run this script from within a git repository.${NC}"
        exit 1
    fi
    
    # Check for uncommitted changes
    if ! git diff --quiet || ! git diff --cached --quiet; then
        echo -e "${RED}❌ You have uncommitted changes in your repository.${NC}"
        echo -e "${WHITE}Please commit or stash your changes before running the version updater.${NC}"
        echo ""
        
        echo -e "${YELLOW}Uncommitted changes:${NC}"
        git status --porcelain
        echo ""
        
        echo -e "${WHITE}To proceed, first handle your changes:${NC}"
        echo -e "${CYAN}   git add . && git commit -m \"your message\"${NC}"
        echo -e "${CYAN}   git stash${NC}"
        echo -e "${CYAN}   git reset --hard HEAD${NC} ${YELLOW}(careful - discards changes!)${NC}"
        
        exit 1
    else
        echo -e "${GREEN}✅ Git status is clean - ready to proceed!${NC}"
        echo ""
    fi
}

# Main script
echo -e "${BOLD}${GREEN}🚀 React Native Emarsys SDK - Version Updater${NC}"
echo -e "${WHITE}This tool will guide you through updating package, Android SDK and iOS SDK versions.${NC}"
echo ""

# Check git status first
if [ "$SKIP_GIT" = true ]; then
    echo -e "${YELLOW}⚠️  --skip-git: skipping the git status check and the review and commit steps${NC}"
    echo ""
else
    check_git_status
fi

# Show current versions
get_current_versions

# Fetch latest SDK versions from GitHub
fetch_latest_sdk_versions

# Check for available updates
ANDROID_UPDATE_AVAILABLE=false
IOS_UPDATE_AVAILABLE=false

if [ -n "$LATEST_ANDROID" ] && [ -n "$CURRENT_ANDROID_SDK" ]; then
    should_update=$(should_update_android_sdk "$CURRENT_ANDROID_SDK" "$LATEST_ANDROID")
    if [ "$should_update" = "true" ]; then
        ANDROID_UPDATE_AVAILABLE=true
    fi
fi

if [ -n "$LATEST_IOS" ] && [ -n "$CURRENT_IOS_SDK" ]; then
    should_update=$(should_update_android_sdk "$CURRENT_IOS_SDK" "$LATEST_IOS")
    if [ "$should_update" = "true" ]; then
        IOS_UPDATE_AVAILABLE=true
    fi
fi

echo -e "${CYAN}📊 Update Analysis:${NC}"
if [ "$ANDROID_UPDATE_AVAILABLE" = true ]; then
    echo -e "${WHITE}   🤖 Android SDK: ${YELLOW}$(get_major_minor "$CURRENT_ANDROID_SDK").+${NC} → ${GREEN}$(get_major_minor "$LATEST_ANDROID").+${NC} ${CYAN}(update available!)${NC}"
else
    if [ -n "$CURRENT_ANDROID_SDK" ] && [ -n "$LATEST_ANDROID" ]; then
        echo -e "${WHITE}   🤖 Android SDK: ${GREEN}$(get_major_minor "$CURRENT_ANDROID_SDK").+${NC} ${CYAN}(up to date)${NC}"
    else
        echo -e "${WHITE}   🤖 Android SDK: ${YELLOW}$CURRENT_ANDROID_SDK${NC} ${CYAN}(checking...)${NC}"
    fi
fi

if [ "$IOS_UPDATE_AVAILABLE" = true ]; then
    echo -e "${WHITE}   🍎 iOS SDK: ${YELLOW}$(get_major_minor "$CURRENT_IOS_SDK").0${NC} → ${GREEN}$(get_major_minor "$LATEST_IOS").0${NC} ${CYAN}(update available!)${NC}"
else
    echo -e "${WHITE}   🍎 iOS SDK: ${GREEN}$(get_major_minor "$CURRENT_IOS_SDK").0${NC} ${CYAN}(up to date)${NC}"
fi

echo -e "${WHITE}   📦 Package: ${YELLOW}$CURRENT_PACKAGE${NC} ${CYAN}(can always be updated)${NC}"
echo ""

# Show what we'll be doing
if [ "$ANDROID_UPDATE_AVAILABLE" = false ] && [ "$IOS_UPDATE_AVAILABLE" = false ]; then
    echo -e "${GREEN}🎉 Great news! Your SDKs are already up to date!${NC}"
    echo -e "${WHITE}We'll just check if you want to update the package version.${NC}"
    echo ""
else
    echo -e "${CYAN}📋 We found some SDK updates available. Let's go through them:${NC}"
    echo ""
fi

# Initialize versions with current values
NEW_ANDROID_SDK="$CURRENT_ANDROID_SDK"
NEW_IOS_SDK="$CURRENT_IOS_SDK"

STEP_COUNT=1

# Step 1: Android SDK Update (only if update available)
if [ "$ANDROID_UPDATE_AVAILABLE" = true ]; then
    echo -e "${BLUE}${BOLD}🤖 Step $STEP_COUNT: Android SDK Update Available${NC}"
    echo -e "${WHITE}Current: ${YELLOW}$(get_major_minor "$CURRENT_ANDROID_SDK").+${NC}"
    echo -e "${WHITE}Latest:  ${GREEN}$(get_major_minor "$LATEST_ANDROID").+${NC}"
    echo ""
    
    while true; do
        read -p $'\033[1;32m? Update to latest Android SDK version? (Y/n): \033[0m' android_update
        android_update=${android_update:-y}  # Default to yes
        
        if [[ "$android_update" =~ ^[Yy]$ ]]; then
            NEW_ANDROID_SDK=$(get_major_minor "$LATEST_ANDROID")
            echo -e "${WHITE}   → Will update to: ${GREEN}${NEW_ANDROID_SDK}.+${NC}"
            break
        elif [[ "$android_update" =~ ^[Nn]$ ]]; then
            echo -e "${WHITE}   → Keeping current: ${YELLOW}$(get_major_minor "$CURRENT_ANDROID_SDK").+${NC}"
            NEW_ANDROID_SDK=$(get_major_minor "$CURRENT_ANDROID_SDK")
            break
        else
            echo -e "${RED}   ✗ Please answer 'y' for yes or 'n' for no${NC}"
        fi
    done
    echo ""
    STEP_COUNT=$((STEP_COUNT + 1))
else
    # Keep current Android SDK but ensure we have the major.minor format
    NEW_ANDROID_SDK=$(get_major_minor "$CURRENT_ANDROID_SDK")
fi

# Step 2: iOS SDK Update (only if update available)
if [ "$IOS_UPDATE_AVAILABLE" = true ]; then
    echo -e "${BLUE}${BOLD}🍎 Step $STEP_COUNT: iOS SDK Update Available${NC}"
    echo -e "${WHITE}Current: ${YELLOW}$(get_major_minor "$CURRENT_IOS_SDK").0${NC}"
    echo -e "${WHITE}Latest:  ${GREEN}$(get_major_minor "$LATEST_IOS").0${NC}"
    echo ""

    while true; do
        read -p $'\033[1;32m? Update to latest iOS SDK version? (Y/n): \033[0m' ios_update
        ios_update=${ios_update:-y}  # Default to yes

        if [[ "$ios_update" =~ ^[Yy]$ ]]; then
            NEW_IOS_SDK="$(get_major_minor "$LATEST_IOS").0"
            echo -e "${WHITE}   → Will update to: ${GREEN}$NEW_IOS_SDK${NC}"
            break
        elif [[ "$ios_update" =~ ^[Nn]$ ]]; then
            echo -e "${WHITE}   → Keeping current: ${YELLOW}$CURRENT_IOS_SDK${NC}"
            break
        else
            echo -e "${RED}   ✗ Please answer 'y' for yes or 'n' for no${NC}"
        fi
    done
    echo ""
    STEP_COUNT=$((STEP_COUNT + 1))
fi

# Step N: Package Version (always ask)
echo -e "${BLUE}${BOLD}📦 Step $STEP_COUNT: Package Version${NC}"
prompt_for_package_version "$CURRENT_PACKAGE" "NEW_PACKAGE_VERSION"
STEP_COUNT=$((STEP_COUNT + 1))

# Derive Android version info from package version
# Only increment versionCode if package version changed
if [ "$CURRENT_PACKAGE" != "$NEW_PACKAGE_VERSION" ]; then
    android_versions=$(derive_android_versions "$NEW_PACKAGE_VERSION" "$CURRENT_ANDROID_VERSION_CODE")
    NEW_ANDROID_VERSION_CODE=$(echo "$android_versions" | cut -d' ' -f1)
    NEW_ANDROID_VERSION_NAME=$(echo "$android_versions" | cut -d' ' -f2)
else
    # Keep current version code if package version didn't change
    NEW_ANDROID_VERSION_CODE="$CURRENT_ANDROID_VERSION_CODE"
    NEW_ANDROID_VERSION_NAME="$NEW_PACKAGE_VERSION"
fi

# Final Android SDK version with .+ suffix
FINAL_ANDROID_SDK_VERSION="${NEW_ANDROID_SDK}.+"

# Step N+1: CHANGELOG.md Update (if package version changed OR SDK versions changed)
CHANGELOG_UPDATE_NEEDED=$(needs_changelog_update "$NEW_PACKAGE_VERSION" "$CURRENT_PACKAGE" "$CURRENT_ANDROID_SDK" "$FINAL_ANDROID_SDK_VERSION" "$CURRENT_IOS_SDK" "$NEW_IOS_SDK")
UPDATE_CHANGELOG=false

if [ "$CHANGELOG_UPDATE_NEEDED" = "true" ]; then
    echo -e "${BLUE}${BOLD}📝 Step $STEP_COUNT: CHANGELOG.md Update${NC}"
    
    # Create backup of current changelog for potential rollback
    CHANGELOG_BACKUP=""
    if [ -f "$CHANGELOG_PATH" ]; then
        CHANGELOG_BACKUP=$(cat "$CHANGELOG_PATH")
        CHANGELOG_HASH_BEFORE=$(shasum -a 256 "$CHANGELOG_PATH" | cut -d' ' -f1)
    else
        # No existing changelog
        CHANGELOG_HASH_BEFORE=""
    fi
    
    # First, auto-update the changelog with SDK updates
    echo -e "${WHITE}Updating CHANGELOG.md with SDK and version changes...${NC}"
    if update_changelog "$NEW_PACKAGE_VERSION" "$CURRENT_PACKAGE" "$CURRENT_ANDROID_SDK" "$FINAL_ANDROID_SDK_VERSION" "$CURRENT_IOS_SDK" "$NEW_IOS_SDK"; then
        echo -e "${GREEN}✓ CHANGELOG.md updated with automatic entries${NC}"
        UPDATE_CHANGELOG=true
    else
        echo -e "${RED}✗ Failed to update CHANGELOG.md${NC}"
        exit 1
    fi
    
    echo ""
    echo -e "${YELLOW}${BOLD}📝 IMPORTANT: Manual Changelog Review Required${NC}"
    echo -e "${WHITE}The CHANGELOG.md has been updated with version changes.${NC}"
    echo -e "${WHITE}You MUST now complete the changelog by:${NC}"
    echo -e "${CYAN}   1. REMOVING the template comment block (<!-- Uncomment and fill... -->)${NC}"
    echo -e "${CYAN}   2. Adding actual sections for your changes:${NC}"
    echo -e "${CYAN}      • ## What's new (for new features)${NC}"
    echo -e "${CYAN}      • ## What's fixed (for bug fixes)${NC}"
    echo -e "${CYAN}      • ## What's changed (for breaking changes, improvements)${NC}"
    echo -e "${CYAN}   3. Filling in real content with actual changes made${NC}"
    echo ""
    echo -e "${WHITE}The script will verify that template comments are removed and will only proceed${NC}"
    echo -e "${WHITE}if you complete the changelog with actual content.${NC}"
    echo ""
    
    # Open changelog for editing
    if command -v code >/dev/null 2>&1; then
        echo -e "${CYAN}Opening CHANGELOG.md in VS Code...${NC}"
        code "$CHANGELOG_PATH"
    elif command -v open >/dev/null 2>&1; then
        echo -e "${CYAN}Opening CHANGELOG.md with default editor...${NC}"
        open "$CHANGELOG_PATH"
    else
        echo -e "${YELLOW}Please edit: $CHANGELOG_PATH${NC}"
    fi
    
    echo ""
    echo -e "${WHITE}Press any key when you have finished editing the changelog...${NC}"
    read -n 1 -s
    echo ""
    
    # Check if changelog was actually modified and template comments removed
    CHANGELOG_HASH_AFTER=""
    if [ -f "$CHANGELOG_PATH" ]; then
        CHANGELOG_HASH_AFTER=$(shasum -a 256 "$CHANGELOG_PATH" | cut -d' ' -f1)
    fi
    
    # Check if template comments are still present
    if grep -q "<!-- Uncomment and fill in the sections you need:" "$CHANGELOG_PATH" 2>/dev/null; then
        echo -e "${RED}❌ Template comments still present in CHANGELOG.md${NC}"
        echo -e "${WHITE}You must remove the template comments and add actual changelog content.${NC}"
        echo -e "${WHITE}Please:${NC}"
        echo -e "${CYAN}   1. Remove the <!-- Uncomment and fill... --> comment block${NC}"
        echo -e "${CYAN}   2. Add actual sections for your changes (What's new, What's fixed, etc.)${NC}"
        echo -e "${CYAN}   3. Fill in real content instead of template placeholders${NC}"
        echo ""
        
        # Restore original changelog or remove if it didn't exist
        echo -e "${YELLOW}🔄 Restoring original CHANGELOG.md and discarding all changes...${NC}"
        if [ -n "$CHANGELOG_BACKUP" ]; then
            echo "$CHANGELOG_BACKUP" > "$CHANGELOG_PATH"
            echo -e "${GREEN}✓ CHANGELOG.md restored to original state${NC}"
        elif [ -f "$CHANGELOG_PATH" ]; then
            rm "$CHANGELOG_PATH"
            echo -e "${GREEN}✓ Created CHANGELOG.md removed${NC}"
        fi
        echo -e "${WHITE}   All automatic changes have been discarded${NC}"
        
        echo ""
        echo -e "${YELLOW}Update cancelled. No files have been modified.${NC}"
        echo -e "${WHITE}Please complete the changelog properly and run the script again.${NC}"
        exit 1
    elif [ "$CHANGELOG_HASH_BEFORE" = "$CHANGELOG_HASH_AFTER" ] && [ -n "$CHANGELOG_HASH_BEFORE" ]; then
        echo -e "${RED}❌ No changes detected in CHANGELOG.md${NC}"
        echo -e "${WHITE}You must update the changelog with your changes before proceeding.${NC}"
        echo -e "${WHITE}Please add details about bug fixes, features, or other changes.${NC}"
        echo ""
        
        # Restore original changelog
        echo -e "${YELLOW}🔄 Restoring original CHANGELOG.md and discarding all changes...${NC}"
        if [ -n "$CHANGELOG_BACKUP" ]; then
            echo "$CHANGELOG_BACKUP" > "$CHANGELOG_PATH"
            echo -e "${GREEN}✓ CHANGELOG.md restored to original state${NC}"
            echo -e "${WHITE}   All automatic changes have been discarded${NC}"
        fi
        
        echo ""
        echo -e "${YELLOW}Update cancelled. No files have been modified.${NC}"
        echo -e "${WHITE}Please run the script again after considering what changes to document.${NC}"
        exit 1
    else
        echo -e "${GREEN}✓ Changelog properly completed - proceeding with update${NC}"
    fi
    echo ""
fi

# Summary of changes
echo -e "${CYAN}${BOLD}📋 Summary of Changes:${NC}"
echo -e "${WHITE}   📦 Package:     ${YELLOW}$CURRENT_PACKAGE${NC} → ${GREEN}$NEW_PACKAGE_VERSION${NC}"
echo -e "${WHITE}   🤖 Android SDK: ${YELLOW}$CURRENT_ANDROID_SDK${NC} → ${GREEN}$FINAL_ANDROID_SDK_VERSION${NC}"
echo -e "${WHITE}   🍎 iOS SDK:     ${YELLOW}$CURRENT_IOS_SDK${NC} → ${GREEN}$NEW_IOS_SDK${NC}"
echo -e "${WHITE}   🤖 versionCode: ${YELLOW}$CURRENT_ANDROID_VERSION_CODE${NC} → ${GREEN}$NEW_ANDROID_VERSION_CODE${NC} ${CYAN}(derived)${NC}"
echo -e "${WHITE}   🤖 versionName: ${YELLOW}$CURRENT_ANDROID_VERSION_NAME${NC} → ${GREEN}$NEW_ANDROID_VERSION_NAME${NC} ${CYAN}(derived)${NC}"
echo -e "${WHITE}   🤖 Expo block:  ${YELLOW}$CURRENT_ANDROID_EXPO_PLUGIN_VERSION${NC} → ${GREEN}$NEW_PACKAGE_VERSION${NC} ${CYAN}(derived)${NC}"
if [ "$UPDATE_CHANGELOG" = true ]; then
    echo -e "${WHITE}   📝 Changelog:   ${GREEN}Updated and manually reviewed${NC}"
fi
echo ""

# Check if any changes were made
CHANGES_MADE=false
if [ "$CURRENT_PACKAGE" != "$NEW_PACKAGE_VERSION" ]; then CHANGES_MADE=true; fi
if [ "$CURRENT_ANDROID_SDK" != "$FINAL_ANDROID_SDK_VERSION" ]; then CHANGES_MADE=true; fi
if [ "$CURRENT_IOS_SDK" != "$NEW_IOS_SDK" ]; then CHANGES_MADE=true; fi
if [ "$UPDATE_CHANGELOG" = true ]; then CHANGES_MADE=true; fi

if [ "$CHANGES_MADE" = false ]; then
    echo -e "${YELLOW}ℹ️  No changes detected. All versions remain the same.${NC}"
    exit 0
fi

# Final confirmation
echo -e "${BOLD}${BLUE}🤔 Do you want to apply these changes?${NC}"
read -p $'\033[1;32m? Proceed with update? (y/N): \033[0m' confirm

if [[ ! "$confirm" =~ ^[yY]$ ]]; then
    echo -e "${YELLOW}❌ Update cancelled.${NC}"
    exit 0
fi

echo ""
echo -e "${GREEN}🔄 Applying updates...${NC}"

# Apply updates
UPDATE_SUCCESS=true

# Update package.json + package-lock.json - Package version
# npm version edits both files atomically (no sed/regex escaping, no separate lockfile sync).
if [ "$CURRENT_PACKAGE" != "$NEW_PACKAGE_VERSION" ]; then
    echo -ne "${WHITE}   📝 Updating package.json + package-lock.json... ${NC}"
    if (cd "$PROJECT_ROOT" && npm version "$NEW_PACKAGE_VERSION" --no-git-tag-version --allow-same-version >/dev/null 2>&1); then
        echo -e "${GREEN}✓${NC}"
    else
        echo -e "${RED}✗${NC}"
        UPDATE_SUCCESS=false
    fi
fi

# Update Android build.gradle
echo -ne "${WHITE}   📝 Updating Android build.gradle... ${NC}"
# Update versionCode, versionName, the Expo block version, and SDK version
current_android_sdk_escaped=$(printf '%s\n' "$CURRENT_ANDROID_SDK" | sed 's/[[\.*^$()+?{|]/\\&/g')
if sed -i.tmp \
    -e "s/versionCode $CURRENT_ANDROID_VERSION_CODE/versionCode $NEW_ANDROID_VERSION_CODE/" \
    -e "s/versionName \"$CURRENT_ANDROID_VERSION_NAME\"/versionName \"$NEW_ANDROID_VERSION_NAME\"/" \
    -e "s/^version = '$CURRENT_ANDROID_EXPO_PLUGIN_VERSION'/version = '$NEW_PACKAGE_VERSION'/" \
    -e "s/com\.emarsys:emarsys-sdk:$current_android_sdk_escaped\"/com.emarsys:emarsys-sdk:$FINAL_ANDROID_SDK_VERSION\"/" \
    -e "s/com\.emarsys:emarsys-firebase:$current_android_sdk_escaped\"/com.emarsys:emarsys-firebase:$FINAL_ANDROID_SDK_VERSION\"/" \
    "$ANDROID_GRADLE_PATH" 2>/dev/null; then
    rm "$ANDROID_GRADLE_PATH.tmp"
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${RED}✗${NC}"
    UPDATE_SUCCESS=false
fi

# Update the Emarsys SDK for iOS version. It is declared in five places that must stay in sync
# (scripts/check-version-consistency.sh verifies this):
#   - ios/RNEmarsysSDK.podspec                          (spm_dependency used by CocoaPods apps)
#   - ios/Package.swift                                 (dependency used by Swift Package Manager apps)
#   - src/expo/ios/withEmarsysXcodeProject.ts           (package added to the Expo NotificationService extension)
#   - example/react-native-cocoapods/.../project.pbxproj (package added to the example's NotificationService extension)
#   - example/react-native-spm/.../project.pbxproj       (package added to the example's NotificationService extension)
replace_in_file() {
    local description="$1"
    local file="$2"
    local expression="$3"

    echo -ne "${WHITE}   📝 Updating $description... ${NC}"
    if sed -i.tmp -e "$expression" "$file" 2>/dev/null && ! cmp -s "$file" "$file.tmp"; then
        rm -f "$file.tmp"
        echo -e "${GREEN}✓${NC}"
    else
        # Nothing matched (or sed failed): restore the file and report it instead of silently continuing
        [ -f "$file.tmp" ] && mv "$file.tmp" "$file"
        echo -e "${RED}✗ (pattern not found)${NC}"
        UPDATE_SUCCESS=false
    fi
}

if [ "$CURRENT_IOS_SDK" != "$NEW_IOS_SDK" ]; then
    current_ios_sdk_escaped=$(printf '%s\n' "$CURRENT_IOS_SDK" | sed 's/[[\.*^$()+?{|]/\\&/g')
    replace_in_file "RNEmarsysSDK.podspec" "$IOS_PODSPEC_PATH" \
        "s/minimumVersion: '$current_ios_sdk_escaped'/minimumVersion: '$NEW_IOS_SDK'/"
    replace_in_file "Package.swift" "$IOS_PACKAGE_SWIFT_PATH" \
        "s/\.upToNextMinor(from: \"$current_ios_sdk_escaped\")/.upToNextMinor(from: \"$NEW_IOS_SDK\")/"
    replace_in_file "Expo plugin (withEmarsysXcodeProject.ts)" "$IOS_EXPO_PLUGIN_PATH" \
        "s/EMARSYS_SDK_MINIMUM_VERSION = '$current_ios_sdk_escaped'/EMARSYS_SDK_MINIMUM_VERSION = '$NEW_IOS_SDK'/"
    replace_in_file "React Native CocoaPods example Xcode project" "$IOS_EXAMPLE_COCOAPODS_PBXPROJ_PATH" \
        "s/minimumVersion = $current_ios_sdk_escaped;/minimumVersion = $NEW_IOS_SDK;/"
    replace_in_file "React Native SPM example Xcode project" "$IOS_EXAMPLE_SPM_PBXPROJ_PATH" \
        "s/minimumVersion = $current_ios_sdk_escaped;/minimumVersion = $NEW_IOS_SDK;/"
fi

echo ""

if [ "$UPDATE_SUCCESS" = true ]; then
    echo -e "${GREEN}${BOLD}🎉 Version update completed successfully!${NC}"
    echo ""

    if [ "$CURRENT_IOS_SDK" != "$NEW_IOS_SDK" ]; then
        echo -e "${YELLOW}${BOLD}⚠️  iOS SDK updated: check its minimum iOS version${NC}"
        echo -e "${WHITE}Compare ${CYAN}platforms${WHITE} in https://github.com/emartech/ios-emarsys-sdk/blob/$LATEST_IOS/Package.swift with the iOS${NC}"
        echo -e "${WHITE}deployment target used here. If it was raised, also update ios/RNEmarsysSDK.podspec, ios/Package.swift,${NC}"
        echo -e "${WHITE}README.md (Requirements), the example apps (Podfile, Xcode project, app.json) and the CHANGELOG.${NC}"
        echo ""
    fi
    
    if [ "$SKIP_GIT" = true ]; then
        echo -e "${YELLOW}📝 Changes are applied but not staged or committed (--skip-git).${NC}"
    else
        # Interactive next steps
        echo -e "${CYAN}${BOLD}📝 Next Steps - Let's go through them together:${NC}"
        echo ""
    
        # Step 1: Review changes
        echo -e "${BLUE}${BOLD}📋 Step 1: Review Changes${NC}"
        echo -e "${WHITE}Would you like to see what files were changed?${NC}"
        read -p $'\033[1;32m? Run git diff to review changes? (Y/n): \033[0m' review_confirm
    
        if [[ ! "$review_confirm" =~ ^[nN]$ ]]; then
            echo ""
            echo -e "${CYAN}Running: git diff${NC}"
            (cd "$PROJECT_ROOT" && git diff)
            echo ""
            echo -e "${WHITE}Press any key to continue...${NC}"
            read -n 1 -s
            echo ""
        fi
    
        # Step 2: Commit changes
        echo -e "${BLUE}${BOLD}💾 Step 2: Commit Changes${NC}"
        echo -e "${WHITE}Ready to commit these version updates?${NC}"
    
        # Generate commit message
        if [ "$UPDATE_CHANGELOG" = true ]; then
            COMMIT_MSG="chore: release version $NEW_PACKAGE_VERSION"
        else
            COMMIT_MSG="chore: update versions"
        fi
    
        if [ "$CURRENT_ANDROID_SDK" != "$FINAL_ANDROID_SDK_VERSION" ]; then
            COMMIT_MSG="$COMMIT_MSG

    - Android SDK: $CURRENT_ANDROID_SDK → $FINAL_ANDROID_SDK_VERSION"
        fi
        if [ "$CURRENT_IOS_SDK" != "$NEW_IOS_SDK" ]; then
            COMMIT_MSG="$COMMIT_MSG

    - iOS SDK: $CURRENT_IOS_SDK → $NEW_IOS_SDK"
        fi
        if [ "$CURRENT_PACKAGE" != "$NEW_PACKAGE_VERSION" ]; then
            COMMIT_MSG="$COMMIT_MSG

    - Package: $CURRENT_PACKAGE → $NEW_PACKAGE_VERSION"
        fi
    
        echo -e "${WHITE}Commit message will be:${NC}"
        echo -e "${CYAN}\"$COMMIT_MSG\"${NC}"
        echo ""
    
        read -p $'\033[1;32m? Commit these changes? (y/N): \033[0m' commit_confirm
    
        if [[ "$commit_confirm" =~ ^[yY]$ ]]; then
            echo ""
            echo -e "${CYAN}Running: git add .${NC}"
            (cd "$PROJECT_ROOT" && git add .)
        
            echo -e "${CYAN}Running: git commit -m \"$COMMIT_MSG\"${NC}"
            (cd "$PROJECT_ROOT" && git commit -m "$COMMIT_MSG")
        
            echo ""
            echo -e "${GREEN}${BOLD}✅ Changes committed successfully!${NC}"
            echo ""
            echo -e "${CYAN}💡 Don't forget to push your changes:${NC}"
            echo -e "${WHITE}   git push${NC}"
        else
            echo -e "${YELLOW}📝 Changes are ready but not committed.${NC}"
            echo -e "${WHITE}When you're ready, run:${NC}"
            echo -e "${CYAN}   git add .${NC}"
            echo -e "${CYAN}   git commit -m \"$COMMIT_MSG\"${NC}"
        fi
    fi
else
    echo -e "${RED}${BOLD}❌ Some updates failed. Please check the errors above.${NC}"
    exit 1
fi
