#!/usr/bin/env bash
# Manages the west workspace of local builds. The versions of ZMK, Zephyr and Ækeynox
# come from config/west.yml.
#
# - Run this script to install everything a local build needs. It is safe to run it again.
# - Source this script to use its variables and functions. Sourcing installs nothing.

# The root of this repo.
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." &>/dev/null && pwd)
# The workspace root cannot be the root of this repo: west clones Zephyr into zephyr/,
# and this repo has its own zephyr/ folder.
WORKSPACE=${WORKSPACE:-$SCRIPT_DIR/workspace}
# Zephyr SDK compilers to install: names separated by spaces, or "all".
# The Quacken keyboards have an ARM processor.
SDK_TOOLCHAINS=${SDK_TOOLCHAINS:-arm-zephyr-eabi}

# Creates or updates the workspace. The caller ends up in the workspace root, with the venv
# active if it exists. Exits the calling script if the update fails.
setup_workspace() {
	if [ -f "$SCRIPT_DIR/.venv/bin/activate" ]; then
		source "$SCRIPT_DIR/.venv/bin/activate"
	fi
	mkdir -p "$WORKSPACE/config"
	cp "$SCRIPT_DIR/config/west.yml" "$WORKSPACE/config/"
	cd "$WORKSPACE" || exit 1
	[ -d .west ] || west init -l config || exit 1
	west update || exit 1
	west zephyr-export >/dev/null
}

# Needs uv and the host dependencies of Zephyr. The Zephyr SDK goes to $HOME.
install_toolchain() {
	[ -d "$SCRIPT_DIR/.venv" ] || uv venv "$SCRIPT_DIR/.venv"
	source "$SCRIPT_DIR/.venv/bin/activate"
	uv pip install west
	setup_workspace
	uv pip install -r zephyr/scripts/requirements-base.txt protobuf grpcio-tools
	if [ "$SDK_TOOLCHAINS" = all ]; then
		west sdk install
	else
		west sdk install -t $SDK_TOOLCHAINS
	fi
}

# This condition is false when the script is sourced.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
	set -euo pipefail
	install_toolchain
fi
