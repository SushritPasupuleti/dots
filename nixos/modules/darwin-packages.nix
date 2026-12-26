# Extra packages installed only on macOS hosts (on top of shared-packages.nix).
{ pkgs }:
with pkgs; [
  air
  macpm
  borgbackup
  dockerfile-language-server
  beamPackages.elixir
  elixir-ls
  evans
  glab
  kafkactl
  mongosh
  fastfetch
  nerd-fonts.jetbrains-mono
  nixpkgs-fmt
  nodejs_24
  eslint
  tailwindcss
  pgadmin4
  pgcli
  pipx
  putty
  python311
  python311Packages.pip
  snyk
  yq
  zig
  # herdr
  # pi-coding-agent
  github-copilot-cli
  # opencode
]
