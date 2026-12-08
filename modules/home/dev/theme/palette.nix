# Noir palette from atraxsrc/cosmic-noir-theme (MIT), as plain data for
# modules that build theme files in Nix (starship, zsh, Noctalia). Static theme
# files under ../assets carry the same hex values.
#
# `red` is a local addition: upstream has no red and gives errors the orange
# accent. See docs/adr/0013-noir-theme.md.
{
  bg = "#171717"; # charcoal: window background
  soot = "#222222"; # containers
  slate = "#2A2A2A"; # raised containers, hover
  fg = "#CCD0CF"; # fog: text
  orange = "#F25623"; # accent
  ember = "#F56E0F"; # warning
  amber = "#F0913A";
  sage = "#88A57D"; # success
  khaki = "#AEAB94";
  greysage = "#959C95"; # directories
  pale = "#A6ADA6"; # paths, docs
  muted = "#7D837D"; # secondary text
  dim = "#686C69"; # comments
  lines = "#525252"; # borders, inactive
  black = "#101010";
  red = "#CC6B63"; # errors (local addition, 5:1 on bg)
}
