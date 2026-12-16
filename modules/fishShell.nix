{ pkgs, ... }:
{
  programs.fish.enable = true;
  documentation.man.cache.enable = false;

  users.users."botserver".shell = pkgs.fish;
  users.users.root.shell = pkgs.fish;
}
