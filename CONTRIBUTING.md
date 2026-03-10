# Contributing

## Scope

This repository contains a small standalone flake for packaging the official Microsoft Visual Studio Code release on NixOS.

Good contributions include:

- version update improvements
- packaging fixes
- dependency or runtime compatibility fixes
- documentation improvements
- reproducibility and build validation improvements

## Development workflow

1. Make your change.
1. Run the update script if your change updates VS Code:

```bash
./update-vscode.sh
```

1. Verify the package builds:

```bash
nix build .#vscode
```

1. Verify the resulting binary starts and reports a version:

```bash
./result/bin/code --version
```

## Pull requests

Please keep pull requests focused and minimal.

When opening a pull request, include:

- what changed
- why it changed
- how you verified it

If the change affects packaging behavior, include the relevant build output summary.

## Style guidelines

- keep changes small and easy to review
- prefer simple shell and Nix code over extra tooling
- do not introduce unrelated refactors in the same change
- update documentation when behavior changes

## Reporting issues

When reporting a problem, include:

- your NixOS or nixpkgs channel
- the failing command
- the error output
- whether the issue reproduces on a clean build

## License

By contributing to this repository, you agree that your contributions are provided under the repository license.
