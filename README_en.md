# Full-Stack Flutter + Go + PostgreSQL Template

This repository contains a template for building full-stack applications using Flutter for the frontend, Go for the backend, and PostgreSQL as the database. The entire development environment is managed by [Nix](https://nixos.org/), ensuring a reproducible and consistent setup.

## Technologies Used

### Flutter
- Framework for developing mobile, web, and desktop applications from a single codebase
- Written in Dart, offering high performance and native experience
- Support for Android, iOS, Web, Windows, macOS, and Linux

### Go (Golang)
- Compiled, concurrent, and strongly typed programming language
- Ideal for developing APIs and backend services
- High performance and low latency
- Fast compilation and self-contained binaries

### PostgreSQL
- Open-source relational database with high performance
- Support for advanced features like custom data types, functions, and extensions
- Excellent integration with Go and Flutter (through libraries)

### Nix
- Declarative package system and environment manager
- Ensures faithful reproduction of development and production environments
- Flake Nix enables modular and shareable definitions
- Consistent dependency management and builds

### Android SDK
- Complete set of tools for Android development
- Includes compilers, emulators, and necessary libraries
- Integration with Flutter for mobile builds

## Project Structure

```
.
├── configure.sh          # Script to apply project configurations
├── flake.nix            # Definition of the Nix development environment
├── project.toml         # Centralized project configurations
├── README.md            # Project documentation
├── backend/             # Go server source code
│   ├── go.mod
│   └── main.go
└── frontend/            # Flutter application source code
    ├── pubspec.yaml
    ├── lib/
    └── other Flutter files
```

## Central Configurations

The `project.toml` file contains the central configurations of the project:

```toml
[app]
name = "flutter_app"
id = "com.example.app"

[backend]
name = "server"
version = "0.1.0"

[frontend]
name = "flutter_app"
version = "0.1.0"
```

## Prerequisites

- [Nix](https://nixos.org/download.html) with Flakes enabled
- Internet access for downloading dependencies (optional for local builds)

## Initial Setup

### 1. Customize the Project

Modify the `project.toml` file to set the application name, ID, and versions:

```toml
[app]
name = "My Amazing App"
id = "com.example.myapp"

[backend]
name = "my-backend"
version = "0.1.0"

[frontend]
name = "my_amazing_app"
version = "1.0.0"
```

### 2. Apply the Configuration

Run the configuration script to apply the new settings:

```sh
nix develop -c -- ./configure.sh
```

### 3. Enter the Development Environment

Load the development environment with all necessary tools:

```sh
nix develop
```

This command provides all the necessary tools, including Flutter, Go, PostgreSQL, and Android SDK.

## Available Commands

All commands should be run within the `nix develop` shell.

### Running Applications

- **Run the full stack (Backend + DB + Web Server):**
  ```sh
  nix run .#server_db_web
  ```

- **Run backend and database:**
  ```sh
  nix run .#server_db
  ```

- **Run only the database:**
  ```sh
  nix run .#db
  ```

- **Run the backend server:**
  ```sh
  nix run .#server
  ```

### Building Applications

- **Build the Go backend:**
  ```sh
  nix build .#server
  ```

- **Build the Flutter application for Linux:**
  ```sh
  nix build .#build_linux
  ```

- **Build the Flutter application for Web:**
  ```sh
  nix build .#build_web
  ```

- **Build the Flutter application for Android:**
  ```sh
  nix run .#build_android
  ```

## Backend Development (Go)

The backend is a simple HTTP server written in Go. The entry point is the `backend/main.go` file:

```go
package main

import (
	"fmt"
	"net/http"
)

func main() {
	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintf(w, "Hello, from Go backend!")
	})

	fmt.Println("Go server running on port 8081")
	if err := http.ListenAndServe(":8081", nil); err != nil {
		log.Fatal(err)
	}
}
```

To develop the backend:
1. Edit files in the `backend/` folder
2. Run with `nix run .#server`
3. The server will be available at `http://localhost:8081`

## Frontend Development (Flutter)

The frontend is a Flutter application with standard configurations. To develop the frontend:

1. Navigate to the `frontend/` folder
2. Run `flutter run` to run in development mode
3. Use `flutter build` to create production builds

### Build for Different Platforms

- **Android:**
  ```sh
  nix run .#build_android
  ```

- **Web:**
  ```sh
  nix build .#build_web
  # Files will be in frontend/build/web
  ```

- **Linux:**
  ```sh
  nix build .#build_linux
  ```

## PostgreSQL Database

The project includes PostgreSQL database integration. To run the database:

```sh
nix run .#db
```

The initialization script:
- Creates a local data directory
- Initializes the database with UTF8 encoding
- Starts the PostgreSQL server

To connect to the database, use the standard connection string:
```
host=localhost user=postgres password= port=5432 dbname=postgres
```

## Android Environment Configuration

The environment includes the complete Android SDK with:
- Latest command-line tools
- Android platforms 28, 31, 33, 34, and 36
- Build Tools versions 28.0.3, 30.0.3, 33.0.2, 34.0.0, and 35.0.0
- NDK version 28.2.13676358
- Android emulator
- CMake version 3.22.1

Environment variables are automatically configured:
- `ANDROID_HOME`
- `ANDROID_SDK_ROOT`
- `JAVA_HOME`

## Cross-Platform Development

This template supports cross-platform development with Flutter:

- **Mobile:** Android and iOS
- **Web:** Modern web applications
- **Desktop:** Windows, macOS, and Linux

Builds for all platforms are managed by Nix, ensuring consistency across environments.

## Contribution

To contribute to this template:

1. Fork the repository
2. Create a branch for your feature (`git checkout -b feature/new-feature`)
3. Commit your changes (`git commit -m 'Add new feature'`)
4. Push to the branch (`git push origin feature/new-feature`)
5. Open a Pull Request

## License

This project is licensed under the terms of the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support with this template, open an issue in the repository or contact the community.