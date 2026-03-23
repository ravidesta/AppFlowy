#!/usr/bin/env bash
#
# AppFlowy macOS: Fully automated install, build, and debug launch script.
# This script installs all dependencies, builds the Rust core and Flutter app,
# and launches AppFlowy in debug mode.
#
# Usage:
#   chmod +x install_and_debug_macos.sh
#   ./install_and_debug_macos.sh [--arch arm64|x86_64] [--skip-deps] [--no-launch]
#
# Requirements: macOS 11.0+, Xcode command line tools
#

set -euo pipefail

# ── Colors ───────────────────────────────────────────────────────────────────
RED="\033[0;31m"
GREEN="\033[0;32m"
YELLOW="\033[1;33m"
BLUE="\033[0;34m"
NC="\033[0m" # No Color

# ── Logging ──────────────────────────────────────────────────────────────────
info()    { printf "${BLUE}[INFO]${NC} %s\n" "$*"; }
success() { printf "${GREEN}[OK]${NC} %s\n" "$*"; }
warn()    { printf "${YELLOW}[WARN]${NC} %s\n" "$*"; }
error()   { printf "${RED}[ERROR]${NC} %s\n" "$*" >&2; }
fatal()   { error "$*"; exit 1; }

# ── Defaults ─────────────────────────────────────────────────────────────────
SKIP_DEPS=false
NO_LAUNCH=false
FLUTTER_REQUIRED_VERSION="3.27.4"

# Detect architecture
if [[ "$(uname -m)" == "arm64" ]]; then
    TARGET_ARCH="arm64"
    RUST_TARGET="aarch64-apple-darwin"
    CARGO_MAKE_PROFILE="development-mac-arm64"
else
    TARGET_ARCH="x86_64"
    RUST_TARGET="x86_64-apple-darwin"
    CARGO_MAKE_PROFILE="development-mac-x86_64"
fi

# ── Parse arguments ──────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
    case "$1" in
        --arch)
            shift
            if [[ "$1" == "arm64" ]]; then
                TARGET_ARCH="arm64"
                RUST_TARGET="aarch64-apple-darwin"
                CARGO_MAKE_PROFILE="development-mac-arm64"
            elif [[ "$1" == "x86_64" ]]; then
                TARGET_ARCH="x86_64"
                RUST_TARGET="x86_64-apple-darwin"
                CARGO_MAKE_PROFILE="development-mac-x86_64"
            else
                fatal "Unknown architecture: $1 (expected arm64 or x86_64)"
            fi
            ;;
        --skip-deps)
            SKIP_DEPS=true
            ;;
        --no-launch)
            NO_LAUNCH=true
            ;;
        -h|--help)
            echo "Usage: $0 [--arch arm64|x86_64] [--skip-deps] [--no-launch]"
            echo ""
            echo "Options:"
            echo "  --arch        Target architecture (default: auto-detect)"
            echo "  --skip-deps   Skip dependency installation"
            echo "  --no-launch   Build only, don't launch the app"
            exit 0
            ;;
        *)
            fatal "Unknown option: $1"
            ;;
    esac
    shift
done

# ── Resolve repo root ───────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Navigate up from frontend/scripts/install_dev_env/ to repo root
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
FRONTEND_DIR="$REPO_ROOT/frontend"
FLUTTER_APP_DIR="$FRONTEND_DIR/appflowy_flutter"

info "Repository root: $REPO_ROOT"
info "Target architecture: $TARGET_ARCH ($RUST_TARGET)"
info "Cargo make profile: $CARGO_MAKE_PROFILE"

# ── Validate platform ───────────────────────────────────────────────────────
if [[ "$(uname -s)" != "Darwin" ]]; then
    fatal "This script must be run on macOS. Detected: $(uname -s)"
fi

