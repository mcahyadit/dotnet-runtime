{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/default";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;} {
      imports = [
        inputs.treefmt-nix.flakeModule
      ];

      systems = import inputs.systems;
      perSystem = {
        system,
        pkgs,
        config,
        ...
      }: {
        _module.args = {
          pkgs = import inputs.nixpkgs {
            inherit system;
            overlays = [
              (self: super: {
                dotnet-sdk = with super.dotnetCorePackages;
                  combinePackages [
                    sdk_10_0
                  ];
              })
            ];
          };
        };
        devShells.default = pkgs.mkShellNoCC {
          inputsFrom = [config.treefmt.build.devShell];
          packages = with pkgs; [
            clang-tools
            cmake
            ninja

            dotnet-sdk
            roslyn-ls
            lemminx
            vscode-json-languageserver
            yaml-language-server

            prek
            nixd
            go-task

            devcontainer
          ];
        };
        treefmt = {
          programs = {
            clang-format.enable = true;
            statix.enable = true;
            alejandra.enable = true;
            prettier.enable = true;
            xmllint = {
              enable = true;
              includes = ["*.csproj" "*.props"];
            };
          };
        };
      };
    };
}
