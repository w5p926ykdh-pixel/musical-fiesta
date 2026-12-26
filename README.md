# CinoEXE

CinoEXE is intended to run Windows `.exe` programs locally on iPadOS.

## Current status

The current app is only a document importer and file library. **It does not execute Windows programs yet.** Do not treat the current IPA as an emulator.

## Runtime direction

The selected prototype backend is [WineGlass](https://github.com/Contonion/WineGlass), an Apache-2.0 iOS project containing:

- Windows PE/PE32+ executable loading
- x86/x86-64 instruction execution through Blink
- A growing Win32 API compatibility layer
- iOS file access and Metal-based window rendering

WineGlass is an experimental compatibility layer, not a complete Windows installation. Its upstream project reports partial application compatibility, and some builds use JIT functionality that may require capabilities unavailable to an ordinary sideloaded app. A no-JIT build must be verified on a real iPad before it can be advertised as supported.

## Build status

The existing GitHub Actions workflow still builds the file-library prototype. It does **not** package WineGlass yet.

## Device target

- iPadOS 17+
- Apple Silicon / ARM64
- Local files only
- No claim of universal `.exe` compatibility
