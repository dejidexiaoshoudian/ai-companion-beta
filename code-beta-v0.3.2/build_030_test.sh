#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
xcodegen generate
xcodebuild -project AICompanionLite.xcodeproj -scheme AICompanionLite -configuration Release -derivedDataPath build build
