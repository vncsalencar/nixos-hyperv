{
  description = "NixOS configuration (dendritic pattern)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:mightyiam/import-tree";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    claude-code-nix = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    codex-cli-nix = {
      url = "github:sadjow/codex-cli-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    shokai = {
      url = "git+ssh://git@github.com/vncsalencar/shokai";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Prebuilt release binaries; the channel URL serves its newest release.
    # Fetching it needs the token in /etc/nix/rex.netrc (modules/rex.nix).
    # Follows our nixpkgs: the login server dlopens the system's PAM modules,
    # which fail to load into a binary linked against an older glibc.
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      imports = [ (inputs.import-tree ./modules) ];
    };
}
