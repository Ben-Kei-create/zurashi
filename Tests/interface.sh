#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
device="${1:?Supply the iOS Simulator UDID}"
project=$(mktemp -d)
trap 'rm -rf "$project"' EXIT
cp -R zurashi "$project/"
mkdir "$project/UITests"
cp Tests/Interface/Flow.swift "$project/UITests/"
cp Tests/Interface/project.yml "$project/"
cd "$project"
xcodegen generate
xcodebuild -quiet -scheme ZTest -destination "id=$device" -parallel-testing-enabled NO test
