{ pkgs ? import <nixpkgs> {}
, prefix ? "fcs"
}:
let

  commands = pkgs.lib.fix (self: pkgs.lib.mapAttrs pkgs.writeShellScript
  {
    lolcat = ''${pkgs.lib.getExe pkgs.lolcat} "$@"'';

    repoDir = ''${pkgs.lib.getExe pkgs.git} rev-parse --show-toplevel'';

    welcome = ''
      ${pkgs.figlet}/bin/figlet "Welcome to the Fogent Roleplay Character Sheet Shell" | ${self.lolcat}
      echo 'press ${prefix}-<TAB><TAB> to see all the commands'

    '';
    change-shell-prompt = ''
      export PS1+="${prefix}> "
    '';

    git = ''${pkgs.lib.getExe pkgs.git} "$@"'';

    submodules-get-all = ''
        ${self.git} submodule update --init --recursive
    '';

    dotnet = ''${pkgs.lib.getExe pkgs.dotnet-sdk_8} "$@"'';

    tools-restore = ''
       ${self.dotnet} tool restore
    '';

    run = ''
      ${self.dotnet} run "$@"
    '';

    run-tests = ''
        ${self.run} -- RunTests
    '';

    run-first-time = ''
        ${self.submodules-get-all} && \
        ${self.tools-restore} && \
        ${self.run}
    '';
    remove-db = ''
        rm $(${self.repoDir})/src/Server/fogentData.db
    '';
    run-remove = '' ${self.remove-db} && ${self.run} '';

    run-frontend-debug = ''
        cd $(${self.repoDir})/src/Client/
        ${self.dotnet} fable watch -o output -s --run npx vite
    '';

    code-editor = ''
      nix develop -c -- code .
    '';

    default = self.run-frontend-debug;

  });
in pkgs.symlinkJoin rec {
  name = prefix;
  passthru.set = commands;
  passthru.bin = pkgs.lib.mapAttrs (name: command: pkgs.runCommand "${prefix}-${name}" {} ''
    mkdir -p $out/bin
    ln -sf ${command} $out/bin/${
        if name == "default" then prefix else prefix+"-"+name
    }
  '') commands;
  paths = pkgs.lib.attrValues passthru.bin;
}