#!/usr/bin/env bash
#
# All-in-one script to install dependencies, build, and launch AppFlowy
# in debug mode on macOS.
#
# Usage:
#   ./install_and_run_macos.sh          # auto-detect architecture
#   ./install_and_run_macos.sh --skip-deps   # skip dependency installation
#   ./install_and_run_macos.sh --clean        # clean build before building
#
set -euo pipefail

YELLOW="\033[93m"
GREEN="\033[32m"
RED="\033[31m"
CYAN="\033[36m"
ENDCOLOR="\033[0m"

printMessage() { printf "${YELLOW}[AppFlowy] $1${ENDCOLOR}\n"; }
printSuccess() { printf "${GREEN}[AppFlowy] $1${ENDCOLOR}\n"; }
printError()   { printf "${RED}[AppFlowy] $1${ENDCOLOR}\n"; }
printStep()    { printf "${CYAN}[AppFlowy] === $1 ===${ENDCOLOR}\n"; }

SKIP_DEPS=false
CLEAN_BUILD=false
for arg in "$@"; do
  case "$arg" in
    --skip-deps) SKIP_DEPS=true ;;
    --clean)     CLEAN_BUILD=true ;;
  esac
done

# Detect architecture
ARCH=$(uname -m)
if [ "$ARCH" = "arm64" ] || [ "$ARCH" = "aarch64" ]; then
  CARGO_MAKE_PROFILE="development-mac-arm64"
  RUST_TARGET="aarch64-apple-darwin"
  printMessage "Detected Apple Silicon (arm64)"
else
  CARGO_MAKE_PROFILE="development-mac-x86_64"
  RUST_TARGET="x86_64-apple-darwin"
  printMessage "Detected Intel (x86_64)"
fi

# Find repo root (this script lives in frontend/scripts/install_dev_env/)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
FRONTEND_DIR="$REPO_ROOT/frontend"
FLUTTER_APP_DIR="$FRONTEND_DIR/appflowy_flutter"

printMessage "Repository root: $REPO_ROOT"
printMessage "Frontend dir: $FRONTEND_DIR"

########################################################################
# STEP 1: Install dependencies
########################################################################
if [ "$SKIP_DEPS" = false ]; then
  printStep "Step 1/6: Installing dependencies"

  # Check for Homebrew
  if ! command -v brew &>/dev/null; then
    printError "Homebrew is not installed. Install it from https://brew.sh"
    printError "Run: /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
    exit 1
  fi

  # Install Rust if not present
  if ! command -v rustc &>/dev/null; then
    printMessage "Installing Rust via Homebrew..."
    brew install rustup-init
    rustup-init -y --default-toolchain=stable
    source "$HOME/.cargo/env"
  else
    printSuccess "Rust already installed: $(rustc --version)"
  fi

  # Ensure cargo is in PATH
  if [ -f "$HOME/.cargo/env" ]; then
    source "$HOME/.cargo/env"
  fi

  # Install Rust targets for macOS
  printMessage "Adding Rust compile targets..."
  rustup target add "$RUST_TARGET"

  # Install sqlite3
  if ! brew list sqlite3 &>/dev/null; then
    printMessage "Installing SQLite3..."
    brew install sqlite3
  else
    printSuccess "SQLite3 already installed"
  fi

  # Check Flutter
  if ! command -v flutter &>/dev/null; then
    printError "Flutter is not installed."
    printError "Install Flutter 3.27.4 from https://docs.flutter.dev/get-started/install/macos"
    exit 1
  fi

  # Check Flutter version
  FLUTTER_VERSION=$(flutter --version 2>/dev/null | grep -oE 'Flutter [^ ]+' | grep -oE '[^ ]+$' || echo "unknown")
  if [ "$FLUTTER_VERSION" != "3.27.4" ]; then
    printMessage "Flutter version is $FLUTTER_VERSION, switching to 3.27.4..."
    FLUTTER_PATH=$(which flutter)
    FLUTTER_PATH=${FLUTTER_PATH%/bin/flutter}
    (cd "$FLUTTER_PATH" && git checkout 3.27.4)
    printSuccess "Switched to Flutter 3.27.4"
  else
    printSuccess "Flutter 3.27.4 already active"
  fi

  # Enable macOS desktop
  flutter config --enable-macos-desktop

  # Install cargo-make if not present
  if ! command -v cargo-make &>/dev/null && ! command -v makers &>/dev/null; then
    printMessage "Installing cargo-make..."
    cargo install --force cargo-make
  else
    printSuccess "cargo-make already installed"
  fi

  # Install duckscript if not present
  if ! command -v duck &>/dev/null; then
    printMessage "Installing duckscript_cli..."
    cargo install --force --locked duckscript_cli
  else
    printSuccess "duckscript already installed"
  fi

  # Install protoc-gen-dart if not present
  if ! command -v protoc-gen-dart &>/dev/null; then
    printMessage "Installing protoc-gen-dart..."
    dart pub global activate protoc_plugin
  else
    printSuccess "protoc-gen-dart already installed"
  fi

  printSuccess "All dependencies installed!"
