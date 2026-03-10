{
  description = "VS Code (official) package flake";

  inputs = { nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable"; };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      vscodeSrc = {
        version = "1.111.0";
        url =
          "https://vscode.download.prss.microsoft.com/dbazure/download/stable/ce099c1ed25d9eb3076c11e4a280f3eb52b4fbeb/code-stable-x64-1772846543.tar.gz";
        sha256 = "02mwa0yagmqm46fvjk26152d4zvaijk81jcykgbsaz1fz76i9kfy";
      };

      vscode = pkgs.vscode.overrideAttrs (_old: {
        version = vscodeSrc.version;
        src = pkgs.fetchurl {
          url = vscodeSrc.url;
          sha256 = vscodeSrc.sha256;
        };
        buildInputs = (_old.buildInputs or [ ])
          ++ [ pkgs.curl pkgs.openssl pkgs.libsoup_3 pkgs.webkitgtk_4_1 ];
      });
    in {
      packages.${system} = {
        default = vscode;
        vscode = vscode;
      };

      overlays.default = final: prev: { vscode = vscode; };
    };
}
