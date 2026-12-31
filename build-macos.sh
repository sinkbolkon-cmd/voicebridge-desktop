#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build/deps build/dist
if [ ! -d build/deps/whisper.cpp ]; then git clone --depth 1 --branch v1.8.2 https://github.com/ggml-org/whisper.cpp.git build/deps/whisper.cpp; fi
if [ ! -d build/deps/llama.cpp ]; then git clone --depth 1 --branch b13837 https://github.com/ggml-org/llama.cpp.git build/deps/llama.cpp; fi
cmake -S build/deps/whisper.cpp -B build/deps/whisper.cpp/build -DCMAKE_BUILD_TYPE=Release -DGGML_METAL=ON
cmake --build build/deps/whisper.cpp/build --config Release --target whisper-cli -j 4
cmake -S build/deps/llama.cpp -B build/deps/llama.cpp/build -DCMAKE_BUILD_TYPE=Release -DGGML_METAL=ON
cmake --build build/deps/llama.cpp/build --config Release --target llama-completion -j 4

APP="build/dist/VoiceBridge.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/Tools"
cp Info.plist "$APP/Contents/Info.plist"
swiftc -parse-as-library -swift-version 5 -O -framework SwiftUI -framework AVFoundation -framework AppKit -framework UniformTypeIdentifiers VoiceBridge.swift -o "$APP/Contents/MacOS/VoiceBridge"
cp build/deps/whisper.cpp/build/bin/whisper-cli "$APP/Contents/Resources/Tools/"
cp build/deps/llama.cpp/build/bin/llama-completion "$APP/Contents/Resources/Tools/"
find build/deps/whisper.cpp/build/bin build/deps/llama.cpp/build/bin -maxdepth 1 -name '*.dylib' -exec cp {} "$APP/Contents/Resources/Tools/" \;
cp build/deps/whisper.cpp/LICENSE "$APP/Contents/Resources/whisper-LICENSE"
cp build/deps/llama.cpp/LICENSE "$APP/Contents/Resources/llama-LICENSE"
codesign --force --deep --sign - "$APP"
ditto -c -k --sequesterRsrc --keepParent "$APP" build/dist/VoiceBridge-5.1-macOS-app.zip
hdiutil create -volname VoiceBridge -srcfolder "$APP" -ov -format UDZO build/dist/VoiceBridge-5.1-macOS.dmg
echo "Built build/dist/VoiceBridge-5.1-macOS.dmg"
