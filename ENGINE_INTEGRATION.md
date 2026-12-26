# CinoEXE runtime integration

## Backend selected

Use [Contonion/WineGlass](https://github.com/Contonion/WineGlass) as the first real execution backend rather than writing a CPU emulator and Win32 layer from scratch.

Upstream repository facts checked on 2026-12-26:

- Apache-2.0 license.
- PE/PE32+ loader and x86/x86-64 execution through Blink.
- Win32 API thunk layer and iOS file mapping.
- Metal compositor and a document picker that copies and launches a selected executable.
- Upstream status is experimental and compatibility is incomplete.

## Integration requirements

1. Vendor or pin an exact WineGlass commit and preserve its Apache-2.0 license and notices.
2. Build Blink for arm64 iOS and verify whether the interpreter-only configuration works without JIT.
3. Build the upstream engine and run its bundled probe executables in CI or a macOS harness.
4. Integrate its C engine API (`wg_engine_create`, `wg_engine_init`, `wg_engine_load_pe`, `wg_engine_run`, `wg_engine_tick`) into the CinoEXE app.
5. Keep the existing Programs library and launch imported files by their sandbox URL.
6. Test the resulting IPA on a physical iPad. A successful Xcode build alone does not prove that the emulator works on-device.

## Important blocker

The upstream README and source configuration are not fully consistent about JIT. The bridge source describes JIT support, while its build notes mention `--disable-jit`. The current Blink repository lookup did not expose the referenced `config.h.ios` file. Do not silently assume an interpreter-only build works. Resolve this and test it before claiming CinoEXE can launch arbitrary EXEs.

## Current product truth

Until the backend is compiled, integrated, and tested on-device, CinoEXE remains a file importer, not an emulator.
