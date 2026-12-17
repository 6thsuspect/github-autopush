# Contributing to GitHub Auto Push

Thanks for your interest in improving this project!

## Reporting bugs
Open an issue using the Bug Report template. Include your Windows version, `git --version` output, exact error text, and reproduction steps.

## Suggesting features
Open an issue using the Feature Request template and describe the workflow problem.

## Pull requests
1. Fork the repository.
2. Create a feature branch: `git checkout -b feature/your-feature-name`.
3. Keep changes focused and test on Windows with Git for Windows.
4. Update `CHANGELOG.md` when behavior changes.
5. Open a pull request.

## Code guidelines
- Keep VBScript compatible with Windows Script Host.
- Never hardcode credentials or tokens.
- Validate user input before passing it to Git commands.
