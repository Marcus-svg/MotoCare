# MotoCare Pro 3.0 — Documentação Completa do Projeto

> **Projeto:** MotoCare Pro 3.0 (Mobile II)  
> **Stack:** Flutter / Dart (`^3.13.1`) + Design System local (`carteira_design_system`) + API REST Node.js (`>=20`, sem dependências externas)  
> **Versão do aplicativo:** `3.0.0+3`  
> **Escopo:** Aplicação acadêmica funcional para organização de manutenções, planos preventivos, inspeções pré-pilotagem, abastecimentos, orçamentos, peças de referência, comprovantes e relatórios em PDF para motociclistas.  
> **Aviso importante:** O MotoCare **não** é um sistema de diagnóstico mecânico, **não** substitui o manual oficial do fabricante e **não** utiliza IA generativa nem OCR automático.

---

## Sumário

1. [Visão Geral e Arquitetura](#1-visão-geral-e-arquitetura)
2. [Como Rodar o Projeto](#2-como-rodar-o-projeto)
3. [Requisitos do Sistema (RF, RNF e Regras de Negócio)](#3-requisitos-do-sistema)
4. [Casos de Uso](#4-casos-de-uso)
5. [Fluxogramas](#5-fluxogramas)
6. [Wireframes das Telas](#6-wireframes-das-telas)
7. [Backlog do Produto (Product Backlog)](#7-backlog-do-produto-product-backlog)
8. [Backlog Refinado (Histórias, Critérios de Aceite e Sprints)](#8-backlog-refinado)
9. [Sugestões de Padrões de Projeto e Evolução Arquitetural](#9-sugestões-de-padrões-de-projeto-e-evolução-arquitetural)

---

## 1. Visão Geral e Arquitetura

O **MotoCare Pro 3.0** ajuda motociclistas a centralizar o cuidado com suas motocicletas sem inventar prazos de fábrica: quando o usuário ainda não informou histórico ou intervalo do manual, o sistema marca o item como **histórico desconhecido**, evitando falsas sensações de segurança.

### 1.1 Estrutura de Diretórios

```text
MotoCare_Flutter_API_Completo/
├── .vscode/launch.json              # Configurações de execução no VS Code
└── MotoCare/
    ├── lib/
    │   ├── main.dart                # Inicialização do app, tema e controle de sessão
    │   ├── catalog/                 # Catálogo estático Top 10 motos (outubro/2026)
    │   ├── core/                    # ApiClient, AuthStorage, SessionController,
    │   │                            # GarageController, repositórios, formatadores e insights
    │   ├── models/                  # Motorcycle e MaintenanceRecord
    │   └── scenes/
    │       ├── login/               # Autenticação e cadastro de conta
    │       ├── home/                # Dashboard, Garagem, Serviços, Relatórios e Recursos
    │       ├── catalog/             # Seletor das 10 motos mais vendidas
    │       ├── motorcycles/         # Formulário de cadastro/edição de motocicleta
    │       ├── maintenance/         # Formulário de manutenção com vínculo ao plano
    │       └── pro/                 # Central Pro (planos, inspeção, combustível,
    │                                # orçamentos, peças, arquivos, segurança, assistente e PDF)
    ├── packages/design_system/      # Pacote local carteira_design_system (tokens, tema, UI)
    ├── server/
    │   ├── server.js                # API REST principal (auth, motos, manutenções, dashboard)
    │   ├── advanced.js              # Endpoints Pro (planos, inspeções, combustível, etc.)
    │   ├── popular_models.json      # Lista oficial das 10 motos permitidas no cadastro
    │   ├── data/db.json             # Banco local em JSON (criado/mantido localmente)
    │   ├── limpar_exemplos.js       # Script utilitário para limpeza segura de exemplos antigos
    │   ├── smoke_test.js            # Testes integrados do núcleo da API
    │   └── advanced_test.js         # Testes integrados dos recursos Pro
    ├── test/                        # Testes unitários Flutter (modelos, cálculos e sessão)
    ├── readme/                      # Documentação completa do projeto
    ├── INICIAR_SERVIDOR.bat         # Atalho Windows para subir a API Node.js
    ├── INICIAR_APP_CHROME.bat       # Atalho Windows para rodar Flutter no Chrome
    └── INICIAR_APP_EDGE.bat         # Atalho Windows para rodar Flutter no Edge
```

### 1.2 Mapa de Endpoints da API REST

| Método | Rota | Autenticação | Finalidade |
|---|---|---|---|
| `GET` | `/health` | Pública | Healthcheck do servidor (`status`, `app`, `version`) |
| `GET` | `/motorcycle-models` | Pública | Lista das 10 motos mais emplacadas (`2026-10`) |
| `POST` | `/auth/register` | Pública | Criação de conta e emissão de token Bearer |
| `POST` | `/auth/login` | Pública | Autenticação por e-mail/senha e emissão de token |
| `POST` | `/auth/logout` | Bearer | Revogação do token atual |
| `GET` | `/me` | Bearer | Retorna dados do usuário autenticado |
| `GET / POST` | `/motorcycles` | Bearer | Lista ou cadastra motocicleta (gera planos iniciais) |
| `GET / PUT / DELETE` | `/motorcycles/:id` | Bearer | Consulta, edita ou exclui moto (em cascata) |
| `GET / POST` | `/maintenances` | Bearer | Lista ou registra manutenção (atualiza plano vinculado) |
| `GET / PUT / DELETE` | `/maintenances/:id` | Bearer | Consulta, edita ou exclui manutenção (recalcula plano) |
| `GET` | `/dashboard` | Bearer | Resumo consolidado de custos e alertas |
| `GET` | `/maintenance-guide` | Bearer | Checklist informativo, links oficiais e planos com `due` |
| `POST` | `/assistant` | Bearer | Assistente orientativo por regras locais (`regras_locais`) |
| `GET / POST / PUT / DELETE` | `/plans`, `/inspections`, `/fuels`, `/quotes`, `/parts`, `/files` | Bearer | CRUD completo dos módulos Pro por `motorcycleId` |

---

## 2. Como Rodar o Projeto

### 2.1 Pré-requisitos

- **Node.js 20+** (`node --version`)
- **Flutter SDK 3.47+ / Dart 3.13+** (`flutter --version`)
- **Google Chrome** ou **Microsoft Edge** (para execução Web) ou **Android Studio / Emulador Android** (para execução mobile)
- Conexão com a internet na primeira execução para baixar dependências Dart (`flutter pub get`)

> **Observação:** O servidor Node.js não possui dependências NPM externas; **não é necessário rodar `npm install`**.

### 2.2 Modo Rápido no Windows (via scripts `.bat`)

1. Navegue até `C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare`.
2. Execute **`INICIAR_SERVIDOR.bat`** (deixe o terminal aberto — a API iniciará em `http://localhost:8080`).
3. Execute **`INICIAR_APP_CHROME.bat`** (ou **`INICIAR_APP_EDGE.bat`**).

### 2.3 Modo Manual (PowerShell / Terminal)

#### Terminal 1 — Iniciar a API REST

```powershell
cd "C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare\server"
node server.js
```

Para confirmar que a API está no ar, abra `http://localhost:8080/health` no navegador ou execute:

```powershell
Invoke-RestMethod http://localhost:8080/health
```

#### Terminal 2 — Instalar dependências e iniciar o App Flutter

```powershell
cd "C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare"
flutter pub get
flutter run -d chrome
```

#### Executando em outras plataformas / URLs de API

| Ambiente | Comando | URL padrão usada pelo app |
|---|---|---|
| Chrome / Edge / Desktop | `flutter run -d chrome` | `http://localhost:8080` |
| Emulador Android | `flutter run -d <emulator-id>` | `http://10.0.2.2:8080` (automático) |
| Dispositivo físico na rede local | `flutter run --dart-define=API_BASE_URL=http://<IP_DO_PC>:8080` | IP informado em `API_BASE_URL` |

### 2.4 Credenciais de Demonstração

- **E-mail:** `demo@motocare.app`
- **Senha:** `123456`
- Também é possível criar uma nova conta pela opção **Criar minha conta** na tela inicial.

### 2.5 Como Executar Testes e Análise Estática

```powershell
# 1) Testes da API Node.js (executam em diretório temporário isolado, sem alterar db.json)
cd "C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare\server"
npm test

# 2) Testes unitários Flutter
cd "C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare"
flutter test

# 3) Análise estática Flutter
flutter analyze --no-fatal-infos
```

### 2.6 Solução de Problemas Comuns

- **Porta 8080 ocupada:** verifique qual processo usa a porta antes de abrir outro servidor (`netstat -ano | findstr :8080`) e evite rodar duas instâncias da API sobre o mesmo `server/data/db.json`.
- **Preservação de dados:** todos os registros ficam em `MotoCare/server/data/db.json`. Faça backup desse arquivo antes de atualizar ou mover o projeto.
- **Erro de conexão no app:** confirme que `node server.js` está rodando na porta `8080` e que a URL exibida no card da tela de login corresponde ao endereço acessível pelo dispositivo.

---

## 3. Requisitos do Sistema

### 3.1 Requisitos Funcionais (RF)

| ID | Módulo | Descrição |
|---|---|---|
| **RF-01** | Autenticação | Permitir cadastro de novo usuário informando nome (mín. 2 caracteres), e-mail válido e senha (mín. 6 caracteres). |
| **RF-02** | Autenticação | Permitir login por e-mail e senha com geração de token Bearer e persistência segura da sessão no dispositivo. |
| **RF-03** | Autenticação | Restaurar sessão automaticamente ao reabrir o app (`GET /me`), permitir logout explícito e encerrar sessão automaticamente ao receber HTTP `401`. |
| **RF-04** | Catálogo | Exibir o catálogo fixo das 10 motocicletas mais emplacadas no Brasil (outubro/2026) com busca textual por marca/modelo. |
| **RF-05** | Garagem | Permitir cadastrar, listar, selecionar em foco, editar e excluir motocicletas (com marca, modelo, versão, ano, quilometragem, placa opcional, uso, status de histórico, rodagem mensal estimada, alertas de antecedência em km/dias e observações). |
| **RF-06** | Garagem | Permitir atualização rápida do odômetro a partir do Dashboard, validando que o novo valor não seja inferior à quilometragem atual e registrando histórico de quilometragem. |
| **RF-07** | Manutenções | Permitir cadastrar, editar, filtrar por categoria e excluir manutenções vinculadas a uma moto, informando serviço, categoria, descrição, custo, quilometragem, data, próxima quilometragem, próxima data e vínculo opcional a um item do plano. |
| **RF-08** | Manutenções | Fornecer calculadora auxiliar de próxima revisão por quilometragem (`km do serviço + intervalo informado pelo usuário`). |
| **RF-09** | Manutenções | Exibir alertas no Dashboard para manutenções próximas ou vencidas conforme a antecedência configurada por moto (`alertKm` / `alertDays`). |
| **RF-10** | Relatórios | Exibir painel de custos reais da moto selecionada: total investido, gasto no mês, quantidade de serviços, média por serviço e distribuição proporcional por categoria. |
| **RF-11** | Plano de Manutenção | Gerar automaticamente 12 itens informativos de inspeção ao cadastrar uma moto (mais a referência oficial da Honda CG 160 ano 2025 quando aplicável). |
| **RF-12** | Plano de Manutenção | Permitir cadastrar novos itens de plano e editar intervalos (km, dias ou meses de calendário) e último serviço (`lastKm`, `lastDate`), preservando fonte e link oficial dos itens padrão/oficiais. |
| **RF-13** | Plano de Manutenção | Calcular automaticamente o estado de cada item (`unknown`, `ok`, `upcoming`, `overdue`), próxima quilometragem, próxima data e estimativa em meses pela rodagem mensal declarada. |
| **RF-14** | Vínculo Plano | Atualizar automaticamente `lastKm` e `lastDate` do item de plano quando uma manutenção vinculada for criada, editada ou excluída. |
| **RF-15** | Inspeção | Permitir registrar checklist pré-pilotagem de 7 pontos com estados `ok`, `attention` ou `unknown`, quilometragem e observações, além de listar e excluir histórico. |
| **RF-16** | Offline Parcial | Permitir salvar inspeções como rascunhos offline no dispositivo (por usuário e moto) e enviá-los manualmente para a API quando a conexão for restabelecida. |
| **RF-17** | Abastecimento | Permitir registrar, editar e excluir abastecimentos (data, odômetro, litros, valor total, tanque cheio, posto e notas) e calcular média km/L e total gasto. |
| **RF-18** | Orçamentos | Permitir cadastrar, editar, excluir e comparar orçamentos de oficinas ordenados por valor total (`peças + mão de obra`), exibindo oficina, serviço, garantia e status (`proposed`, `accepted`, `rejected`). |
| **RF-19** | Peças | Permitir manter catálogo pessoal de referências de peças (nome, código, marca, fonte/URL, anotações e confirmação manual de compatibilidade). |
| **RF-20** | Comprovantes | Permitir capturar ou selecionar imagens (JPG, PNG, WebP até ~540 KB), enviá-las à API, visualizar a imagem armazenada e excluir registros. |
| **RF-21** | Segurança e Manuais | Disponibilizar avisos de sintomas críticos, links externos oficiais para manuais Honda/Yamaha/Mottu, link oficial de consulta de recall na Senatran e lista informativa de inspeções. |
| **RF-22** | Assistente | Responder dúvidas textuais com base em regras locais usando contexto da moto, odômetro e contadores do plano, acompanhadas de aviso de segurança/isenção de diagnóstico. |
| **RF-23** | Exportação PDF | Gerar e disponibilizar para impressão/compartilhamento um relatório PDF com histórico de manutenções, contadores e totais da moto, omitindo placa e fotos pessoais. |

### 3.2 Requisitos Não Funcionais (RNF)

| ID | Categoria | Descrição |
|---|---|---|
| **RNF-01** | Segurança | Senhas devem ser armazenadas com PBKDF2-SHA256 (120.000 iterações + salt aleatório de 16 bytes) e comparadas em tempo constante (`timingSafeEqual`). |
| **RNF-02** | Segurança | Tokens de sessão (256 bits) devem ser persistidos no servidor apenas como hash SHA-256 com validade de 30 dias e no cliente via `flutter_secure_storage`. |
| **RNF-03** | Segurança / Privacidade | Todos os recursos da API devem validar isolamento multiusuário (`userId` e posse da `motorcycleId`), retornando `404` para recursos de terceiros. |
| **RNF-04** | Segurança / Links | Links externos só podem ser abertos se utilizarem esquema `https://`. |
| **RNF-05** | Confiabilidade | Persistência em `db.json` deve usar escrita atômica (`arquivo .tmp` + `renameSync`) para evitar corrupção em caso de interrupção. |
| **RNF-06** | Desempenho | Requisições HTTP devem possuir timeout de 12 segundos no cliente e limite máximo de payload de 1 MB no servidor. |
| **RNF-07** | Usabilidade | Interface responsiva com largura máxima controlada (`450px`–`940px`), suporte a temas claro e escuro (`AppTheme.light()` / `AppTheme.dark()`) e feedback explícito de carregamento, vazio e erro. |
| **RNF-08** | Transparência | O sistema não deve presumir prazos de fábrica não verificados nem apresentar orientações como diagnóstico mecânico profissional. |
| **RNF-09** | Portabilidade | O app deve operar em Web (Chrome/Edge), Android, iOS e Desktop com configuração flexível de `API_BASE_URL`. |
| **RNF-10** | Testabilidade | Regras críticas de cálculo, validação, isolamento e sessão devem ser cobertas por testes automatizados no Flutter e no Node.js. |

### 3.3 Regras de Negócio (RN)

- **RN-01 (Catálogo Top 10):** Novos cadastros de motos aceitam somente os 10 modelos do catálogo estático (`outubro/2026`). Motos legadas já presentes no banco continuam editáveis desde que marca/modelo não sejam alterados para outro fora da lista.
- **RN-02 (Histórico Desconhecido):** Um item do plano só entra em estado `ok`, `upcoming` ou `overdue` se possuir intervalo definido e última realização correspondente (`lastKm` para intervalo por km; `lastDate` para intervalo por dias/meses). Caso contrário, permanece em `unknown`.
- **RN-03 (Meses de Calendário):** Intervalos definidos em meses utilizam cálculo exato de meses de calendário (`addCalendarMonths`), ajustando corretamente finais de mês (ex.: 31/01 + 1 mês → 28 ou 29/02).
- **RN-04 (Vínculo Cronológico):** Manutenções retroativas não sobrescrevem o último registro mais recente de um item do plano; a exclusão da manutenção mais recente recompõe o plano para o registro anterior vinculado (ou `null`, se não houver outro).
- **RN-05 (Consumo Real):** A média de consumo (`km/L`) só é calculada entre dois ou mais abastecimentos marcados como **tanque cheio**, somando litros parciais intermediários ao intervalo entre tanques cheios.
- **RN-06 (Exclusão em Cascata):** Excluir uma motocicleta remove permanentemente suas manutenções, planos, inspeções, abastecimentos, orçamentos, peças, comprovantes e histórico de quilometragem.
- **RN-07 (Privacidade no PDF):** O relatório PDF compartilhável omite placa, documentos e fotografias pessoais, e inclui aviso de que os dados foram declarados pelo proprietário.
- **RN-08 (Limites de Comprovante):** Somente imagens `image/jpeg`, `image/png` e `image/webp` com tamanho máximo aproximado de 540 KB (`750.000` caracteres Base64) são aceitas.

---

## 4. Casos de Uso

### 4.1 Diagrama de Casos de Uso

```mermaid
flowchart LR
    User(["Motociclista"])
    ExtManual(["Portais Oficiais Honda / Yamaha / Mottu"])
    ExtRecall(["Portal Senatran (gov.br)"])

    subgraph Auth["Módulo de Autenticação"]
        UC01["UC-01: Cadastrar Conta"]
        UC02["UC-02: Autenticar e Manter Sessão"]
    end

    subgraph Garage["Módulo Garagem e Manutenções"]
        UC03["UC-03: Escolher Modelo Top 10 e Cadastrar Moto"]
        UC04["UC-04: Gerenciar Garagem e Atualizar Odômetro"]
        UC05["UC-05: Registrar e Gerenciar Manutenção"]
        UC06["UC-06: Consultar Dashboard e Relatórios de Custos"]
    end

    subgraph Pro["Central MotoCare Pro"]
        UC07["UC-07: Gerenciar Plano de Manutenção"]
        UC08["UC-08: Realizar Inspeção Pré-Pilotagem (Online/Offline)"]
        UC09["UC-09: Registrar Abastecimentos e Consultar Consumo"]
        UC10["UC-10: Comparar Orçamentos de Oficinas"]
        UC11["UC-11: Gerenciar Catálogo Pessoal de Peças"]
        UC12["UC-12: Anexar e Visualizar Comprovantes"]
        UC13["UC-13: Consultar Assistente, Manuais e Recalls"]
        UC14["UC-14: Exportar Relatório em PDF"]
    end

    User --> UC01
    User --> UC02
    User --> UC03
    User --> UC04
    User --> UC05
    User --> UC06
    User --> UC07
    User --> UC08
    User --> UC09
    User --> UC10
    User --> UC11
    User --> UC12
    User --> UC13
    User --> UC14

    UC05 -.->|"atualiza último serviço"| UC07
    UC03 -.->|"gera planos iniciais"| UC07
    UC13 --> ExtManual
    UC13 --> ExtRecall
```

### 4.2 Especificação Detalhada dos Casos de Uso

#### UC-01 — Cadastrar Conta
- **Ator:** Motociclista.
- **Pré-condição:** API ativa e usuário não autenticado.
- **Fluxo Principal:**
  1. Usuário abre a tela de login e seleciona **Criar minha conta**.
  2. Informa nome completo, e-mail e senha (com indicador de força).
  3. Aciona **Criar conta**; app valida formato localmente e envia `POST /auth/register`.
  4. Servidor valida campos, gera hash PBKDF2 da senha, cria usuário e token de 30 dias.
  5. App salva o token em `AuthStorage` e abre o Dashboard.
- **Exceções:** E-mail já cadastrado (`409`); dados inválidos (`422`); API indisponível (mensagem de erro de conexão).

#### UC-02 — Autenticar, Restaurar Sessão e Encerrar Sessão
- **Ator:** Motociclista.
- **Fluxo Principal (Login):** Usuário informa e-mail e senha → `POST /auth/login` → token salvo no dispositivo → acesso liberado.
- **Fluxo Alternativo A (Reabertura):** App lê token salvo → consulta `GET /me` → se válido (`200`), entra direto na Home; se inválido, limpa token e exibe Login.
- **Fluxo Alternativo B (Expiração 401):** Qualquer chamada autenticada que receba `401` aciona `SessionController.expired()`, limpa credenciais locais e redireciona para o Login com aviso.
- **Fluxo Alternativo C (Logout):** Usuário abre **Minha conta** → **Sair da conta** → `POST /auth/logout` (best-effort) e limpeza local do token.

#### UC-03 — Escolher Modelo Top 10 e Cadastrar Motocicleta
- **Ator:** Motociclista autenticado.
- **Fluxo Principal:**
  1. Usuário aciona **Escolher minha moto** ou **Adicionar moto**.
  2. Filtra e seleciona um dos 10 modelos em `PopularMotorcyclesView`.
  3. Preenche ano, quilometragem atual, placa (opcional), versão, tipo de uso, status de histórico, rodagem mensal e antecedência de alertas (`alertKm`, `alertDays`).
  4. Salva (`POST /motorcycles`).
  5. Servidor valida o modelo contra `popular_models.json`, salva a moto, registra entrada inicial em `mileageHistory` e cria os planos iniciais (`initialPlans`).
- **Exceções:** Modelo fora do catálogo Top 10 (`422`); ano, quilometragem ou limites de alerta inválidos (`422`).

#### UC-04 — Gerenciar Garagem e Atualizar Odômetro
- **Ator:** Motociclista autenticado.
- **Fluxo Principal (Odômetro):** Na Home, usuário toca em **Atualizar km** → informa novo odômetro (≥ atual) → `PUT /motorcycles/:id` → servidor atualiza moto e adiciona ponto em `mileageHistory` → app recalcula alertas e `ProDueSummary`.
- **Fluxo Alternativo A (Trocar foco):** Seleciona outra moto no dropdown ou na aba **Garagem**.
- **Fluxo Alternativo B (Excluir moto):** Confirma diálogo de exclusão → `DELETE /motorcycles/:id` remove a moto e todos os registros vinculados.

#### UC-05 — Registrar e Gerenciar Manutenção
- **Ator:** Motociclista autenticado com ao menos uma moto cadastrada.
- **Fluxo Principal:**
  1. Usuário abre **Novo serviço** e escolhe moto, categoria e opcionalmente um item do plano de manutenção.
  2. Se escolher item do plano com título vazio, o app sugere automaticamente o título do item.
  3. Informa serviço, descrição, custo, quilometragem e data.
  4. Opcionalmente informa intervalo em km e clica em **Calcular próxima revisão**, e/ou seleciona próxima data.
  5. Salva (`POST /maintenances` ou `PUT /maintenances/:id`).
  6. Servidor persiste o serviço e sincroniza `lastKm`/`lastDate` do plano vinculado (respeitando ordem cronológica).
- **Fluxo Alternativo (Excluir):** Usuário exclui manutenção no menu de opções → servidor remove e recompõe o plano vinculado.

#### UC-06 — Consultar Dashboard e Relatórios de Custos
- **Ator:** Motociclista autenticado.
- **Fluxo Principal:**
  1. Na aba **Início**, o app exibe o card principal da moto, resumo do plano (`ProDueSummary`), atalho de segurança, total investido, gasto no mês, quantidade de serviços, alertas de próximas revisões e últimas 3 manutenções.
  2. Na aba **Relatórios**, exibe total gasto, média por serviço, quantidade de serviços e barras proporcionais de gasto por categoria (somente valores reais registrados).

#### UC-07 — Gerenciar Plano de Manutenção
- **Ator:** Motociclista autenticado.
- **Fluxo Principal:**
  1. Usuário acessa **Recursos → Plano de manutenção**.
  2. Visualiza contadores de itens `vencidos`, `próximos` e `sem histórico`, além da lista expansível com fonte e link oficial.
  3. Pode adicionar item personalizado (`POST /plans`) ou editar intervalos (km, dias, meses) e histórico (`PUT /plans/:id`), podendo também limpar uma data opcional.
  4. Servidor recalcula `due` (`state`, `nextKm`, `nextDate`) preservando `sourceStatus` e `sourceUrl` dos itens oficiais e padrão.

#### UC-08 — Realizar Inspeção Pré-Pilotagem (Online e Offline)
- **Ator:** Motociclista autenticado.
- **Fluxo Principal (Online):** Usuário abre **Checklist pré-pilotagem**, informa odômetro, marca os 7 pontos (`Não verificado`, `Conferido`, `Precisa de atenção`), adiciona observações e envia (`POST /inspections`).
- **Fluxo Alternativo (Offline):** Sem conexão (ou por escolha), usuário toca em **Salvar rascunho offline** → rascunho gravado em `InspectionDraftQueue` (`FlutterSecureStorage`). Posteriormente, na listagem de inspeções, toca em **Enviar rascunhos offline** para sincronizar a fila com a API.

#### UC-09 — Registrar Abastecimentos e Consultar Consumo
- **Ator:** Motociclista autenticado.
- **Fluxo Principal:** Usuário cadastra data, odômetro, litros, total pago, posto, observações e indica se **Encheu o tanque completamente** (`POST /fuels`). O app soma gastos totais e calcula a média `km/L` somente entre abastecimentos de tanque cheio.

#### UC-10 — Comparar Orçamentos de Oficinas
- **Ator:** Motociclista autenticado.
- **Fluxo Principal:** Usuário registra orçamentos (`POST /quotes`) com oficina, serviço, valor de peças, mão de obra, garantia em meses e situação (`Em análise`, `Aceito`, `Recusado`). A listagem ordena automaticamente do menor para o maior custo total, destacando o nome da oficina.

#### UC-11 — Gerenciar Catálogo Pessoal de Peças
- **Ator:** Motociclista autenticado.
- **Fluxo Principal:** Usuário registra nome, código de referência, marca, link de fonte, anotações e alterna a confirmação manual de compatibilidade (`POST/PUT/DELETE /parts`).

#### UC-12 — Anexar e Visualizar Comprovantes
- **Ator:** Motociclista autenticado.
- **Fluxo Principal:** Usuário descreve a foto, seleciona tipo (`invoice`, `odometer`, `service`, `other`), escolhe da galeria ou câmera (JPG/PNG/WebP ≤ 540 KB), envia em Base64 (`POST /files`) e pode abrir a imagem sob demanda (`GET /files/:id`) ou excluir (`DELETE /files/:id`).

#### UC-13 — Consultar Assistente, Manuais e Recalls
- **Ator:** Motociclista autenticado.
- **Fluxo Principal (Assistente):** Usuário escreve dúvida (≥ 3 caracteres) → `POST /assistant` → servidor analisa palavras-chave, dados da moto e contadores do plano e retorna resposta orientativa + aviso de segurança (com destaque se mencionar sintomas críticos como freios, pneus ou vazamento).
- **Fluxo Alternativo (Segurança e Manuais):** Usuário abre links `https://` externos para manuais oficiais (Honda/Yamaha/Mottu) ou consulta de recall na Senatran.

#### UC-14 — Exportar Relatório em PDF
- **Ator:** Motociclista autenticado.
- **Fluxo Principal:** Usuário acessa **Relatório para revenda** → revisa contadores → aciona **Gerar / imprimir PDF** → app monta documento A4 via pacote `pdf` (sem placa nem fotos) e abre visualização/impressão pelo pacote `printing`.

---

## 5. Fluxogramas

### 5.1 Autenticação, Restauração e Expiração de Sessão

```mermaid
flowchart TD
    A["Abrir App MotoCare"] --> B["SessionController.initialize()"]
    B --> C{"Existe token salvo em AuthStorage?"}
    C -- "Não" --> L["Exibir LoginView"]
    C -- "Sim" --> D["GET /me com Bearer token"]
    D --> E{"HTTP 200?"}
    E -- "Sim" --> H["Exibir HomeView"]
    E -- "Não" --> F["Limpar token local"] --> L

    L --> M{"Ação do usuário"}
    M -- "Entrar" --> N["POST /auth/login"]
    M -- "Criar conta" --> O["POST /auth/register"]
    N --> P{"Sucesso 200/201?"}
    O --> P
    P -- "Não" --> Q["Exibir erro de validação/credencial"] --> L
    P -- "Sim" --> R["Salvar token no AuthStorage"] --> H

    H --> S["Requisições autenticadas na API"]
    S --> T{"Resposta HTTP 401?"}
    T -- "Não" --> H
    T -- "Sim" --> U["ApiClient dispara onUnauthorized -> SessionController.expired()"]
    U --> F
```

### 5.2 Cadastro de Motocicleta e Geração do Plano Inicial

```mermaid
flowchart TD
    A["Usuário aciona Adicionar moto"] --> B["PopularMotorcyclesView (Top 10 out/2026)"]
    B --> C["Selecionar modelo"] --> D["MotorcycleFormView"]
    D --> E["Preencher ano, km, versão, uso, histórico e alertas"]
    E --> F{"Validação local OK?"}
    F -- "Não" --> G["Exibir SnackBar com campo inválido"] --> D
    F -- "Sim" --> H["POST /motorcycles"]
    H --> I{"Validação na API (Top 10 + limites) OK?"}
    I -- "Não (422)" --> G
    I -- "Sim (201)" --> J["Salvar moto + registrar mileageHistory"]
    J --> K["Gerar 12 planos informativos (sourceStatus = general)"]
    K --> L{"É Honda CG 160 ano 2025?"}
    L -- "Sim" --> M["Adicionar plano oficial Honda (6.000 km / 6 meses)"]
    L -- "Não" --> N["Persistir db.json atomicamente"]
    M --> N
    N --> O["Recarregar GarageController e retornar à Home"]
```

### 5.3 Registro de Manutenção e Sincronização com o Plano

```mermaid
flowchart TD
    A["MaintenanceFormView"] --> B["Selecionar moto, categoria e plano opcional"]
    B --> C["Preencher serviço, custo, km, data e prazos opcionais"]
    C --> D["POST ou PUT /maintenances"]
    D --> E{"Registro tem planId vinculado?"}
    E -- "Não" --> Z["Persistir db.json e atualizar Home"]
    E -- "Sim" --> F["Buscar plano do usuário/moto"]
    F --> G{"Serviço é mais recente que plan.lastDate/lastKm (ou editou o atual)?"}
    G -- "Não (serviço retroativo)" --> H["Manter última realização atual do plano"]
    G -- "Sim" --> I["Atualizar plan.lastKm e plan.lastDate"]
    H --> Z
    I --> Z
```

### 5.4 Cálculo do Estado do Plano de Manutenção (`planStatus`)

```mermaid
flowchart TD
    A["Entrada: plan + bike + data local atual"] --> B{"Possui algum intervalo (km, dias ou meses)?"}
    B -- "Não" --> U["Estado: unknown (sem prazo)"]
    B -- "Sim" --> C{"Se tem intervalKm, possui lastKm? E se tem dias/meses, possui lastDate?"}
    C -- "Não" --> U
    C -- "Sim" --> D["Calcular nextKm = lastKm + intervalKm"]
    D --> E["Calcular nextDate = menor data entre lastDate + intervalDays e addCalendarMonths(lastDate, intervalMonths)"]
    E --> F{"bike.mileage >= nextKm OU nextDate <= hoje?"}
    F -- "Sim" --> O["Estado: overdue (Prazo ultrapassado)"]
    F -- "Não" --> G{"Faltam <= bike.alertKm OU <= bike.alertDays?"}
    G -- "Sim" --> P["Estado: upcoming (Próximo prazo)"]
    G -- "Não" --> K["Estado: ok (Em dia pelo histórico)"]
```

### 5.5 Inspeção Pré-Pilotagem com Fila Offline

```mermaid
flowchart TD
    A["Abrir InspectionView (7 itens)"] --> B["Informar km, marcar status e observações"]
    B --> C{"Modo escolhido"}
    C -- "Registrar inspeção" --> D["POST /inspections"]
    D --> E{"API respondeu 201?"}
    E -- "Sim" --> F["Inspeção salva no servidor"]
    E -- "Não" --> G["Exibir erro e sugerir rascunho offline"] --> B
    C -- "Salvar rascunho offline" --> H["Gravar na InspectionDraftQueue (FlutterSecureStorage)"]
    H --> I["Usuário clica em Enviar rascunhos offline"]
    I --> J["Iterar fila enviando POST /inspections"]
    J --> K{"Item enviado com sucesso?"}
    K -- "Sim" --> L["Incrementar enviados e avançar"]
    K -- "Não" --> M["Parar fila mantendo pendentes"]
    L --> N["Salvar apenas itens restantes na fila e recarregar lista"]
    M --> N
```

### 5.6 Cálculo de Consumo Médio de Combustível

```mermaid
flowchart TD
    A["Lista de abastecimentos da moto"] --> B["Ordenar por odômetro crescente"]
    B --> C["Inicializar totalKm = 0, totalLitros = 0, acumLitros = 0, lastFullKm = null"]
    C --> D["Para cada registro"]
    D --> E["acumLitros += registro.liters"]
    E --> F{"registro.fullTank == true?"}
    F -- "Não (parcial)" --> D
    F -- "Sim (tanque cheio)" --> G{"lastFullKm != null e km > lastFullKm?"}
    G -- "Sim" --> H["totalKm += km - lastFullKm; totalLitros += acumLitros"]
    G -- "Não" --> I["Definir ponto inicial"]
    H --> J["lastFullKm = km; acumLitros = 0"]
    I --> J
    J --> D
    D -- "Fim da lista" --> K{"totalLitros > 0?"}
    K -- "Sim" --> L["Retornar totalKm / totalLitros (km/L)"]
    K -- "Não" --> M["Retornar null (Consumo ainda indisponível)"]
```

---

## 6. Wireframes das Telas

### 6.1 Login e Cadastro (`LoginView`)

```text
+-----------------------------------------------+
|                                               |
|                  [  (moto)  ]                 |
|                   MotoCare                    |
|           Sua moto sempre em dia.             |
|                                               |
|  [ Nome completo (apenas no modo cadastro) ]  |
|  [ E-mail: demo@motocare.app               ]  |
|  [ Senha:  ******          (olho)          ]  |
|  [ ==== Força da senha (no cadastro) ===== ]  |
|                                               |
|  [         Entrar  -->  (Primário)         ]  |
|               Criar minha conta               |
|                                               |
|  +-----------------------------------------+  |
|  | (i) Acesso de demonstração              |  |
|  |     demo@motocare.app • senha 123456    |  |
|  |     API: http://localhost:8080          |  |
|  +-----------------------------------------+  |
+-----------------------------------------------+
```

### 6.2 Dashboard Principal (`HomeView` — Aba Início)

```text
+-----------------------------------------------+
| MotoCare                       [Apps][Ref][U] |
+-----------------------------------------------+
| Olá, Piloto!                                  |
| Sua moto em dia, sem surpresas.               |
|                                               |
| [v Motocicleta em foco: Honda CG 160 Titan ]  |
|                                               |
| +===========================================+ |
| | (moto) MINHA MOTO                         | |
| |        Honda CG 160 Titan                 | |
| |        2025  •  ABC1D23                   | |
| |                                           | |
| | 23.000 km                                 | |
| | Quilometragem atual      [ Atualizar km ] | |
| +===========================================+ |
|                                               |
| +-------------------------------------------+ |
| | [!] 1 serviço(s) com prazo vencido      > | |
| |     Alertas com 500 km / 15 dias          | |
| +-------------------------------------------+ |
| +-------------------------------------------+ |
| | [S] Inspeção e segurança                > | |
| |     Checklist, manuais e recalls          | |
| +-------------------------------------------+ |
|                                               |
| +-------------+ +-------------+ +-----------+ |
| | Total inv.  | | Este mês    | | Serviços  | |
| | R$ 1.250,00 | | R$ 180,00   | | 6         | |
| +-------------+ +-------------+ +-----------+ |
|                                               |
| Próximas revisões              [Novo serviço] |
| +-------------------------------------------+ |
| | (!) Troca de óleo                       > | |
| |     Revisão próxima • Faltam 300 km       | |
| +-------------------------------------------+ |
|                                               |
| Últimas manutenções           [Ver histórico] |
| +-------------------------------------------+ |
| | [o] Revisão 22.000 km          R$ 180,00  | |
| +-------------------------------------------+ |
+-----------------------------------------------+
| [Início] [Garagem] [Serviços] [Relat.] [Rec.] |
+-----------------------------------------------+
```

### 6.3 Catálogo Top 10 e Cadastro de Moto (`PopularMotorcyclesView` + `MotorcycleFormView`)

```text
+-----------------------------------------------+   +-----------------------------------------------+
| <- Motos mais vendidas                        |   | <- Adicionar à garagem                        |
+-----------------------------------------------+   +-----------------------------------------------+
| Qual é a sua moto?                            |   | Modelo da motocicleta                         |
| Selecione um dos 10 modelos (out/2026).       |   | [v Honda CG 160                             ] |
|                                               |   |                                               |
| [ (lupa) Buscar modelo: Honda, Yamaha...    ] |   | [ Ano * : 2025                              ] |
|                                               |   | [ Quilometragem atual * : 23000             ] |
| +-------------------------------------------+ |   | [ Placa (opcional) : ABC1D23                ] |
| | (1º) Honda CG 160                       > | |   | [ Observações (opcional)                    ] |
| +-------------------------------------------+ |   |                                               |
| | (2º) Honda Pop 110i                     > | |   | Seu perfil de manutenção                      |
| +-------------------------------------------+ |   | [ Versão : Titan                            ] |
| | (3º) Honda Biz                          > | |   | [v Tipo de uso : Urbano                     ] |
| +-------------------------------------------+ |   | [v Histórico : Desconheço o histórico       ] |
| | (4º) Honda NXR 160 Bros                 > | |   | [ Rodagem mensal estimada (km) : 1500       ] |
| +-------------------------------------------+ |   | [ Avisar com quantos km? : 500              ] |
| | ... até (10º) Yamaha Fazer 150          > | |   | [ Avisar com quantos dias? : 15             ] |
| +-------------------------------------------+ |   | [        Adicionar à garagem                ] |
+-----------------------------------------------+   +-----------------------------------------------+
```

### 6.4 Formulário de Manutenção (`MaintenanceFormView`) e Relatórios (`HomeView` — Relatórios)

```text
+-----------------------------------------------+   +-----------------------------------------------+
| <- Nova manutenção                            |   | Relatórios                     [Apps][Ref][U] |
+-----------------------------------------------+   +-----------------------------------------------+
| [v Motocicleta : Honda CG 160 • ABC1D23     ] |   | Relatórios de custos                          |
| [v Categoria   : Revisão                    ] |   | Somente serviços registrados por você.        |
| [v Vincular ao plano : Revisão CG 160 2025  ] |   |                                               |
|                                               |   | +--------------------+ +--------------------+ |
| [ Serviço realizado * : Revisão 22 mil km   ] |   | | Total gasto        | | Média por serviço  | |
| [ Descrição           : Óleo + filtros      ] |   | | R$ 1.250,00        | | R$ 208,33          | |
| [ Custo (R$) *        : 180,00              ] |   | +--------------------+ +--------------------+ |
| [ Quilometragem *     : 22000               ] |   | | Serviços realizados: 6                    | |
| [ Data da manutenção  : 01/11/2026    (cal) ] |   | +-----------------------------------------+ |
|                                               |   |                                               |
| Próxima revisão por quilometragem             |   | Gastos por categoria                          |
| [ Repetir após quantos km? : 6000           ] |   | +-------------------------------------------+ |
| [        Calcular próxima revisão           ] |   | | Pneus                          R$ 520,00  | |
| [ Repetir em qual km?      : 28000          ] |   | | [===========================            ] | |
| [ Próxima data             : 01/05/2027 (x) ] |   | +-------------------------------------------+ |
|                                               |   | | Óleo e filtros                 R$ 410,00  | |
| [           Salvar manutenção               ] |   | | [=====================                  ] | |
+-----------------------------------------------+   +-----------------------------------------------+
```

### 6.5 Central MotoCare Pro (`ProHubView` — Plano, Inspeção e Orçamentos)

```text
+-----------------------------------------------+   +-----------------------------------------------+
| <- Plano de manutenção                  [Ref] |   | <- Checklist pré-pilotagem                    |
+-----------------------------------------------+   +-----------------------------------------------+
| [+ Adicionar registro]                        |   | Honda CG 160 Titan                            |
| [!] 0 vencidos  [t] 1 próximo  [?] 11 s/hist  |   | (i) Verificação visual não substitui mecânico |
|                                               |   | [ Quilometragem : 23000                     ] |
| +-------------------------------------------+ |   |                                               |
| | (v) Revisão programada CG 160 2025      ^ | |   | +-------------------------------------------+ |
| |     Em dia pelo histórico                 | |   | | Pneus: pressão, desgaste e danos          | |
| |     Ação: Consultar plano da versão       | |   | | [v Conferido, sem problema aparente     ] | |
| |     Previsão aos 28.000 km • Até 2027-05  | |   | +-------------------------------------------+ |
| |     Fonte: Honda - comunicado CG 160 2025 | |   | | Freios: acionamento e condição            | |
| |     [Consultar fonte] [Informar prazo]    | |   | | [v Precisa de atenção                   ] | |
| +-------------------------------------------+ |   | +-------------------------------------------+ |
| | (?) Óleo do motor                       v | |   | ... (7 pontos no total)                       |
| |     Histórico desconhecido                | |   | [ Observações                               ] |
| +-------------------------------------------+ |   |                                               |
|                                               |   | [        Registrar inspeção (Online)        ] |
|           [Ver todos os recursos]             |   | [       Salvar rascunho offline             ] |
+-----------------------------------------------+   +-----------------------------------------------+
```

---

## 7. Backlog do Produto (Product Backlog)

> **Legenda de Prioridade (MoSCoW):** `Must` (essencial), `Should` (alta importância), `Could` (desejável).  
> **Legenda de Status:** `Concluído (v3.0)` = entregue e testado; `Planejado` = próximos incrementos.

| ID | Épico | História de Usuário | Prioridade | Pontos | Status |
|---|---|---|---|---|---|
| **PB-01** | EP-01 Autenticação | Como motociclista, quero criar conta e fazer login persistente para acessar meus dados com segurança entre sessões. | Must | 5 | Concluído (v3.0) |
| **PB-02** | EP-01 Autenticação | Como motociclista, quero ser desconectado automaticamente quando minha sessão expirar (HTTP 401) para evitar erros silenciosos. | Must | 2 | Concluído (v3.0) |
| **PB-03** | EP-02 Garagem | Como motociclista, quero escolher minha moto no catálogo Top 10 e informar perfil de uso e alertas para organizar minha garagem. | Must | 5 | Concluído (v3.0) |
| **PB-04** | EP-02 Garagem | Como motociclista, quero atualizar rapidamente o odômetro na tela inicial para recalcular revisões e alertas. | Must | 3 | Concluído (v3.0) |
| **PB-05** | EP-03 Manutenções | Como motociclista, quero registrar, editar, filtrar e excluir manutenções com custo e próxima revisão para manter histórico real. | Must | 8 | Concluído (v3.0) |
| **PB-06** | EP-03 Manutenções | Como motociclista, quero visualizar relatórios de custos reais por categoria para controlar quanto gasto com minha moto. | Should | 3 | Concluído (v3.0) |
| **PB-07** | EP-04 Plano Preventivo | Como motociclista, quero um plano de manutenção que marque itens sem histórico como desconhecidos e calcule prazos por km, dias e meses de calendário. | Must | 8 | Concluído (v3.0) |
| **PB-08** | EP-04 Plano Preventivo | Como motociclista, quero vincular manutenções realizadas ao plano para recalcular automaticamente o próximo vencimento sem perder o histórico em lançamentos retroativos. | Must | 5 | Concluído (v3.0) |
| **PB-09** | EP-05 Inspeção & Segurança | Como motociclista, quero fazer checklist pré-pilotagem de 7 pontos e salvar rascunhos offline quando estiver sem internet. | Should | 5 | Concluído (v3.0) |
| **PB-10** | EP-05 Inspeção & Segurança | Como motociclista, quero acessar links oficiais de manuais, consulta de recall (Senatran) e um assistente por regras para orientações rápidas. | Should | 5 | Concluído (v3.0) |
| **PB-11** | EP-06 Gestão Financeira | Como motociclista, quero registrar abastecimentos com tanque cheio para acompanhar meu consumo médio (km/L) e gastos com combustível. | Should | 5 | Concluído (v3.0) |
| **PB-12** | EP-06 Gestão Financeira | Como motociclista, quero cadastrar e comparar orçamentos de oficinas (peças, mão de obra e garantia) ordenados pelo menor valor total. | Should | 5 | Concluído (v3.0) |
| **PB-13** | EP-06 Gestão Financeira | Como motociclista, quero catalogar códigos de peças de referência e anexar fotos de comprovantes para consulta futura. | Could | 5 | Concluído (v3.0) |
| **PB-14** | EP-07 Relatórios | Como motociclista, quero exportar um relatório em PDF sem placa nem fotos pessoais para impressão ou revenda da moto. | Should | 5 | Concluído (v3.0) |
| **PB-15** | EP-08 Qualidade & Evolução | Como motociclista, quero que as telas Pro sigam o mesmo Design System da aplicação principal para uma experiência visual consistente. | Should | 5 | Planejado |
| **PB-16** | EP-08 Qualidade & Evolução | Como motociclista, quero que o PDF suporte acentuação completa (fonte TTF Unicode) sem descaracterizar nomes de serviços. | Should | 3 | Planejado |
| **PB-17** | EP-08 Qualidade & Evolução | Como administrador/desenvolvedor, quero armazenar imagens em disco e migrar o banco JSON para SQLite para escalar com desempenho e integridade. | Must | 8 | Planejado |
| **PB-18** | EP-08 Qualidade & Evolução | Como motociclista, quero visualizar gráfico de evolução de odômetro (`mileageHistory`) e receber notificações locais de revisão próxima. | Could | 8 | Planejado |
| **PB-19** | EP-08 Qualidade & Evolução | Como desenvolvedor, quero cobrir fluxos críticos com testes de widget/integração e migrar os imports de Material para `material_ui` (Flutter 3.50+). | Should | 5 | Planejado |

---

## 8. Backlog Refinado

### 8.1 Definição de Pronto (Definition of Done — DoD)

Um item do backlog só é considerado **Pronto** quando:
1. Código implementado seguindo lints (`flutter analyze --no-fatal-infos` sem erros/warnings e `node --check` sem erros).
2. Regras de negócio cobertas por testes unitários/integrados (`flutter test` e `npm test` passando 100%).
3. Isolamento multiusuário validado em qualquer rota de API nova ou alterada.
4. Mensagens de erro amigáveis e estados de carregamento/vazio tratados na UI.
5. Documentação atualizada caso contratos de API ou fluxo de execução mudem.

---

### 8.2 Sprint 1 — Estabilização, Padronização Visual e PDF Unicode (13 pts)

#### Item Refinado `PB-15`: Padronizar telas Pro com `carteira_design_system` (5 pts)
- **Objetivo:** Substituir `Scaffold`, `FilledButton`, `TextField` e espaçamentos manuais em `lib/scenes/pro/` por `AppScaffold`, `AppButton`, `AppTextField`, `Gap`, `SectionHeader` e `StateView`.
- **Critérios de Aceite (Gherkin):**
  - **Dado** que o usuário navega da Home para qualquer tela da Central Pro (`ProHubView`, `ProFormView`, `InspectionView`, `FileCaptureView`),  
    **Quando** a tela é renderizada nos modos claro e escuro,  
    **Então** a barra superior, cartões, botões, campos de entrada e espaçamentos devem utilizar os tokens e componentes de `carteira_design_system`.
- **Tarefas Técnicas:**
  - Extrair cada seção de `ProHubView` (hoje com 10 seções em um arquivo) para widgets dedicados em `lib/scenes/pro/sections/`.
  - Criar modelos tipados (`PlanItem`, `InspectionRecord`, `FuelRecord`, `QuoteRecord`, `PartReference`, `StoredFile`) substituindo `RecordMap`.
  - Aplicar `dart format` em todo o diretório `lib/scenes/pro/`.

#### Item Refinado `PB-16`: Suporte completo a acentuação e UTF-8 no PDF (3 pts)
- **Objetivo:** Embutir fonte TTF Unicode (ex.: `Roboto` ou `NotoSans`) nos assets do app para que `pw.Document` renderize acentos e `ç` em rótulos fixos e dados digitados pelo usuário.
- **Critérios de Aceite:**
  - **Dado** que a moto possui manutenções com títulos contendo acentos (ex.: `"Revisão — troca de óleo e pastilhas"`),  
    **Quando** o usuário gera o relatório em PDF,  
    **Então** o documento deve ser gerado sem exceções e exibir todos os caracteres acentuados corretamente, mantendo a omissão de placa e fotos pessoais.
- **Tarefas Técnicas:**
  - Adicionar fontes TTF em `assets/fonts/` e declará-las no `pubspec.yaml`.
  - Configurar `pw.ThemeData.withFont(base: ..., bold: ...)` em `_exportPdf()`.
  - Criar teste unitário gerando os bytes do PDF com textos acentuados.

#### Item Refinado `PB-19`: Cobertura de testes de widget e migração `material_ui` (5 pts)
- **Objetivo:** Adicionar testes de widget para `LoginView`, `HomeView` (estado vazio e com moto) e `PopularMotorcyclesView`, e avaliar migração de `package:flutter/material.dart` para `package:material_ui/material_ui.dart` (eliminando os 27 avisos `info` do Flutter 3.50).
- **Critérios de Aceite:**
  - **Dado** a execução de `flutter test`,  
    **Quando** os novos testes de widget são rodados com cliente HTTP mockado,  
    **Então** o fluxo login → garagem vazia → escolha de modelo Top 10 deve ser validado sem depender de servidor externo.

---

### 8.3 Sprint 2 — Escalabilidade de Persistência e Segurança da API (8 pts)

#### Item Refinado `PB-17`: Migração de persistência para SQLite + uploads em disco (8 pts)
- **Objetivo:** Eliminar o gargalo de reescrever todo o `db.json` (com imagens Base64 dentro) a cada mutação na API.
- **Critérios de Aceite:**
  - **Dado** que o usuário envia 50 comprovantes de 500 KB cada,  
    **Quando** realiza novas operações de login ou manutenção,  
    **Então** o tempo de resposta da API deve permanecer abaixo de 100 ms e os binários das imagens devem ficar isolados em `server/data/uploads/` (com metadados no banco).
  - **Dado** uma tentativa de enviar arquivo malicioso renomeado para `.jpg`,  
    **Quando** `POST /files` processa o upload,  
    **Então** o servidor deve validar os *magic bytes* reais (JPEG/PNG/WebP) e rejeitar arquivos inválidos com HTTP `422`.
- **Tarefas Técnicas:**
  - Substituir `db.json` por `node:sqlite` (nativo no Node 22+) ou `better-sqlite3` com migração automática de dados existentes.
  - Salvar arquivos enviados em `server/data/uploads/<file_id>.<ext>` com validação de assinatura binária.
  - Migrar `pbkdf2Sync` para `crypto.pbkdf2` assíncrono + adicionar rate limiting simples por IP nas rotas `/auth/login` e `/auth/register`.

---

### 8.4 Sprint 3 — Evolução Funcional para o Motociclista (8 pts)

#### Item Refinado `PB-18`: Histórico de Odômetro (`mileageHistory`) e Notificações Locais (8 pts)
- **Objetivo:** Expor o histórico de quilometragem já coletado pelo backend (`GET /mileage-history?motorcycleId=...`) em gráfico na aba Relatórios e oferecer lembretes locais configuráveis no dispositivo.
- **Critérios de Aceite:**
  - **Dado** que o usuário atualizou o odômetro da moto em 3 datas distintas,  
    **Quando** abre a aba **Relatórios**,  
    **Então** deve visualizar a evolução da quilometragem e a média real de km/mês calculada a partir dos registros (com opção de comparar com a estimativa declarada).
  - **Dado** que um item do plano atinge estado `upcoming` ou `overdue`,  
    **Quando** o app sincroniza os dados,  
    **Então** pode agendar notificação local (em Android/iOS) respeitando permissão explícita do usuário.

---

## 9. Sugestões de Padrões de Projeto e Evolução Arquitetural

Abaixo estão padrões de projeto diretamente aplicáveis aos pontos reais identificados no código do MotoCare:

### 9.1 MVVM + Command Pattern (Frontend Flutter)
- **Problema atual:** [`home_view.dart`](../lib/scenes/home/home_view.dart) (600+ linhas) e [`pro_hub_view.dart`](../lib/scenes/pro/pro_hub_view.dart) misturam estado assíncrono (`busy`, `error`, `setState`), chamadas de navegação, formatação e construção de várias telas no mesmo `StatefulWidget`.
- **Padrão sugerido:** **MVVM** combinado com **Command Pattern** (encapsulando execução assíncrona, estado `running`/`error` e prevenção de duplo clique — conceito já previsto nos comentários do próprio `AppButton` em `packages/design_system`).
- **Benefício:** Views passam a ser puramente declarativas, e toda a lógica de tela torna-se testável em testes unitários sem precisar subir a árvore de widgets.

### 9.2 Repository + Typed Models / DTO Pattern (Módulo Pro)
- **Problema atual:** Todo o módulo Pro (`plans`, `inspections`, `fuels`, `quotes`, `parts`, `files`) usa `Map<String, dynamic>` (`RecordMap`), o que causou o bug de colisão da chave `'title'` nos orçamentos e exige casts manuais (`as num`, `as List`) espalhados pelas views.
- **Padrão sugerido:** **Repository Pattern** retornando **Modelos/DTOs imutáveis tipados** (`PlanItem`, `FuelEntry`, `WorkshopQuote`, `PartItem`, `InspectionEntry`, `AttachmentMeta`), seguindo o mesmo padrão já adotado em `Motorcycle` e `MaintenanceRecord`.
- **Benefício:** Segurança de tipos em tempo de compilação, autocomplete na IDE e eliminação de erros de chave em runtime.

### 9.3 Strategy Pattern (Assistente, Alertas e Persistência)
- **Problema atual:**
  - No backend (`advanced.js`), o assistente por regras está acoplado diretamente na rota `POST /assistant`.
  - A persistência está acoplada diretamente a `fs.readFileSync`/`writeFileSync` em `server.js`.
- **Padrão sugerido:** **Strategy Pattern**:
  - `AssistantStrategy`: implementação `LocalRulesAssistant` (atual) e futura `LlmAssistant` com a mesma interface `answer(context, question)`.
  - `StorageAdapter`: interface comum (`find`, `insert`, `update`, `delete`) com implementações `JsonFileStorage` (acadêmica) e `SqliteStorage` (evolução), sem alterar nenhuma regra de negócio das rotas.
  - `DueEvaluatorStrategy`: unificar o cálculo de vencimentos (km, dias e meses) em um serviço único compartilhado entre manutenções e planos.

### 9.4 Decorator / Interceptor Pattern no `ApiClient`
- **Problema atual:** `ApiClient._send()` concentra montagem de headers, Bearer token, timeout, detecção de `401`, parse de JSON e tradução de erros em um único método.
- **Padrão sugerido:** **Interceptor / Chain of Responsibility** (ou `http.BaseClient` decorado):
  - `AuthClientDecorator`: injeta automaticamente `Authorization: Bearer` e trata `401`.
  - `LoggingClientDecorator` (apenas em debug): registra tempo e status das requisições.
- **Benefício:** Facilita testes unitários, manutenção e futuras políticas como refresh token ou retry com backoff.

### 9.5 Factory Pattern para Planos de Manutenção por Modelo/Ano
- **Problema atual:** `initialPlans()` em [`advanced.js`](../server/advanced.js) usa um `if` direto (`bike.brand === 'Honda' && bike.model === 'CG 160' && bike.year === 2025`). Ao adicionar planos oficiais verificados para os outros 9 modelos e múltiplos anos/versões, esse bloco crescerá de forma desordenada.
- **Padrão sugerido:** **Factory Method / Registry Pattern** carregando definições declarativas por `marca/modelo/ano/versão` (ex.: arquivos JSON versionados com `sourceUrl` e `verifiedAt`), mantendo o fallback automático para o checklist genérico `'general'` quando a versão exata não estiver catalogada.

### 9.6 Outbox / Offline Queue Pattern (Evolução do Offline)
- **Problema atual:** `InspectionDraftQueue` só suporta rascunhos de inspeção, salva como JSON inteiro em `FlutterSecureStorage` (que tem limites pequenos em algumas plataformas e não é ideal para filas grandes) e interrompe a sincronização no primeiro erro sem idempotência.
- **Padrão sugerido:** **Outbox Pattern** com:
  - Identificador único gerado no cliente (`clientMutationId` / UUID) para garantir **idempotência** no servidor (evitando registros duplicados caso a rede caia após o `POST`).
  - Persistência da fila em armazenamento estruturado local (ex.: SQLite/Drift) suportando também abastecimentos e manutenções offline.

### 9.7 Arquitetura em Camadas no Backend (Router → Controller → Service → Repository)
- **Problema atual:** `server.js` (225 linhas) e `advanced.js` (178 linhas) concentram roteamento, validação, regra de negócio, criptografia e acesso a disco nos mesmos arquivos.
- **Padrão sugerido:** Modularização por responsabilidade:
  ```text
  server/
  ├── app.js                  # Composição do servidor HTTP e middlewares (CORS, JSON, Auth)
  ├── routes/                 # Mapeamento de rotas HTTP
  ├── services/               # Regras de negócio (PlanService, MaintenanceService, AssistantService)
  ├── repositories/           # Acesso ao banco (JSON ou SQLite) e uploads em disco
  └── validators/             # Schemas declarativos de validação de entrada
  ```
- **Benefício:** Código mais legível, fácil de testar unitariamente sem precisar subir porta HTTP para cada regra simples e pronto para crescer com segurança.
