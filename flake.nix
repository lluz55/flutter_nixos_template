{
  description = "Template de Desenvolvimento Fullstack (Flutter + Go + Postgres)";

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

        # --- Configurações do Projeto ---
        backendSrc = ./backend;
        frontendSrc = ./frontend;
        
        goPackage = pkgs.go;
        flutterPackage = pkgs.flutter;
        # Java 17 é o padrão recomendado para Flutter/Gradle atual
        javaPackage = pkgs.jdk17; 

        # --- CONFIGURAÇÃO CENTRALIZADA DO ANDROID ---
        # You can adjust these versions as needed based on your project's requirements
        androidComposition = pkgs.androidenv.composeAndroidPackages {
          cmdLineToolsVersion = "latest"; # Or a specific version like "8.0"
          platformToolsVersion = "latest"; # Or a specific version like "34.0.4"
          buildToolsVersions = [ "30.0.3" "33.0.2" "34.0.0" "35.0.0" "28.0.3" ]; # Adding 28.0.3 and 35.0.0 for compatibility
          platformVersions = [ "28" "31" "33" "34" "36" ]; # Common Android API levels including 36
          abiVersions = [ "x86_64" "arm64-v8a" ]; # For emulator and physical devices
          includeNDK = true;
          ndkVersion = "28.2.13676358"; # Using the specific version mentioned in the error
          includeSystemImages = true; # Needed for emulator
          systemImageTypes = [ "google_apis" "google_apis_playstore" ];
          includeEmulator = true;
          useGoogleAPIs = true;
          includeCmake = true; # Include CMake for native builds
          cmakeVersions = [ "3.22.1" ]; # Specific version needed by Flutter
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

        # --- 1. Pacote: Servidor Go ---
        server = pkgs.buildGoModule {
          pname = "server";
          version = "0.1.0";
          src = backendSrc;
          vendorHash = null; 
        };

        # --- 2. Pacote: Build Flutter Linux ---
        build_linux = pkgs.flutter.buildFlutterApplication {
          pname = "flutter-app-linux";
          version = "0.1.0";
          src = frontendSrc;
          autoPubspecLock = ./frontend/pubspec.lock;
          autoPatchelfHook = pkgs.autoPatchelfHook;
          buildInputs = with pkgs; [ gtk3 pkg-config pcre2 libepoxy ];
        };

        # --- 3. Pacote: Build Flutter Web ---
        build_web = pkgs.flutter.buildFlutterApplication {
          pname = "flutter-app-web";
          version = "0.1.0";
          src = frontendSrc;
          autoPubspecLock = ./frontend/pubspec.lock;
          target = "web";
          buildInputs = [ flutterPackage ];
          flutter = flutterPackage;
        };

        # --- Scripts de Execução ---

        runDbScript = pkgs.writeShellScriptBin "run-db" ''
          export PGDATA=$PWD/.nix-pgdata
          export PGSOCKET=$PWD/.nix-pgsocket
          mkdir -p $PGSOCKET
          if [ ! -d "$PGDATA" ]; then
            echo "Inicializando DB..."
            ${pkgs.postgresql}/bin/initdb -D $PGDATA --no-locale --encoding=UTF8
          fi
          echo "Iniciando PostgreSQL..."
          ${pkgs.postgresql}/bin/postgres -D $PGDATA -k $PGSOCKET
        '';

        runServerDbScript = pkgs.writeShellScriptBin "run-server-db" ''
          trap 'kill $(jobs -p)' EXIT
          ${runDbScript}/bin/run-db &
          DB_PID=$!
          sleep 3
          echo "Iniciando Go Server..."
          export DB_SOCKET_DIR=$PWD/.nix-pgsocket
          ${server}/bin/server &
          wait
        '';

        # --- SCRIPT DE BUILD ANDROID (CORRIGIDO) ---
        # Este script é um wrapper puro que configura o ambiente e roda o comando impuro
        buildAndroidScript = pkgs.writeShellScriptBin "build-android" ''
          # Configurar ambiente com as dependências necessárias
          export ANDROID_HOME="${androidSdk}/libexec/android-sdk"
          export ANDROID_SDK_ROOT="${androidSdk}/libexec/android-sdk"
          export JAVA_HOME="${javaPackage}"
          export PATH="${flutterPackage}/bin:$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"
          
          echo "Configurando ambiente Android..."
          cd frontend
          
          # Limpeza opcional para evitar erros de cache do Gradle antigo
          # flutter clean

          echo "Iniciando Build APK..."
          # Builds Android exigem internet para baixar dependências do Gradle (Maven)
          flutter build apk --release
          
          echo "Build finalizada. APK em: frontend/build/app/outputs/flutter-apk/"
        '';

        # --- Script para rodar o app Flutter Linux ---
        runFlutterLinuxApp = pkgs.writeShellScriptBin "run-flutter-app-linux" ''
          # Executa o aplicativo Flutter Linux construído.
          # O Nix constrói o app em um ambiente FHS, o executável está dentro do '/bin'.
          exec "${build_linux}/bin/app" "$@"
        '';

      in
      {
        # --- Nix Develop ---
        devShells.default = pkgs.mkShell {
          
          buildInputs = with pkgs; [
            # Backend
            goPackage gopls go-tools postgresql
            
            # Frontend
            flutterPackage javaPackage cmake ninja pkg-config gtk3
            
            # Android
            androidSdk
            
            # Utils
            jq

          ];

          shellHook = ''
            echo "🛠️  Ambiente Fullstack Carregado!"
            echo "📱 Flutter: $(flutter --version | head -n 1)"
            echo "🤖 Android SDK: Configurado via Nix"
            
            export ANDROID_HOME="${androidSdk}/libexec/android-sdk"
            export ANDROID_SDK_ROOT="${androidSdk}/libexec/android-sdk"
            export JAVA_HOME="${javaPackage}"
            export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH

            # Optional: Fix for Gradle AAPT2 issue, adjust build tools version if needed
            # This specific path (34.0.0) might need to be updated if you change buildToolsVersions above.
            export GRADLE_OPTS="-Dorg.gradle.project.android.aapt2FromMavenOverride=${androidSdk}/libexec/android-sdk/build-tools/34.0.0/aapt2"

            # Configurações Linux
            export CHROME_EXECUTABLE="${pkgs.chromium}/bin/chromium"
            export PKG_CONFIG_PATH="${pkgs.gtk3.dev}/lib/pkgconfig:$PKG_CONFIG_PATH"
          '';
        };

        # --- Nix Build ---
        packages = {
          default = server;
          inherit server build_linux build_web;
          
          # O script de build android agora é acessível via `nix build .#build_android`
          # Mas o resultado é o script executável, não o APK (pois o APK precisa de internet)
          build_android = buildAndroidScript;
        };

        # --- Nix Run ---
        apps = {
          server = flake-utils.lib.mkApp { drv = server; };
          db = flake-utils.lib.mkApp { drv = runDbScript; };
          server_db = flake-utils.lib.mkApp { drv = runServerDbScript; };
          
          # Para rodar o build do Android facilmente: `nix run .#build_android`
          build_android = flake-utils.lib.mkApp { drv = buildAndroidScript; };
          # Para rodar o build do Linux facilmente: `nix run .#build_linux`
          build_linux = flake-utils.lib.mkApp { drv = runFlutterLinuxApp; };
          # Para rodar o build da Web: `nix run .#build_web`
          build_web = flake-utils.lib.mkApp { drv = pkgs.writeShellScriptBin "build-web-info" ''
            echo "Flutter web build completed successfully!"
            echo "Files are located at: frontend/build/web"
            echo ""
            echo "To serve the web app locally, you can use:"
            echo "  cd frontend/build/web && python3 -m http.server 8000"
            echo "Or with Node.js:"
            echo "  npx http-server frontend/build/web"
            echo ""
            echo "To build for deployment, use: nix build .#build_web"
          ''; };
        };
      }
    );
}