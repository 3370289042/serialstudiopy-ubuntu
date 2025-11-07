# Repository Guidelines

## Project Structure & Module Organization
- App entry: `main.py` (PyQt6 UI, plotting, serial tools).
- Modules: `helpers.py` (conversions/parsing), `serial_worker.py` (QThread serial reader).
- Build scripts: `build_linux.sh`, `build_windows.bat`, packaging spec `SerialStudioPy.spec`.
- Build artifacts: `dist/`, `build/` (ignored from review unless relevant).

## Build, Test, and Development Commands
- Setup env: `python3 -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt`
- Run locally: `python3 main.py`
- Package (Linux): `chmod +x build_linux.sh && ./build_linux.sh` → `dist/SerialStudioPy/`
- Package (Windows): `build_windows.bat` → `dist/SerialStudioPy/`

## Coding Style & Naming Conventions
- Python 3.10+, PEP 8, 4‑space indents. Keep imports grouped/stdlib→third‑party→local.
- Use type hints where practical. Functions/vars: `snake_case`; classes/Qt widgets: `PascalCase`.
- Keep UI strings in Chinese to match existing terminology.
- Prefer explicit errors over silent excepts; avoid broad `except:`.

## Testing Guidelines
- No formal test suite yet. If adding tests, use `pytest` with files under `tests/test_*.py`.
- Prioritize pure functions and framing logic: `parse_hex_string`, `float_to_bytes`, `SerialReader` parsing.
- Aim for ~80% coverage on touched modules. Run with `pytest -q`.

## Commit & Pull Request Guidelines
- Use Conventional Commits style (e.g., `feat: add channel controls`, `fix: handle serial disconnect`).
- Keep commits focused; include before/after screenshots or short GIFs for UI changes.
- In PRs, describe what/why/how, list platforms tested (Linux/Windows), and link issues.

## Architecture Overview
- GUI orchestration in `main.py`; serial I/O on a `QThread` (`SerialReader`).
- Helpers provide isolated conversions and parsing; PyInstaller bundles via `SerialStudioPy.spec`.

## Agent‑Specific Instructions
- Follow these conventions; keep changes minimal and scoped.
- Do not rename top‑level files or move build scripts without discussion.
- If you add tooling (tests/lint/format), document it here and in the PR.

