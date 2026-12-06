# JoyVox development

## Project layout

- Repository: `https://github.com/kingjoyeuse/joyvox`, branch `main`, local folder `C:\Repos\kingpin-joyvox`.
- `gui/`: Native Windows Go/Win32 launcher (stdlib only, no external Go modules).
- `app/`: Python local speech-recognition backend (`faster-whisper`, `PyAudio`, `pynput`, `pygame`).
- `defaults/`: Tracked pristine config and dictionary templates (`joyvox_config.cfg`, `joyvox_dictionary.cfg`).
- `tools/`: Local Go setup, dev/release build scripts, runtime installer, dependency checker, and GitHub publisher.
- `tests/`: Python backend regression tests (`tests/test_*.py`); Go launcher tests live in `gui/*_test.go`.

## Build, test, and release workflow

- Local dev build: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\build-dev.ps1`. This prepares embedded resources (`gui/payload/`, `gui/resource_windows_amd64.syso`), runs `go test ./gui`, builds `JoyVox-dev.exe`, and updates `JoyVox - Latest Build.lnk`.
- Direct Go commands: dot-source `tools\setup-go.ps1` first. The local Go toolchain and build cache live in ignored `.joyvox\toolchains` (no global `PATH` changes needed).
- Dev builds preserve `joyvox.exe` and `release\`. Close any running launcher before opening `JoyVox-dev.exe` (single instance per folder; both use the root config and `.joyvox` runtime).
- Python tests: set `PYTHONPATH=app` and run `.\.joyvox\venv\Scripts\python.exe -m unittest discover -s tests -v`.
- Releases: never overwrite or republish an existing tagged release. For a new version, update `VERSION`, `app/joyvox_core.py`, `gui/model.go`, `gui/joyvox.manifest`, and release notes, then rebuild with `tools\build-release.ps1`.
- Verification: compilation and automated tests do not substitute for visual or in-game verification. Ask for explicit user consent before running GUI automation.
- GitHub CLI quirk: `gh auth status` can fail when an unrelated saved account is expired even though `kingjoyeuse` works. Check `gh api user` instead; do not delete unrelated credentials.

## Launcher UI invariants

- Upper-right header controls stay in order: gear (Advanced settings), Stop, Start, with runtime status directly below.
- Dependencies sit inside the outlined status panel (with autoexec status beneath the dependency line), followed by the five binding buttons without a "Quick binds" heading.
- Below bindings: left column holds Game executable, Game / mod output folder, and Microphone with equal-width folder/refresh icon buttons; right column holds the always-visible voice-model picker with descriptions. The game is launched separately.
- The model picker preserves custom saved values, `auto` resolution display without leaking display labels into config, keyboard navigation, and disabled state while recognition is running.
- Activity stays at the bottom, follows new entries while at the bottom, preserves scroll/selection when the user scrolls up, and resumes following on return to the bottom.
