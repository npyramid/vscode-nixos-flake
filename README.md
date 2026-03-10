# VS Code NixOS Flake

A small package-only flake for the official Microsoft Visual Studio Code build on `x86_64-linux`.

## Why this exists

If you use the official VS Code binary on NixOS, you sometimes have to wait until upstream Nixpkgs packaging catches up to a newer release.

This flake exists to remove that wait:

- package the official VS Code release independently of the main NixOS package set
- keep update logic simple and local to this repository
- let you pin or update VS Code on your own schedule

## What the flake provides

- `packages.x86_64-linux.vscode` for the VS Code package
- `packages.x86_64-linux.default` as the default package
- `overlays.default` for adding `vscode` to `pkgs`

## Installation example

### 1. Clone this repository locally

```bash
git clone <your-fork-or-local-copy> ~/src/vscode-nixos-flake
```

### 2. Add it to your main flake as a local input

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    vscode = {
      url = "path:/home/your-user/src/vscode-nixos-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

### 3. Add the package to your configuration

For NixOS:

```nix
{
  environment.systemPackages = [
    inputs.vscode.packages.x86_64-linux.vscode
  ];
}
```

For Home Manager:

```nix
{
  home.packages = [
    inputs.vscode.packages.x86_64-linux.vscode
  ];
}
```

If you prefer overlays instead of referencing the package directly:

```nix
{
  nixpkgs.overlays = [ inputs.vscode.overlays.default ];

  environment.systemPackages = with pkgs; [
    vscode
  ];
}
```

## Updating

The repository includes a simple update script that:

- fetches the latest stable Linux x64 release from the official VS Code update API
- recalculates the source hash
- updates `flake.nix`
- verifies that the package still builds

Run:

```bash
./update-vscode.sh
```

Requirements:

- `curl`
- `jq`
- `nix-prefetch-url`
- `nix`

## Local development

Build the package:

```bash
nix build .#vscode
```

Check the built version:

```bash
./result/bin/code --version
```

## Repository contents

```text
.
├── flake.nix
├── flake.lock
├── update-vscode.sh
├── README.md
├── CONTRIBUTING.md
├── CODE_OF_CONDUCT.md
├── SECURITY.md
└── LICENSE
```

## License

The packaging code and repository contents are licensed under the MIT License. See [LICENSE](LICENSE).

The packaged Visual Studio Code binary is distributed under Microsoft's own license terms.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for contribution and testing guidance.
