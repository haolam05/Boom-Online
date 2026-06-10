#!/usr/bin/env bash
#
# Build a macOS application bundle (dist/BoomOnline.app) for Boom-Online.
#
# A native executable cannot be cross-built from Windows, so run this script ON A
# MAC. It produces a double-clickable BoomOnline.app that contains the game source
# and all assets and launches them with the Ruby found on PATH.
#
# PREREQUISITES (run once on the Mac):
#   1. Install Homebrew:  https://brew.sh
#   2. Install Ruby + gosu's runtime libs and gems:
#        brew install ruby sdl2
#        echo 'export PATH="/opt/homebrew/opt/ruby/bin:$PATH"' >> ~/.zshrc
#        source ~/.zshrc
#        gem install gosu gosu_more_drawables
#      (Use the Homebrew Ruby; recent macOS no longer ships a usable system Ruby.)
#
# USAGE (from the repository root):
#        chmod +x build_macos.sh
#        ./build_macos.sh
#        open dist/BoomOnline.app
#        dist/BoomOnline.app/Contents/MacOS/BoomOnline (DEBUG version)
# NOTE ON "STANDALONE": this bundle still relies on a Ruby + gosu being installed
# on the target Mac (it is not a fully static binary). For a single, dependency-free
# binary, build with Tebako instead (https://github.com/tebako/tebako) and drop the
# resulting executable into Contents/MacOS/ in place of the launcher below.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
APP="$ROOT/dist/BoomOnline.app"

echo "Building $APP ..."
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

# Copy game code and assets into the bundle's Resources directory.
cp -R "$ROOT/lib" "$ROOT/images" "$ROOT/audio" "$APP/Contents/Resources/"

# Info.plist
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>            <string>Boom Online</string>
    <key>CFBundleDisplayName</key>     <string>Boom Online</string>
    <key>CFBundleIdentifier</key>      <string>com.haolam.boomonline</string>
    <key>CFBundleVersion</key>         <string>1.0.0</string>
    <key>CFBundleShortVersionString</key><string>1.0.0</string>
    <key>CFBundlePackageType</key>     <string>APPL</string>
    <key>CFBundleExecutable</key>      <string>BoomOnline</string>
    <key>NSHighResolutionCapable</key> <true/>
</dict>
</plist>
PLIST

# Launcher: cd into Resources and run the game. game.rb resolves its own asset
# paths via __dir__, so images/audio load correctly from inside the bundle.
cat > "$APP/Contents/MacOS/BoomOnline" <<'LAUNCH'
#!/usr/bin/env bash
set -e
RES="$(cd "$(dirname "$0")/../Resources" && pwd)"
cd "$RES"
exec ruby lib/game.rb
LAUNCH
chmod +x "$APP/Contents/MacOS/BoomOnline"

echo "Done -> $APP"
echo "Run it with:  open \"$APP\""
