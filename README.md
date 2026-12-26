# CinoEXE

Experimental Windows `.exe` compatibility environment for iPad.

## Current milestone

This commit creates the native iPad app shell and a GitHub Actions workflow that packages an unsigned IPA. The app can import and list executable files locally.

**Important:** this milestone does not execute Windows programs yet. Running arbitrary Windows software requires a CPU emulator and a substantial Windows API compatibility layer. iPadOS also restricts executable memory/JIT, so this project will target an interpreter-based approach and compatibility will be limited.

## Build

Push to `main` or run the **Build CinoEXE IPA** workflow manually. Download the `CinoEXE-unsigned-ipa` artifact from the completed workflow.

## Target

- iPadOS 16.4+
- SwiftUI
- Local document import
- No JIT entitlement assumed
