{
  config,
  params,
  ...
}:
{
  xdg.configFile."latexmk/latexmkrc" = {
    source = config.lib.file.mkOutOfStoreSymlink "${params.appsAbsPath}/latexmk/.latexmkrc";
  };
}
