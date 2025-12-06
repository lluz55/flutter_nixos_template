# Template Full-Stack Flutter + Go + PostgreSQL

Este repositório contém um template para desenvolvimento full-stack usando Flutter para o frontend, Go para o backend e PostgreSQL como banco de dados. Todo o ambiente de desenvolvimento é gerenciado pelo [Nix](https://nixos.org/), garantindo configuração reprodutível e consistente.

## Tecnologias Utilizadas

### Flutter
- Framework para desenvolvimento de aplicativos móveis, web e desktop a partir de uma única base de código
- Escrito em Dart, oferece alta performance e experiência nativa
- Suporte para Android, iOS, Web, Windows, macOS e Linux

### Go (Golang)
- Linguagem de programação compilada, concorrente e fortemente tipada
- Ideal para desenvolvimento de APIs e serviços backend
- Alta performance e baixa latência
- Compilação rápida e binários autossuficientes

### PostgreSQL
- Banco de dados relacional de código aberto e alta performance
- Suporte a recursos avançados como tipos de dados personalizados, funções extensões
- Excelente integração com Go e Flutter (através de bibliotecas)

### Nix
- Sistema de pacotes e gerenciador de ambiente declarativo
- Garante reprodução fiel do ambiente de desenvolvimento e produção
- Flake Nix permite definições modulares e compartilháveis
- Gerenciamento de dependências e builds consistentes

### Android SDK
- Conjunto completo de ferramentas para desenvolvimento Android
- Inclui compiladores, emuladores e bibliotecas necessárias
- Integração com Flutter para builds mobile

## Estrutura do Projeto

```
.
├── configure.sh          # Script para aplicar configurações do projeto
├── flake.nix            # Definição do ambiente de desenvolvimento Nix
├── project.toml         # Configurações centralizadas do projeto
├── README.md            # Documentação do projeto
├── backend/             # Código fonte do servidor Go
│   ├── go.mod
│   └── main.go
└── frontend/            # Código fonte do aplicativo Flutter
    ├── pubspec.yaml
    ├── lib/
    └── outros arquivos Flutter
```

## Configurações Centrais

O arquivo `project.toml` contém as configurações centrais do projeto:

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

## Pré-requisitos

- [Nix](https://nixos.org/download.html) com Flakes habilitado
- Acesso à internet para download de dependências (opcional para builds locais)

## Configuração Inicial

### 1. Personalizar o Projeto

Modifique o arquivo `project.toml` para definir o nome do aplicativo, ID e versões:

```toml
[app]
name = "Meu Aplicativo Incrível"
id = "com.exemplo.meuapp"

[backend]
name = "meu-backend"
version = "0.1.0"

[frontend]
name = "meu_aplicativo"
version = "1.0.0"
```

### 2. Aplicar a Configuração

Execute o script de configuração para aplicar as novas configurações:

```sh
nix develop -c -- ./configure.sh
```

### 3. Entrar no Ambiente de Desenvolvimento

Carregue o ambiente de desenvolvimento com todas as ferramentas necessárias:

```sh
nix develop
```

Este comando fornece todas as ferramentas necessárias, incluindo Flutter, Go, PostgreSQL e Android SDK.

## Comandos Disponíveis

Todos os comandos devem ser executados dentro do shell `nix develop`.

### Execução de Aplicações

- **Executar toda a stack (Backend + DB + Web Server):**
  ```sh
  nix run .#server_db_web
  ```

- **Executar backend e banco de dados:**
  ```sh
  nix run .#server_db
  ```

- **Executar apenas o banco de dados:**
  ```sh
  nix run .#db
  ```

- **Executar o servidor backend:**
  ```sh
  nix run .#server
  ```

### Build de Aplicações

- **Build do backend Go:**
  ```sh
  nix build .#server
  ```

- **Build do aplicativo Flutter para Linux:**
  ```sh
  nix build .#build_linux
  ```

- **Build do aplicativo Flutter para Web:**
  ```sh
  nix build .#build_web
  ```

- **Build do aplicativo Flutter para Android:**
  ```sh
  nix run .#build_android
  ```

## Desenvolvimento Backend (Go)

O backend é um servidor HTTP simples escrito em Go. O ponto de entrada é o arquivo `backend/main.go`:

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

Para desenvolver o backend:
1. Edite os arquivos na pasta `backend/`
2. Execute com `nix run .#server`
3. O servidor estará disponível em `http://localhost:8081`

## Desenvolvimento Frontend (Flutter)

O frontend é um aplicativo Flutter com configurações padrão. Para desenvolver o frontend:

1. Navegue até a pasta `frontend/`
2. Execute `flutter run` para rodar em modo desenvolvimento
3. Use `flutter build` para criar versões de produção

### Build para Diferentes Plataformas

- **Android:**
  ```sh
  nix run .#build_android
  ```

- **Web:**
  ```sh
  nix build .#build_web
  # Os arquivos estarão em frontend/build/web
  ```

- **Linux:**
  ```sh
  nix build .#build_linux
  ```

## Banco de Dados PostgreSQL

O projeto inclui integração com PostgreSQL. Para executar o banco de dados:

```sh
nix run .#db
```

O script de inicialização:
- Cria um diretório de dados local
- Inicializa o banco de dados com codificação UTF8
- Inicia o servidor PostgreSQL

Para conectar ao banco de dados, use a string de conexão padrão:
```
host=localhost user=postgres password= port=5432 dbname=postgres
```

## Configuração do Ambiente Android

O ambiente inclui o Android SDK completo com:
- Últimas ferramentas de linha de comando
- Plataformas Android 28, 31, 33, 34 e 36
- Build Tools versões 28.0.3, 30.0.3, 33.0.2, 34.0.0 e 35.0.0
- NDK versão 28.2.13676358
- Emulador Android
- CMake versão 3.22.1

As variáveis de ambiente são automaticamente configuradas:
- `ANDROID_HOME`
- `ANDROID_SDK_ROOT`
- `JAVA_HOME`

## Desenvolvimento Multiplataforma

Este template suporta desenvolvimento multiplataforma com Flutter:

- **Mobile:** Android e iOS
- **Web:** Aplicações web modernas
- **Desktop:** Windows, macOS e Linux

As builds para todas as plataformas são gerenciadas pelo Nix, garantindo consistência entre ambientes.

## Contribuição

Para contribuir com este template:

1. Faça fork do repositório
2. Crie uma branch para sua feature (`git checkout -b feature/nova-feature`)
3. Commit suas mudanças (`git commit -m 'Adiciona nova feature'`)
4. Push para a branch (`git push origin feature/nova-feature`)
5. Abra um Pull Request

## Licença

Este projeto está licenciado sob os termos da licença MIT - veja o arquivo [LICENSE](LICENSE) para detalhes.

## Suporte

Para suporte com este template, abra uma issue no repositório ou entre em contato com a comunidade.