else
  printMessage "Skipping dependency installation (--skip-deps)"
  # Still need cargo in PATH
  if [ -f "$HOME/.cargo/env" ]; then
    source "$HOME/.cargo/env"
  fi
fi

########################################################################
# STEP 2: Flutter doctor check
########################################################################
printStep "Step 2/6: Running flutter doctor"
flutter doctor || true

########################################################################
# STEP 3: Build Rust FFI library (debug)
########################################################################
printStep "Step 3/6: Building Rust FFI library (debug, target: $RUST_TARGET)"
cd "$FRONTEND_DIR"

cargo make --profile "$CARGO_MAKE_PROFILE" appflowy-core-dev

printSuccess "Rust FFI library built successfully!"

# Verify the .a file was created
LIB_PATH="$FLUTTER_APP_DIR/packages/appflowy_backend/macos/libdart_ffi.a"
if [ -f "$LIB_PATH" ]; then
  printSuccess "Static library found: $LIB_PATH ($(du -h "$LIB_PATH" | cut -f1))"
else
  printError "Static library NOT found at $LIB_PATH"
  printError "Build may have failed. Check the output above."
  exit 1
fi

########################################################################
# STEP 4: Code generation
########################################################################
printStep "Step 4/6: Running code generation"
cd "$FRONTEND_DIR"

if [ -f "scripts/code_generation/generate.sh" ]; then
  bash scripts/code_generation/generate.sh
else
  printMessage "No code generation script found, running flutter pub get..."
  cd "$FLUTTER_APP_DIR"
  flutter pub get
fi

########################################################################
# STEP 5: Flutter build (debug)
########################################################################
printStep "Step 5/6: Building Flutter app (debug)"
cd "$FLUTTER_APP_DIR"

if [ "$CLEAN_BUILD" = true ]; then
  printMessage "Cleaning previous build..."
  flutter clean
fi

flutter pub get
flutter build macos --debug --verbose

printSuccess "Flutter build completed!"

# Check for the .app bundle
APP_BUNDLE="$FLUTTER_APP_DIR/build/macos/Build/Products/Debug/AppFlowy.app"
if [ -d "$APP_BUNDLE" ]; then
  printSuccess "App bundle found: $APP_BUNDLE"
else
  printError "App bundle NOT found at expected location."
  printMessage "Searching for .app bundle..."
  find "$FLUTTER_APP_DIR/build" -name "*.app" -type d 2>/dev/null || true
  exit 1
fi

########################################################################
# STEP 6: Launch the app
########################################################################
printStep "Step 6/6: Launching AppFlowy in debug mode"

# Copy to product directory
PRODUCT_DIR="$FLUTTER_APP_DIR/product/0.9.9/macos/Debug"
mkdir -p "$PRODUCT_DIR"
cp -R "$APP_BUNDLE" "$PRODUCT_DIR/AppFlowy.app"
printSuccess "Copied to: $PRODUCT_DIR/AppFlowy.app"

# Launch the app
printSuccess "Launching AppFlowy..."
open "$APP_BUNDLE"

printSuccess "============================================"
printSuccess "  AppFlowy launched successfully!"
printSuccess "============================================"
printMessage ""
printMessage "To re-run without reinstalling dependencies:"
printMessage "  $0 --skip-deps"
printMessage ""
printMessage "To run with flutter debug tools:"
printMessage "  cd $FLUTTER_APP_DIR"
printMessage "  flutter run -d macos --debug"
printMessage ""
printMessage "To attach a debugger:"
printMessage "  flutter attach -d macos"
