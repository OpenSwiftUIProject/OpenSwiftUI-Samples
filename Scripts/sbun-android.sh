#!/usr/bin/env bash
# Runs Swift Bundler for the Android samples with the OpenSwiftUI package environment.
#
# Usage: Scripts/sbun-android.sh <bundle|run> <sample> [sbun options]
#
#   Scripts/sbun-android.sh bundle Game2048
#   Scripts/sbun-android.sh run Game2048 --device emulator-5554
#
# Set OPENSWIFTUI_USE_LOCAL_DEPS=1 to build the sibling checkouts.
# Set SBUN to use a Swift Bundler binary that is not on PATH.

set -euo pipefail

if [[ $# -lt 2 ]]; then
  sed -n '2,10p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//' >&2
  exit 2
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SWIFT_RELEASE="${OPENSWIFTUI_ANDROID_SWIFT_RELEASE:-6.3.2}"

export ANDROID_HOME="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
if [[ -z "${JAVA_HOME:-}" ]] && command -v mise >/dev/null 2>&1; then
  java_root="$(mise where java@temurin-17 2>/dev/null || true)"
  [[ -d "$java_root/Contents/Home" ]] && export JAVA_HOME="$java_root/Contents/Home"
fi
[[ -n "${JAVA_HOME:-}" ]] && PATH="$JAVA_HOME/bin:$PATH"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"

swift_sdk="$HOME/Library/org.swift.swiftpm/swift-sdks/swift-$SWIFT_RELEASE-RELEASE_android.artifactbundle/swift-android"
swift_resources="$swift_sdk/swift-resources/usr/lib"

local_deps="${OPENSWIFTUI_USE_LOCAL_DEPS:-0}"
export OPENSWIFTUI_USE_LOCAL_DEPS="$local_deps"
export OPENATTRIBUTEGRAPH_USE_LOCAL_DEPS="$local_deps"
export OPENRENDERBOX_USE_LOCAL_DEPS="$local_deps"
export OPENSWIFTUI_BUILD_FOR_DARWIN_PLATFORM=0
export OPENATTRIBUTEGRAPH_BUILD_FOR_DARWIN_PLATFORM=0
export OPENRENDERBOX_BUILD_FOR_DARWIN_PLATFORM=0
export OPENSWIFTUI_LIBRARY_EVOLUTION=0
export OPENATTRIBUTEGRAPH_LIBRARY_EVOLUTION=0
export OPENRENDERBOX_LIBRARY_EVOLUTION=0
export OPENSWIFTUI_OPENATTRIBUTESHIMS_ATTRIBUTEGRAPH=0
export OPENSWIFTUI_OPENATTRIBUTESHIMS_COMPUTE=1
export OPENATTRIBUTEGRAPH_OPENATTRIBUTESHIMS_COMPUTE=1
export OPENSWIFTUI_OPENATTRIBUTESHIMS_COMPUTE_BINARY=0
export OPENATTRIBUTEGRAPH_OPENATTRIBUTESHIMS_COMPUTE_BINARY=0
unset OPENSWIFTUI_OPENATTRIBUTESHIMS_COMPUTE_SOURCE_VERSION
export OPENATTRIBUTEGRAPH_OPENATTRIBUTESHIMS_COMPUTE_SOURCE_REPO="${OPENATTRIBUTEGRAPH_OPENATTRIBUTESHIMS_COMPUTE_SOURCE_REPO:-OpenSwiftUIProject/Compute}"
export OPENATTRIBUTEGRAPH_OPENATTRIBUTESHIMS_COMPUTE_SOURCE_BRANCH="${OPENATTRIBUTEGRAPH_OPENATTRIBUTESHIMS_COMPUTE_SOURCE_BRANCH:-android/dev}"
export OPENSWIFTUI_UIKIT_CROSS_PLATFORM=1
export OPENSWIFTUI_ANDROID_APP=1
export OPENSWIFTUI_RENDER_GTK=0
export OPENSWIFTUI_SWIFT_TOOLCHAIN_SUPPORTED=0
# The executable links the Swift runtime dynamically; Swift Bundler copies the
# shared libraries it needs. The static directory only supplies libssl and libcrypto.
export OPENRENDERBOX_LIB_SWIFT_PATH="$swift_resources/swift-aarch64"
export OPENSWIFTUI_ANDROID_SWIFT_STATIC_LIB_DIR="$swift_resources/swift_static-aarch64/android"
if [[ "$local_deps" == "1" && -z "${OPENSWIFTUI_UIKIT_CROSS_PLATFORM_PATH:-}" && -d "$REPO_ROOT/../UIKit-cross-platform" ]]; then
  export OPENSWIFTUI_UIKIT_CROSS_PLATFORM_PATH="$(cd "$REPO_ROOT/../UIKit-cross-platform" && pwd -P)"
fi

# Dependency submodules use SSH URLs. Rewrite them for this process tree only.
git_config_count="${GIT_CONFIG_COUNT:-0}"
export "GIT_CONFIG_KEY_${git_config_count}=url.https://github.com/.insteadOf"
export "GIT_CONFIG_VALUE_${git_config_count}=git@github.com:"
export GIT_CONFIG_COUNT="$((git_config_count + 1))"

command="$1"
sample="$2"
shift 2
exec "${SBUN:-sbun}" "$command" "$sample" \
  --directory "$REPO_ROOT/Android" \
  --platform android \
  "$@"
