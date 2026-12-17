# Changelog

All notable changes to **GitHub Auto Push** are documented here.

## [2.0.0] - 2026-12-17
### Added
- Editable Git author name and email prompts with pre-filled defaults.
- Detection of an existing remote branch.
- Automatic merge attempt for unrelated remote histories.
- Optional force-push fallback after confirmation.
- Visible terminal for GitHub authentication.
- `Run-AutoPush.bat` launcher.

### Fixed
- Handles repositories that already contain a local commit and projects with no staged changes.
- Uses a temporary commit-message file.

## [1.0.0] - Initial release
- Basic VBScript popup workflow for local Git initialization and push.
