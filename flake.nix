{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    zig-overlay.url = "github:mitchellh/zig-overlay";
  };
  outputs = {
    self,
    nixpkgs,
    flake-utils,
    zig-overlay,
  }:
    flake-utils.lib.eachSystem ["x86_64-linux"] (system: let
      # Refer to https://github.com/mitchellh/zig-overlay if you want to use a specific version of Zig
      zigPackage = zig-overlay.packages.${system}."0.14.0";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      formatter = pkgs.nixpkgs-fmt;
      devShells.default = pkgs.mkShell {
        name = "dukezigem";
        packages = with pkgs; [
          raylib
        ];
        nativeBuildInputs = [
          zigPackage
        ];
        buildInputs = with pkgs; [
          # Wayland support
          wayland
          wayland-protocols
          libxkbcommon
          # EGL/OpenGL support
          libGL
          mesa
          # X11 fallback support
          xorg.libX11
          xorg.libXrandr
          xorg.libXinerama
          xorg.libXcursor
          xorg.libXi
        ];
        LD_LIBRARY_PATH = "${pkgs.lib.makeLibraryPath (with pkgs; [
          wayland
          libxkbcommon
          libGL
          mesa
          xorg.libX11
          xorg.libXrandr
          xorg.libXinerama
          xorg.libXcursor
          xorg.libXi
        ])}";
      };
      packages.default = pkgs.stdenv.mkDerivation {
        name = "dukezigem";
        src = ./.;

        XDG_CACHE_HOME = "${placeholder "out"}";

        nativeBuildInputs = [zigPackage];
        buildInputs = with pkgs; [
          raylib
          # Wayland support
          wayland
          wayland-protocols
          libxkbcommon
          # EGL/OpenGL support
          libGL
          mesa
          # X11 fallback support
          xorg.libX11
          xorg.libXrandr
          xorg.libXinerama
          xorg.libXcursor
          xorg.libXi
        ];
        
        buildPhase = ''
          ${zigPackage}/bin/zig build
        '';

        installPhase = ''
          ${zigPackage}/bin/zig build install --prefix $out
          rm -rf $out/zig # remove cache
        '';
      };
    });
}
