{
  description = "MR26 Assignment 2: Python, uv, g2o and a compiler for LieTorch";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/b1b875982b17dabde9b4a37f3e229e74913e6db3";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems =
        function: nixpkgs.lib.genAttrs systems (system: function nixpkgs.legacyPackages.${system});

      g2oHeadless =
        pkgs:
        pkgs.g2o.overrideAttrs (old: {
          pname = "g2o-headless";
          nativeBuildInputs = [ pkgs.cmake ];
          buildInputs = [
            pkgs.eigen
            pkgs.suitesparse
            pkgs.blas
            pkgs.lapack
          ];
          cmakeFlags =
            builtins.filter (flag: !(pkgs.lib.hasPrefix "-DQGLVIEWER_INCLUDE_DIR" flag)) old.cmakeFlags
            ++ [ "-DG2O_USE_OPENGL=OFF" ];
          meta = old.meta // {
            broken = false;
          };
        });

      wheelLibraries =
        pkgs: with pkgs; [
          stdenv.cc.cc.lib
          zlib
          libGL
          libglvnd
          libusb1
          libidn2
          glib
          expat
          fontconfig
          freetype
          libx11
          libxext
          libxrender
          libxi
          libxrandr
          libxcursor
          libxinerama
          libxxf86vm
          libxkbcommon
          wayland
          systemd
        ];
    in
    {
      packages = forAllSystems (pkgs: {
        g2o = if pkgs.stdenv.hostPlatform.isDarwin then g2oHeadless pkgs else pkgs.g2o;
        g2o-headless = g2oHeadless pkgs;
      });

      devShells = forAllSystems (
        pkgs:
        let
          python = pkgs.python311;
        in
        {
          default = pkgs.mkShell {
            packages = [
              python
              pkgs.uv
              pkgs.git
              self.packages.${pkgs.stdenv.hostPlatform.system}.g2o
            ];
            env = {
              UV_PYTHON = "${python}/bin/python";
              UV_PYTHON_DOWNLOADS = "never";
              PYTHONPATH = "${pkgs.python311Packages.tkinter}/${python.sitePackages}";
              MAX_JOBS = "2";
            }
            // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
              LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath (wheelLibraries pkgs);
            };
            shellHook = ''
              uv sync --frozen
              source .venv/bin/activate
            '';
          };
        }
      );
    };
}
