{
  description = "Nix Development Flake for your package";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/master";
  inputs.flake-utils.url = "github:numtide/flake-utils";

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      ...
    }:

    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        # Override Python packages to disable tests for umap-learn and pynndescent
        python = pkgs.python3.override {
          packageOverrides = self: super: {
            umap-learn = super.umap-learn.overridePythonAttrs (_: {
              doCheck = false;
              doInstallCheck = false;
              pytestCheckPhase = "true";
            });

            pynndescent = super.pynndescent.overridePythonAttrs (_: {
              doCheck = false;
              doInstallCheck = false;
              pytestCheckPhase = "true";
            });
          };
        };

        pythonPackages = python.pkgs;

        pythonEnv = python.withPackages (
          ps: with ps; [
            pkgs.poetry
            setuptools
            wheel
            venvShellHook
            ipykernel
            pandas
            jupyterlab-vim
            jupyterlab
            numba
            scikit-learn
            jupyterlab-lsp
            matplotlib
            jsonpickle
            python-lsp-server
            umap-learn
          ]
        );

      in
      {
        devShells.default = pkgs.mkShell {
          name = "your_package";
          nativeBuildInputs = [ pkgs.bashInteractive ];
          buildInputs = [ pythonEnv ];
          venvDir = ".venv";
          src = null;
          postVenv = ''
            unset SOURCE_DATE_EPOCH
          '';
          postShellHook = ''
            unset SOURCE_DATE_EPOCH
            unset LD_PRELOAD

            PYTHONPATH=$PWD/$venvDir/${python.sitePackages}:$PYTHONPATH
          '';
        };
      }
    );
}
