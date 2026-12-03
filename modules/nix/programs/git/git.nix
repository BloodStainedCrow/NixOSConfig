{
  lib,
  config,
  ...
}:
{
  flake.modules.homeManager.git = {
    imports = [
      ({ config, pkgs, ... }: {
        programs.git = {
          enable = true;
          lfs.enable = true;
          settings = {
            # Since the git config is read only, it is otherwise impossible to add a directory to be safe.
            # I consider this fine, since if I clone a repo I expect to want to build/run it anyway
            safe.directory = "*";

            # Sign all commits using ssh key
            commit.gpgsign = true;
            gpg.format = "ssh";
            user.signingkey = "~/.ssh/id_ed25519.pub";
            gpg.ssh.allowedSignersFile = "${pkgs.writeText "allowed-signers" ''
              tim@aschhoff.de ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAID3jBccnyu9qNn8B9iDTUSCIedKUA5J/HJDOhoUMMRgM
            ''}";

            user = {
              name = config.git.name;
              email = config.git.email;
            };

            rerere.enabled = true;
          };

          hooks = {
            pre-push = pkgs.writeShellScript "pre-push" ''
              # Source - https://stackoverflow.com/a/75864276
              # Posted by cubuspl42, modified by community. See post 'Timeline' for change history
              # Retrieved 2026-12-03, License - CC BY-SA 4.0

              while read local_ref local_sha remote_ref remote_sha
              do
                for commit in $(git rev-list --reverse $remote_sha..$local_sha)
                do
                  if ! git verify-commit $commit >/dev/null 2>&1
                  then
                    echo "ERROR: Unsigned commit detected!"
                    exit 1
                  fi
                done
              done
            '';
          };
        };

        # TODO: gpg-agent
        programs.gpg = {
          enable = true;
          mutableKeys = false;
          mutableTrust = false;
        };
      })
    ];

    options = {
      git.name = lib.mkOption {
        type = lib.types.str;
        default = "Tim Aschhoff";
      };
      git.email = lib.mkOption {
        type = lib.types.str;
        default = "tim@aschhoff.de";
      };
    };
  };
}
