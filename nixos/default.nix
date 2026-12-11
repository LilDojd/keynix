{ zappFor }:
{ pkgs, ... }:
{
  services.udev.packages = [ (zappFor pkgs) ];
}
