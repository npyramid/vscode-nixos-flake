#!/usr/bin/env bash

# Simple script to update VS Code (stable, linux-x64) version in a package-only flake

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

if [[ ! -f "flake.nix" ]]; then
  print_error "This script must be run from the vscode-nixos-flake directory"
  exit 1
fi

if ! command -v curl >/dev/null; then
  print_error "curl is required"
  exit 1
fi

if ! command -v jq >/dev/null; then
  print_error "jq is required"
  exit 1
fi

if ! command -v nix-prefetch-url >/dev/null; then
  print_error "nix-prefetch-url is required"
  exit 1
fi

API_URL="https://update.code.visualstudio.com/api/update/linux-x64/stable/latest"

print_info "VS Code Package Flake Updater"
print_info "Fetching latest release metadata..."

json=$(curl -fsSL "$API_URL")
new_version=$(echo "$json" | jq -r '.name')
new_url=$(echo "$json" | jq -r '.url')

if [[ -z "$new_version" || -z "$new_url" || "$new_version" == "null" || "$new_url" == "null" ]]; then
  print_error "Failed to parse update API response"
  exit 1
fi

current_version=$(grep -o 'version = "[^"]*";' flake.nix | head -1 | sed 's/version = "//;s/";//')
current_url=$(grep -o 'https://[^\"]*' flake.nix | grep 'vscode\.' | head -1 || true)
current_hash=$(grep -o 'sha256 = "[^"]*";' flake.nix | head -1 | sed 's/sha256 = "//;s/";//')

print_info "Current version: ${current_version:-unknown}"
print_info "Latest  version: $new_version"

if [[ -n "${current_version:-}" && "$current_version" == "$new_version" ]]; then
  print_success "Package is already up-to-date"
  exit 0
fi

print_info "Latest URL: $new_url"
print_info "Prefetching SHA256 (this downloads the tarball once)..."
new_hash=$(nix-prefetch-url "$new_url")

if [[ -z "$new_hash" ]]; then
  print_error "Failed to compute hash"
  exit 1
fi

print_success "SHA256: $new_hash"

print_info "Updating flake.nix..."

sed -i "s|version = \"[^\"]*\";|version = \"$new_version\";|" flake.nix

if [[ -n "${current_url:-}" ]]; then
  sed -i "s|$current_url|$new_url|g" flake.nix
else
  # Fallback: replace the vscodeSrc.url line if URL wasn't detected by grep
  sed -i "s|url = \"[^\"]*\";|url = \"$new_url\";|" flake.nix
fi

sed -i "s|sha256 = \"[^\"]*\";|sha256 = \"$new_hash\";|" flake.nix

print_success "flake.nix updated"

print_info "Testing build..."
if nix build .#vscode; then
  print_success "Build successful"
  if [[ -x "./result/bin/code" ]]; then
    built_version=$(./result/bin/code --version 2>/dev/null | head -1 || true)
    print_info "Built version: ${built_version:-unknown}"
  else
    print_warning "./result/bin/code not found (but build succeeded)"
  fi
else
  print_error "Build failed"
  exit 1
fi

print_success "Update complete"
