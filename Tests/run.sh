#!/bin/bash
# Created by Tyler Hillsman on 12/20/26.
set -euo pipefail
cd "$(dirname "$0")/.."
output="${STUDIO_DERIVED_DATA:-$PWD/.build}"
mkdir -p "$output"
xcrun swiftc -parse-as-library -swift-version 6 Tests/WebKit.swift -o "$output/test-mastodon"
"$output/test-mastodon"
