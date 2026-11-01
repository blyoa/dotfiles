{
  pkgs,
  inputs,
  params,
  ...
}@args:
{

  imports = [
    ../../common
    ../../../fonts
    ../../../apps/karabiner-elements

    ./disable-default-hotkeys.nix
  ];

  home.username = "${params.userName}";
  home.homeDirectory = "/Users/${params.userName}";
  home.stateVersion = "24.11";

  targets.darwin = {
    defaults = {
      NSGlobalDomain = {
        InitialKeyRepeat = 12;
        KeyRepeat = 1;
        NSAutomaticPeriodSubstitutionEnabled = false;
      };

      "com.apple.dock" = {
        autohide = true;
        mru-spaces = false;
        show-recents = false;
        tilesize = 16;

        wvous-bl-corner = 2;
        wvous-br-corner = 14;
      };

      "com.apple.desktopservices" = {
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores = true;
      };

      "com.apple.finder" = {
        AppleShowAllExtensions = true;
        ShowPathBar = true;
      };
    };
  };

  home.packages =
    (with pkgs; [
      darwin.trash
    ])
    ++ params.additionalPackages;

  services = {
    syncthing = {
      enable = true;
      overrideDevices = false;
      overrideFolders = false;
      settings = {
        urAccepted = -1;
      };
    };
  };
}
