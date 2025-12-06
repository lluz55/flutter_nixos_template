#!/bin/sh

set -e

# No need to check for jq since we're using awk to parse TOML

# Read properties from project.toml
APP_NAME=$(awk -F' *= *' '/^\[app\]/ {found=1} found && /^name/ {print $2; exit}' project.toml | sed 's/"//g')
APP_ID=$(awk -F' *= *' '/^\[app\]/ {found=1} found && /^id/ {print $2; exit}' project.toml | sed 's/"//g')
FRONTEND_VERSION=$(awk -F' *= *' '/^\[frontend\]/ {found=1} found && /^version/ {print $2; exit}' project.toml | sed 's/"//g')
BACKEND_NAME=$(awk -F' *= *' '/^\[backend\]/ {found=1} found && /^name/ {print $2; exit}' project.toml | sed 's/"//g')
BACKEND_VERSION=$(awk -F' *= *' '/^\[backend\]/ {found=1} found && /^version/ {print $2; exit}' project.toml | sed 's/"//g')

echo "--- Configuration ---"
echo "App Name: $APP_NAME"
echo "App ID: $APP_ID"
echo "Frontend Version: $FRONTEND_VERSION"
echo "Backend Name: $BACKEND_NAME"
echo "Backend Version: $BACKEND_VERSION"
echo "---------------------"

# --- Configure Frontend ---
echo "\nConfiguring Frontend (Flutter)..."
# Update pubspec.yaml
sed -i "s/^name: .*/name: $APP_NAME/" frontend/pubspec.yaml
sed -i "s/^version: .*/version: $FRONTEND_VERSION/" frontend/pubspec.yaml
echo "Frontend configured."

# --- Configure Backend ---
echo "\nConfiguring Backend (Go)..."
# Update go.mod
# This is a placeholder, as the go.mod file doesn't exist yet.
# It will be created in the next step.
echo "Backend configuration is a placeholder for now."
echo "Backend configured."


# --- Configure Nix ---
echo "\nConfiguring Nix Flake..."
# Update flake.nix pname for server
sed -i "s/pname = \"server\";/pname = \"$BACKEND_NAME\";/" flake.nix
sed -i "s/pname = \"app-linux\";/pname = \"$APP_NAME-linux\";/" flake.nix
sed -i "s/name = \"app-web\";/name = \"$APP_NAME-web\";/" flake.nix
echo "Nix Flake configured."

echo "\nConfiguration applied successfully!"
