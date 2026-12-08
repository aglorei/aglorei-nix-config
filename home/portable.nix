# The user comes from the environment (hence --impure) so machines that aren't
# mine never put a username in this public repo; docs/adr/0015-portable-home-configuration.md
{
  config,
  outputs,
  ...
}: let
  # Empty under pure evaluation (CI, `nix flake check`); the placeholders only
  # keep evaluation working there and are never activated
  envOr = name: fallback: let
    value = builtins.getEnv name;
  in
    if value == ""
    then fallback
    else value;
in {
  imports = [outputs.homeModules.dev];

  home.username = envOr "USER" "portable";
  home.homeDirectory = envOr "HOME" "/Users/portable";
  # Shared by every machine using this configuration, and matches the first
  # one's existing deployment; never change
  home.stateVersion = "25.05";

  # Identity and signing stay on the machine, out of this public repo
  programs.git.includes = [{path = "${config.xdg.configHome}/git/config.local";}];
}
