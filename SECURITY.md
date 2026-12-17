# Security Policy

## Supported versions

| Version | Supported |
|---|---|
| 2.x | Yes |
| 1.x | No |

## Reporting a vulnerability
Do not open a public issue for a security vulnerability. Contact the maintainer privately with reproduction steps.

## Credential handling
- The script does not intentionally store GitHub passwords or tokens.
- Authentication is delegated to Git Credential Manager or an interactive PAT prompt.
- Never commit `.env` files, tokens, private keys, or credentials.
- Review staged files before pushing.
