{ inputs, ... }: {
  flake.modules.nixos.vscode =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      cfg = config.rsnxmcst.vscode;

      vscodeWrapper = pkgs.symlinkJoin {
        name = "vscode-wrapped";
        paths = [ pkgs.vscode ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/code \
            --run 'export LD_LIBRARY_PATH="/run/current-system/sw/share/nix-ld/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"'
        '';
      };

      vscode = vscodeWrapper // {
        inherit (pkgs.vscode) executableName longName;
      };
    in
    {
      options.rsnxmcst.vscode = {
        enable = inputs.self.lib.enableOpt;
      };

      config = lib.mkIf cfg.enable {
        programs.vscode = {
          enable = true;
          package = vscode;

          extensions = with pkgs.vscode-extensions; [
            ms-azuretools.vscode-containers
            pkief.material-product-icons
            pkief.material-icon-theme
            tamasfe.even-better-toml
            rust-lang.rust-analyzer
            usernamehw.errorlens
            ms-vscode.hexeditor
            github.copilot-chat
            vadimcn.vscode-lldb
            jnoortheen.nix-ide
            mhutchie.git-graph
            redhat.vscode-yaml
            redhat.vscode-xml
            mkhl.direnv
          ];
        };

        home-manager.sharedModules = [
          ({ config, ... }: {
            rsnxmcst.impermanence.directories = [
              "/.copilot"
              "/.vscode-shared"
              "${config.xdg.configHome}/Code"
            ];
          })
        ];
      };
    };
}
