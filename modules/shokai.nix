{ inputs, ... }: {
  flake.nixosModules.shokai = { ... }: {
    imports = [ inputs.shokai.nixosModules.default ];
    programs.shokai.enable = true;
    # No display here: only the command line and the MCP server, which build
    # much faster and pull in no graphics libraries
    programs.shokai.gui = false;
  };
}
