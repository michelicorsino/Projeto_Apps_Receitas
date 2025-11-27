# 👨‍🍳 App de Receitas Flutter (Projeto Final da Matéria de Dispositivos Móveis)

Este projeto é um aplicativo Flutter desenvolvido para web (Chrome), focado em demonstrar o consumo de APIs RESTful e a persistência de dados complexos para **múltiplos perfis** usando `shared_preferences`.

O app consome a API TheMealDB para buscar receitas e permite que usuários se cadastrem, mantenham um perfil personalizado e salvem listas de favoritos de forma isolada.

## 🌟 Funcionalidades

- **Autenticação:** Cadastro e Login de usuários, com persistência do perfil em uma lista global.
- **Persistência Multi-Usuário:** Utiliza chaves dinâmicas no `shared_preferences` para garantir que cada perfil tenha sua própria lista de receitas favoritas, evitando conflito de dados (ex: `favoritos_de_joao` e `favoritos_de_maria`).
- **Navegação e Rotas:** Uso de rotas nomeadas e passagem de argumentos para exibir detalhes de receitas.
- **API TheMealDB:** Exibição de receitas em grid com gerenciamento de estado via `FutureBuilder`.
- **CRUD de Perfil:** Edição de nome de usuário, senha e foto (a foto é salva como string Base64).
- **Logout Seguro:** Limpeza da sessão ativa com remoção da pilha de rotas.

## 🛠️ Tecnologias Utilizadas

- **Linguagem:** Dart
- **Framework:** Flutter
- **Persistência Local:** `shared_preferences` (com `jsonEncode`/`jsonDecode` para listas)
- **HTTP/API:** `http`
- **Imagens:** `image_picker` (para upload de foto de perfil)

## 🚀 Como Rodar o Projeto (Web)

1.  **Pré-requisitos:** Certifique-se de ter o Flutter instalado e configurado para desenvolvimento Web.
2.  **Clone o repositório:**
    ```bash
    git clone [https://docs.github.com/pt/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github](https://docs.github.com/pt/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github)
    cd [pasta-do-projeto]
    ```

3.  **Baixe as dependências:**
    ```bash
    flutter pub get
    ```

4.  **Execute no Chrome:**
    ```bash
    flutter run -d chrome
    ```

5.  **Instruções de Teste:**
    * Crie um perfil usando a opção "Não tem conta? Cadastre-se".
    * Adicione algumas receitas aos favoritos.
    * Clique em **"Sair (Logout)"** na gaveta lateral e confirme que você volta para a tela de Login.
    * Crie um segundo perfil e verifique se a lista de favoritos está vazia.