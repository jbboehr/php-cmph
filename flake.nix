# Copyright (c) anno Domini nostri Jesu Christi MMXXV John Boehr & contributors
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
{
  description = "php-cmph";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05";
    systems.url = "github:nix-systems/default-linux";
    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };
    gitignore = {
      url = "github:hercules-ci/gitignore.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pre-commit-hooks = {
      url = "github:cachix/pre-commit-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
      #inputs.nixpkgs-stable.follows = "nixpkgs";
      inputs.gitignore.follows = "gitignore";
    };
    nix-github-actions = {
      url = "github:nix-community/nix-github-actions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      systems,
      flake-utils,
      gitignore,
      pre-commit-hooks,
      nix-github-actions,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        lib = pkgs.lib;
        libcmph = pkgs.callPackage ./nix/cmph.nix { };

        src' = gitignore.lib.gitignoreSource ./.;

        src = pkgs.lib.cleanSourceWith {
          name = "php-cmph-source";
          src = src';
          filter = gitignore.lib.gitignoreFilterWith {
            basePath = ./.;
            extraRules = ''
              .clang-format
              composer.json
              composer.lock
              .editorconfig
              .envrc
              .gitattributes
              .github
              .gitignore
              *.md
              *.nix
              flake.*
            '';
          };
        };

        makePackage =
          {
            stdenv ? pkgs.stdenv,
            php ? pkgs.php,
            debugSupport ? false,
            coverageSupport ? false,
          }:
          pkgs.callPackage ./nix/derivation.nix {
            inherit src;
            inherit stdenv php;
            inherit debugSupport coverageSupport;
            inherit libcmph;
            buildPecl = pkgs.callPackage (nixpkgs + "/pkgs/build-support/php/build-pecl.nix") {
              inherit php stdenv;
            };
          };

        makeCheck =
          package:
          package.override {
            checkSupport = true;
            WerrorSupport = true;
          };

        pre-commit-check = pre-commit-hooks.lib.${system}.run {
          src = src';
          hooks = {
            actionlint.enable = true;
            #alejandra.enable = true;
            #alejandra.excludes = [ "\/vendor\/" ];
            # I hate formatters
            #clang-format.enable = true;
            #clang-format.types_or = ["c" "c++"];
            #clang-format.files = "\\.(c|h)$";
            markdownlint.enable = true;
            markdownlint.excludes = [ "LICENSE\.md" ];
            markdownlint.settings.configuration = {
              MD013 = {
                line_length = 1488;
                # this doesn't seem to work
                table = false;
              };
            };
            shellcheck.enable = true;
          };
        };

        makeDevShell =
          package:
          (pkgs.mkShell.override {
            stdenv = package.stdenv;
          })
            {
              inputsFrom = [ package ];
              buildInputs = with pkgs; [
                actionlint
                autoconf-archive
                clang-tools
                lcov
                linuxPackages_latest.perf
                meld
                gdb
                package.php.packages.composer
                valgrind
              ];
              shellHook = ''
                ${pre-commit-check.shellHook}
                mkdir -p .direnv/include
                unlink .direnv/include/php
                ln -sf ${package.php.unwrapped.dev}/include/php/ .direnv/include/php
                export REPORT_EXIT_STATUS=1
                export NO_INTERACTION=1
                export PATH="$PWD/vendor/bin:$PATH"
                # opcache isn't getting loaded for tests because tests are run with '-n' and nixos doesn't compile
                # in opcache and relies on mkWrapper to load extensions
                export TEST_PHP_ARGS='-c ${package.php.phpIni}'
                # php.unwrapped from the buildDeps is overwriting php
                export PATH="${package.php}/bin:./vendor/bin:$PATH"
                export PHP_UNWRAPPED=${package.php.unwrapped}/bin/php
              '';
            };

        matrix = with pkgs; {
          php = {
            inherit
              php81
              php82
              php83
              php84
              ;
          };
          stdenv = {
            gcc = stdenv;
            clang = clangStdenv;
            musl = pkgsMusl.stdenv;
          };
        };

        # @see https://github.com/NixOS/nixpkgs/pull/110787
        buildConfs =
          (lib.cartesianProduct {
            php = [
              "php81"
              "php82"
              "php83"
              "php84"
            ];
            stdenv = [
              "gcc"
              "clang"
              # totally broken
              # "musl"
            ];
            coverageSupport = [ false ];
          })
          ++ [
            {
              php = "php81";
              stdenv = "gcc";
              debugSupport = true;
            }
          ]
          ++ (lib.cartesianProduct {
            php = [
              "php81"
              "php82"
              "php83"
              "php84"
            ];
            stdenv = [ "gcc" ];
            debugSupport = [
              false
              true
            ];
            coverageSupport = [ true ];
          });

        buildFn =
          {
            php,
            stdenv,
            debugSupport ? false,
            coverageSupport ? false,
          }:
          lib.nameValuePair
            (lib.concatStringsSep "-" (
              lib.filter (v: v != "") [
                "${php}"
                "${stdenv}"
                #(if stdenv == "gcc" then "" else "${stdenv}")
                (if debugSupport then "debug" else "")
                (if coverageSupport then "coverage" else "")
              ]
            ))
            (makePackage {
              php = matrix.php.${php}.buildEnv {
                extensions =
                  {
                    enabled,
                    all,
                  }:
                  enabled
                  ++ [
                    all.ast
                    all.opcache
                  ];
              };
              stdenv = matrix.stdenv.${stdenv};
              inherit debugSupport coverageSupport;
            });

        packages' = builtins.listToAttrs (builtins.map buildFn buildConfs);
        packages = packages' // {
          # php81 = packages.php81-gcc;
          # php82 = packages.php82-gcc;
          # php83 = packages.php83-gcc;
          # php84 = packages.php84-gcc;
          default = packages.php81-gcc;
          inherit libcmph;
        };
      in
      {
        inherit packages;

        devShells = builtins.mapAttrs (name: package: makeDevShell package) packages;

        checks = {
          inherit pre-commit-check;
        }
        // (builtins.mapAttrs (name: package: makeCheck package) packages);

        formatter = pkgs.nixfmt-tree;
      }
    )
    // {
      # prolly gonna break at some point
      githubActions.matrix.include =
        let
          cleanFn =
            v:
            v
            // {
              name = builtins.replaceStrings [ "githubActions." "checks." "x86_64-linux." ] [ "" "" "" ] v.attr;
            };
        in
        builtins.map cleanFn
          (nix-github-actions.lib.mkGithubMatrix {
            attrPrefix = "checks";
            checks = nixpkgs.lib.getAttrs [ "x86_64-linux" ] self.checks;
          }).matrix.include;
    };
}
