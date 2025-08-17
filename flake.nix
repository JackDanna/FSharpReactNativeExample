{
  description = "An example of how to use FSharp with React Native";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-old.url = "github:NixOS/nixpkgs/c792c60b8a97daa7efe41a6e4954497ae410e0c1";
  };

  outputs = { self, nixpkgs, nixpkgs-old }:
  let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config = {
        allowUnfreePredicate = pkg: builtins.elem (pkgs.lib.getName pkg) [
          "vscode-with-extensions"
          "vscode"
          "vscode-extension-mhutchie-git-graph"
          "vscode-extension-github-copilot"
          "vscode-extension-github-copilot-chat"
        ];
      };
    };
    oldPkgs = import nixpkgs-old {
      inherit system;
    };
    commands = import ./commands.nix { inherit pkgs;};
  in
  {
    packages.${system} = {
      default = commands.bin.code-editor;
    };


    devShells.${system}.default = pkgs.mkShell {
        name = "FSharpReactNativeExampleShell";
        buildInputs = with pkgs; [
          commands
          dotnet-sdk_8
          nodejs_20
          gnome-terminal
          bashInteractive
          (vscode-with-extensions.override  {
            vscode = pkgs.vscode;
            vscodeExtensions = with pkgs.vscode-extensions; [
              jnoortheen.nix-ide
              mhutchie.git-graph
              ionide.ionide-fsharp
              oldPkgs.vscode-extensions.ms-dotnettools.csharp # We need to make sure we use version 2.39.32 since there is a bug otherise: https://github.com/ionide/ionide-vscode-fsharp/issues/2039
              bradlc.vscode-tailwindcss
              #vscodevim.vim

              yzhang.markdown-all-in-one
              streetsidesoftware.code-spell-checker
              vscode-extensions.eamodio.gitlens
            ] ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [

              {
                name = "copilot";
                publisher = "github";
                version = "1.356.1733";
                sha256 = "sha256-xbSpEEZF5vMKvkM61k03INVVTJc5/ZRcIIz49c8OSx4=";
              }

              {
                name = "copilot-chat";
                publisher = "github";
                version = "0.30.1";
                sha256 = "sha256-itANvwMSzFBPnU4B6erEXO/x3SNlqHygXlTE6jLc+0U=";
              }

              {
                name = "vscode-dotnet-runtime";
                publisher = "ms-dotnettools";
                version = "2.0.5";
                sha256 = "sha256-acP3NULTNNyPw5052ZX1L+ymqn9+t4ydoCns29Ta1MU=";
              }

              {
                name = "vscode-office";
                publisher = "cweijan";
                version = "3.2.5";
                sha256 = "sha256-TsPlzIf/ieUW/13NQ0strDQTVFvwtrO48fJSUbMu1Bc=";
              }
              {
                name = "vscode-edit-csv";
                publisher = "janisdd";
                version = "0.8.2";
                sha256 = "sha256-DbAGQnizAzvpITtPwG4BHflUwBUrmOWCO7hRDOr/YWQ=";
              }
            ];
          })

          (pkgs.writeShellScriptBin "iDontKnow" ''
            ${pkgs.figlet}/bin/figlet "IDontKnow"
          '')
        ];

        shellHook = ''
          ${commands.set.welcome}
          ${commands.set.change-shell-prompt}
        '';
      };
  };

}