{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.ggscanner;
  ggscanner = pkgs.callPackage ../pkgs/ggscanner/package.nix { };
in

{
  options.programs.ggscanner = {
    enable = lib.mkEnableOption "ggscanner";

    package = lib.mkOption {
      type = lib.types.package;
      default = ggscanner;
      defaultText = lib.literalExpression "ggscanner";
      description = "The ggscanner package to use.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    security.wrappers.GGScanner = {
      owner = "root";
      group = "root";
      capabilities = "cap_net_raw+ep";
      source = "${lib.getExe cfg.package}";
    };
  };
}
