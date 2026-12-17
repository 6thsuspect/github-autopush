# 🚀 GitHub Auto Push

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Windows-0078D6?style=for-the-badge\&logo=windows\&logoColor=white" alt="Windows">
  <img src="https://img.shields.io/badge/Language-VBScript-4B8BBE?style=for-the-badge" alt="VBScript">
  <img src="https://img.shields.io/badge/Git-Required-F05032?style=for-the-badge\&logo=git\&logoColor=white" alt="Git">
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="MIT License">
</p>

<p align="center"><b>A guided Windows popup utility to initialize, commit, sync, and push a local project folder to GitHub.</b></p>

## Features

* Popup-driven workflow using native Windows dialogs.
* Pre-filled, editable Git author name and email.
* Initializes Git, stages files, commits changes, configures the remote and branch.
* Detects an existing remote branch and attempts to merge its history.
* Optional force-push fallback after an explicit warning.
* Opens a visible terminal for Git Credential Manager or PAT authentication.
* Captures output for most background Git commands.

## Prerequisites

* Windows 10 or 11.
* Git for Windows installed and available in `PATH`.
* A GitHub repository where your account has write permission.

Install Git: https://git-scm.com/download/win

Verify installation in Command Prompt:

```cmd
git --version
```

## Quick Start

1. Keep `GitHubAutoPush.vbs` and `Run-AutoPush.bat` in the same folder.
2. Double-click `Run-AutoPush.bat`.
3. Enter the local project folder, GitHub repository URL, branch, commit message, and author details.
4. Review the confirmation dialog.
5. Complete authentication in the visible terminal.

You can also run the VBS directly:

```cmd
wscript.exe //nologo GitHubAutoPush.vbs
```

## Prompt defaults

|Prompt|Default|
|-|-|
|Branch|`main`|
|Commit message|`Updated project`|
|Git author name|`Git Username`|
|Git author email|`Git Email`|

## Authentication

GitHub does not accept your account password for HTTPS Git operations. Prefer Git Credential Manager browser sign-in. Alternatively, use a GitHub Personal Access Token (PAT) when Git prompts for a password. Never paste a token into the script or commit it to a repository.

## Important safety notes

* Review the files in your project before pushing. `git add -A` stages all changes, including deletions.
* Add secrets, `.env` files, private keys, and credentials to `.gitignore`.
* The merge uses `-X ours`, which prefers local content only for conflicting hunks; it does not mean every remote file is discarded.
* Force-push can overwrite remote history. The script uses `--force-with-lease` after asking for confirmation, but review remote changes first.
* Test on a disposable repository before using this utility on important projects.

## Troubleshooting

|Symptom|Suggested action|
|-|-|
|Git not found|Install Git for Windows and restart the terminal/session.|
|Authentication failed|Sign in with Git Credential Manager or use a PAT with suitable repository access.|
|Push rejected|Inspect the remote branch and local history before retrying.|
|No files to commit|Add at least one file to the project folder.|
|Merge conflict|Resolve it manually; do not force-push unless overwriting remote history is intended.|

## Repository structure

```text
.
├── GitHubAutoPush.vbs
├── Run-AutoPush.bat
├── README.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
├── LICENSE
├── .gitignore
└── .github/
    └── ISSUE\_TEMPLATE/
        ├── bug\_report.md
        └── feature\_request.md
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).

