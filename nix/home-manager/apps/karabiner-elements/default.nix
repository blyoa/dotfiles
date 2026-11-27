{ config, params, ... }:
{
  xdg.configFile."karabiner" = {
    source = config.lib.file.mkOutOfStoreSymlink "${params.appsAbsPath}/karabiner-elements/config";
  };
}
