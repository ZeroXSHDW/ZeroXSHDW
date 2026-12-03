# Contributing

Thanks for contributing to ZeroDevLLC.

## Guidelines
- Keep changes local-first: no cloud dependencies, no telemetry.
- Match the cyber-deck theme (dark bg, neon green/cyan accents, monospace).
- Add tests where applicable.
- Run the project's CI before submitting.
- Lint shell scripts with `shellcheck --severity=style *.sh` when available.
- Validate README compliance: `./validate-readme.sh`

## Pull requests
- Use the PR template.
- Keep PRs focused and small.
- Reference related issues.

## Local development
- Run `./validate-readme.sh` to verify cyber-deck theme compliance
- The GitHub Actions CI runs `validate-readme.sh` (README presence, theme colors, required principles, and markdown links), lints shell scripts with shellcheck, and runs the test suite
- Ensure `.gitignore` follows the local-first pattern (ignores `.env` and `.env.*` except `.env.example`)

ZeroDevLLC · cyber-deck · local-first · no cloud · no telemetry