# ── Step 1: Install dependencies ────────────────────────────────────────────
install_deps() {
    info "=== Step 1: Installing dependencies ==="

    # Check for Xcode command line tools
    if ! xcode-select -p &>/dev/null; then
        info "Installing Xcode command line tools..."
        xcode-select --install
        warn "Please complete the Xcode CLI tools installation and re-run this script."
        exit 0
    fi
    success "Xcode command line tools found"

    # Check/install Homebrew
    if ! command -v brew &>/dev/null; then
        info "Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        # Add brew to PATH for Apple Silicon
        if [[ -f /opt/homebrew/bin/brew ]]; then
            eval "$(/opt/homebrew/bin/brew shellenv)"
        fi
    fi
    success "Homebrew available"

    # Install Rust via rustup
    if ! command -v rustup &>/dev/null; then
        if ! command -v rustup-init &>/dev/null; then
            info "Installing Rust via Homebrew..."
            brew install rustup-init
        fi
        info "Initializing Rust toolchain..."
        rustup-init -y --default-toolchain stable
        source "$HOME/.cargo/env"
    fi
    success "Rust $(rustc --version | awk '{print $2}') installed"

    # Add the correct Rust target
    info "Adding Rust target: $RUST_TARGET"
    rustup target add "$RUST_TARGET"
    success "Rust target $RUST_TARGET ready"

    # Install sqlite3
    if ! brew list sqlite3 &>/dev/null; then
        info "Installing sqlite3..."
        brew install sqlite3
    fi
    success "sqlite3 available"

    # Install/check Flutter
    if ! command -v flutter &>/dev/null; then
        info "Flutter not found. Installing via Homebrew..."
        brew install --cask flutter
    fi

    FLUTTER_VERSION=$(flutter --version 2>/dev/null | grep -oE 'Flutter [^ ]+' | grep -oE '[^ ]+$' || echo "unknown")
    if [[ "$FLUTTER_VERSION" != "$FLUTTER_REQUIRED_VERSION" ]]; then
        warn "Flutter version $FLUTTER_VERSION found, need $FLUTTER_REQUIRED_VERSION"
        FLUTTER_PATH=$(which flutter)
        FLUTTER_SDK_PATH="${FLUTTER_PATH%/bin/flutter}"
        info "Switching Flutter to version $FLUTTER_REQUIRED_VERSION..."
        (cd "$FLUTTER_SDK_PATH" && git checkout "$FLUTTER_REQUIRED_VERSION")
        success "Switched to Flutter $FLUTTER_REQUIRED_VERSION"
    else
        success "Flutter $FLUTTER_REQUIRED_VERSION already installed"
    fi

    # Enable macOS desktop support
    info "Enabling macOS desktop support..."
    flutter config --enable-macos-desktop

    # Install cargo-make
    if ! command -v cargo-make &>/dev/null && ! command -v makers &>/dev/null; then
        info "Installing cargo-make..."
        cargo install --force cargo-make
    fi
    success "cargo-make available"

    # Install duckscript
    if ! command -v duck &>/dev/null; then
        info "Installing duckscript..."
        cargo install --force --locked duckscript_cli
    fi
    success "duckscript available"

    # Precache Flutter artifacts
    info "Running flutter precache..."
    flutter precache --macos

    success "=== All dependencies installed ==="
}

# ── Step 2: Build Rust core ─────────────────────────────────────────────────
build_rust_core() {
    info "=== Step 2: Building AppFlowy Rust core (debug) ==="
    cd "$FRONTEND_DIR"

    info "Running: cargo make --profile $CARGO_MAKE_PROFILE appflowy-core-dev"
    cargo make --profile "$CARGO_MAKE_PROFILE" appflowy-core-dev

    success "=== Rust core built successfully ==="
}

# ── Step 3: Code generation ─────────────────────────────────────────────────
run_code_generation() {
    info "=== Step 3: Running code generation ==="
    cd "$FRONTEND_DIR"

    cargo make --profile "$CARGO_MAKE_PROFILE" code_generation

    success "=== Code generation complete ==="
}

# ── Step 4: Flutter build (debug) ───────────────────────────────────────────
build_flutter() {
    info "=== Step 4: Building Flutter app (debug) ==="
    cd "$FLUTTER_APP_DIR"

    info "Getting Flutter dependencies..."
    flutter pub get

    info "Building macOS app in debug mode..."
    flutter build macos --debug --verbose

    success "=== Flutter build complete ==="
}

# ── Step 5: Launch the app ──────────────────────────────────────────────────
launch_app() {
    info "=== Step 5: Launching AppFlowy in debug mode ==="
    cd "$FLUTTER_APP_DIR"

    # Try to find the built app
    APP_BUNDLE="$FLUTTER_APP_DIR/build/macos/Build/Products/Debug/AppFlowy.app"

    if [[ -d "$APP_BUNDLE" ]]; then
        success "App bundle found at: $APP_BUNDLE"
        info "Launching AppFlowy..."
        open "$APP_BUNDLE"
        success "AppFlowy launched!"
    else
        warn "App bundle not found at expected path."
        info "Trying flutter run instead..."
        flutter run -d macos --debug
    fi
}

# ── Step 6: Alternative - Full cargo make flow ──────────────────────────────
build_full_cargo_make() {
    info "=== Building via cargo make (full pipeline) ==="
    cd "$FRONTEND_DIR"

    # This runs: core build -> code generation -> flutter build -> copy to product
    info "Running: cargo make --profile $CARGO_MAKE_PROFILE appflowy-dev"
    cargo make --profile "$CARGO_MAKE_PROFILE" appflowy-dev

    success "=== Full build complete ==="
}

# ── Main ─────────────────────────────────────────────────────────────────────
main() {
    echo ""
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║        AppFlowy macOS - Install, Build & Debug              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo ""

    # Step 1: Dependencies
    if [[ "$SKIP_DEPS" == "false" ]]; then
        install_deps
    else
        info "Skipping dependency installation (--skip-deps)"
    fi

    # Steps 2-4: Build using cargo make's full pipeline
    # This handles: rust core -> code generation -> flutter build -> copy to product
    build_full_cargo_make

    # Step 5: Launch
    if [[ "$NO_LAUNCH" == "false" ]]; then
        launch_app
    else
        info "Skipping app launch (--no-launch)"
    fi

    echo ""
    success "=== Done! ==="
    echo ""
    info "Useful commands:"
    info "  Re-build Rust core:   cd frontend && cargo make --profile $CARGO_MAKE_PROFILE appflowy-core-dev"
    info "  Re-build Flutter:     cd frontend/appflowy_flutter && flutter build macos --debug"
    info "  Run in debug mode:    cd frontend/appflowy_flutter && flutter run -d macos --debug"
    info "  Full rebuild:         cd frontend && cargo make --profile $CARGO_MAKE_PROFILE appflowy-dev"
    echo ""
}

main
