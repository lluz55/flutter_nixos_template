{
  description = "Template Fullstack (Flutter + Go + Postgres) com Ambiente Android Corrigido";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
            android_sdk.accept_license = true;
          };
        };

        # --- Configurações de Versão e Pacotes ---
        backendSrc = ./backend;
        frontendSrc = ./frontend;
        javaPackage = pkgs.jdk17;
        
        # Versões específicas para manter compatibilidade com o segundo template
        ndkVersion = "27.0.12077973";
        cmakeVersion = "3.22.1";

        # --- CONFIGURAÇÃO DO ANDROID SDK ---
        androidComposition = pkgs.androidenv.composeAndroidPackages {
          cmdLineToolsVersion = "11.0";
          platformToolsVersion = "35.0.2";
          buildToolsVersions = [ "35.0.0" "34.0.0" "30.0.3" ];
          platformVersions = [ "35" "34" "33" ];
          abiVersions = [ "arm64-v8a" "x86_64" ];
          includeNDK = true;
          ndkVersions = [ ndkVersion ];
          includeCmake = true;
          cmakeVersions = [ cmakeVersion ];
          includeEmulator = false; # Mude para true se precisar de emulador local
          extraLicenses = [
            "android-googletv-license"
            "android-sdk-arm-dbt-license"
            "android-sdk-license"
            "android-sdk-preview-license"
            "google-gdk-license"
            "intel-android-extra-license"
            "intel-android-sysimage-license"
            "mips-android-sysimage-license"
          ];
        };

        androidSdk = androidComposition.androidsdk;

        # Patch para o Flutter encontrar o cmdline-tools (espera a pasta 'latest')
        androidSdkPatched = pkgs.symlinkJoin {
          name = "android-sdk-patched";
          paths = [ androidSdk ];
          postBuild = ''
            if [ -d "$out/libexec/android-sdk/cmdline-tools/11.0" ]; then
              ln -s "$out/libexec/android-sdk/cmdline-tools/11.0" \
                    "$out/libexec/android-sdk/cmdline-tools/latest"
            fi
          '';
        };

        androidSdkPath = "${androidSdkPatched}/libexec/android-sdk";
        androidNdkPath = "${androidSdkPath}/ndk/${ndkVersion}";
        androidCmakePath = "${androidSdkPath}/cmake/${cmakeVersion}";

        # --- Pacotes (Back/Front) ---
        server = pkgs.buildGoModule {
          pname = "server";
          version = "0.1.0";
          src = backendSrc;
          vendorHash = null; 
        };

        # --- Scripts de Utilidade ---
        runDbScript = pkgs.writeShellScriptBin "run-db" ''
          export PGDATA=$PWD/.nix-pgdata
          export PGSOCKET=$PWD/.nix-pgsocket
          mkdir -p $PGSOCKET
          if [ ! -d "$PGDATA" ]; then
            ${pkgs.postgresql}/bin/initdb -D $PGDATA --no-locale --encoding=UTF8
          fi
          ${pkgs.postgresql}/bin/postgres -D $PGDATA -k $PGSOCKET
        '';

        buildAndroidScript = pkgs.writeShellScriptBin "build-android" ''
          export ANDROID_HOME="${androidSdkPath}"
          export JAVA_HOME="${javaPackage}"
          export PATH="${pkgs.flutter}/bin:$PATH:$ANDROID_HOME/platform-tools"
          cd frontend
          flutter build apk --release
        '';

      in {
        devShells.default = pkgs.mkShell {
          name = "fullstack-dev-shell";

          buildInputs = with pkgs; [
            # Backend
            go gopls postgresql
            # Android/Flutter
            flutter javaPackage androidSdkPatched chromium
            # Linux Build Deps
            cmake ninja pkg-config gtk3 pcre2 libepoxy xorg.libX11
            # Utils
            jq git curl
          ];

          shellHook = ''
            echo "🛠️ Ambiente Fullstack Carregado!"
            
            # Variáveis Android
            export ANDROID_HOME="${androidSdkPath}"
            export ANDROID_SDK_ROOT="$ANDROID_HOME"
            export ANDROID_NDK_HOME="${androidNdkPath}"
            export ANDROID_NDK_ROOT="$ANDROID_NDK_HOME"
            export ANDROID_CMAKE_HOME="${androidCmakePath}"
            export JAVA_HOME="${javaPackage}"
            
            # PATH
            export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"

            # Suporte para binários Android no NixOS (NIX_LD)
            export NIX_LD="${pkgs.stdenv.cc.bintools.dynamicLinker}"
            export NIX_LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath [ pkgs.stdenv.cc.cc pkgs.zlib pkgs.openssl pkgs.ncurses5 ]}"

            # Configurações de Build
            export CHROME_EXECUTABLE="${pkgs.chromium}/bin/chromium"
            export GRADLE_OPTS="-Dorg.gradle.project.android.aapt2FromMavenOverride=${androidSdkPath}/build-tools/35.0.0/aapt2"

            # Atualização automática do local.properties do Flutter
            LOCAL_PROPERTIES="frontend/android/local.properties"
            if [ -d "frontend/android" ]; then
              cat > "$LOCAL_PROPERTIES" <<EOF
sdk.dir=$ANDROID_HOME
ndk.dir=$ANDROID_NDK_HOME
cmake.dir=$ANDROID_CMAKE_HOME
EOF
              echo "✅ local.properties atualizado."
            fi

            flutter --version | head -n 1
          '';
        };

        packages = {
          inherit server;
          default = server;
          build_android = buildAndroidScript;
        };

        apps = {
          db = flake-utils.lib.mkApp { drv = runDbScript; };
          build_android = flake-utils.lib.mkApp { drv = buildAndroidScript; };
        };
      }
    );
}
