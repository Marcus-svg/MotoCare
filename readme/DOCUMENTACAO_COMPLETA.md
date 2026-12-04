# MotoCare Pro 3.0 — Documentação Completa do Projeto

> **Projeto:** MotoCare Pro 3.0 (Mobile II)  
> **Stack:** Flutter / Dart (`^3.13.1`) + `carteira_design_system` + Tema/Componentes TFT Dark (`lib/theme/`, `lib/ui/`) + API REST Node.js (`>=20`, sem dependências externas)  
> **Versão do aplicativo:** `3.0.0+3`  
> **Escopo:** Aplicação acadêmica funcional para gestão de manutenções, planos preventivos, evolução de odômetro, inspeções pré-pilotagem, abastecimentos, orçamentos, peças de referência, comprovantes e relatórios em PDF para motociclistas no Brasil.  
> **Aviso importante:** O MotoCare **não** é um sistema de diagnóstico mecânico, **não** substitui o manual oficial do fabricante e **não** utiliza IA generativa nem OCR automático.

---

## Sumário

1. [Visão Geral, Estética TFT e Arquitetura](#1-visão-geral-estética-tft-e-arquitetura)
2. [Como Rodar o Projeto](#2-como-rodar-o-projeto)
3. [Requisitos do Sistema (RF, RNF e Regras de Negócio)](#3-requisitos-do-sistema)
4. [Casos de Uso](#4-casos-de-uso)
5. [Fluxogramas](#5-fluxogramas)
6. [Wireframes das Telas](#6-wireframes-das-telas)
7. [Backlog do Produto (Product Backlog)](#7-backlog-do-produto-product-backlog)
8. [Backlog Refinado (Histórias, Critérios de Aceite e Sprints)](#8-backlog-refinado)
9. [Sugestões de Padrões de Projeto e Evolução Arquitetural](#9-sugestões-de-padrões-de-projeto-e-evolução-arquitetural)

---

## 1. Visão Geral, Estética TFT e Arquitetura

O **MotoCare Pro 3.0** centraliza o cuidado com motocicletas com estética **Dark Mode inspirada em painéis TFT** — fundo `#0F1115`, cards `#1A1D24` com borda sutil `#2A2E39`, destaque `#FF5722`, textos `#F8FAFC` / `#94A3B8`, números tabulares (`FontFeature.tabularFigures()`) em todos os instrumentos/valores e áreas de toque mínimas de `44px`.

Sem inventar prazos de fábrica: quando o motociclista ainda não informou histórico ou intervalo do manual, o sistema mantém o item como **Sem histórico (`unknown`)**, evitando falsas sensações de segurança.

### 1.1 Estrutura de Diretórios

```text
MotoCare_Flutter_API_Completo/
├── .vscode/launch.json                 # Configurações de execução no VS Code
└── MotoCare/
    ├── lib/
    │   ├── main.dart                   # Inicialização do app, tema TFT Dark e sessão
    │   ├── theme/
    │   │   └── motocare_theme.dart     # Paleta TFT, ThemeExtension e estilos tabulares
    │   ├── ui/
    │   │   ├── tft_ui.dart             # Barrel de exportação de tema e componentes TFT
    │   │   └── components/             # TftCard, TftOdometerCluster, StatusBadge, MetricTile,
    │   │                               # MaintenanceAlertCard, FilterPillBar, QuickActionSheet,
    │   │                               # OdometerUpdateSheet, GarageSwitcherSheet
    │   ├── catalog/                    # Catálogo Brasil (21 marcas, 185 modelos) + busca/filtro
    │   ├── core/                       # ApiClient (com 401), AuthStorage, SessionController,
    │   │                               # GarageController, repositórios, formatadores e insights
    │   ├── models/                     # Motorcycle e MaintenanceRecord
    │   └── scenes/
    │       ├── login/                  # MVVM + Factory (LoginViewModel, LoginFactory, LoginView)
    │       ├── home/                   # MVVM + Coordinator + Factory (4 abas TFT)
    │       ├── catalog/                # MVVM + Factory (185 modelos / 21 marcas + manual)
    │       ├── motorcycles/            # MVVM + Factory (Formulário + Ficha com odômetro)
    │       ├── maintenance/            # MVVM + Factory (Manutenção vinculada ao plano)
    │       └── pro/                    # MVVM + Factory (Inspeção, Abastecimento, Orçamentos,
    │                                   # Peças, Comprovantes, Segurança, Assistente e PDF)
    ├── packages/design_system/         # Pacote original carteira_design_system preservado
    ├── server/
    │   ├── server.js                   # API REST principal (auth, motos, manutenções, dashboard)
    │   ├── advanced.js                 # Planos, mileage-history, inspeções, combustível,
    │   │                               # orçamentos, peças, arquivos, 18 links oficiais e assistente
    │   ├── popular_models.json         # Catálogo Brasil (185 modelos de 21 marcas)
    │   ├── data/db.json                # Banco local em JSON (criado/mantido localmente)
    │   ├── limpar_exemplos.js          # Script utilitário de limpeza segura de dados antigos
    │   ├── smoke_test.js               # Testes integrados do núcleo da API
    │   └── advanced_test.js            # Testes integrados dos recursos Pro e mileage-history
    ├── test/                           # 15 testes Flutter (unitários + testes de widget TFT)
    ├── readme/                         # Documentação completa do projeto
    ├── ROTEIRO_APRESENTACAO.md         # Roteiro de apresentação (4 minutos)
    ├── INICIAR_SERVIDOR.bat            # Atalho Windows para subir a API Node.js
    ├── INICIAR_APP_CHROME.bat          # Atalho Windows para rodar Flutter no Chrome
    └── INICIAR_APP_EDGE.bat            # Atalho Windows para rodar Flutter no Edge
```

### 1.2 Mapa de Endpoints da API REST

| Método | Rota | Autenticação | Finalidade |
|---|---|---|---|
| `GET` | `/health` | Pública | Healthcheck do servidor (`status`, `app`, `version`) |
| `GET` | `/motorcycle-models` | Pública | Catálogo completo Brasil (185 modelos, 21 marcas) |
| `POST` | `/auth/register` | Pública | Criação de conta e emissão de token Bearer |
| `POST` | `/auth/login` | Pública | Autenticação por e-mail/senha e emissão de token |
| `POST` | `/auth/logout` | Bearer | Revogação do token atual |
| `GET` | `/me` | Bearer | Retorna dados do usuário autenticado |
| `GET / POST` | `/motorcycles` | Bearer | Lista ou cadastra qualquer moto (catálogo ou manual) e gera planos iniciais |
| `GET / PUT / DELETE` | `/motorcycles/:id` | Bearer | Consulta, edita (registra `mileageHistory` quando km sobe) ou exclui em cascata |
| `GET / POST` | `/maintenances` | Bearer | Lista ou registra manutenção (sincroniza plano respeitando cronologia) |
| `GET / PUT / DELETE` | `/maintenances/:id` | Bearer | Consulta, edita ou exclui manutenção (recompõe plano vinculado) |
| `GET` | `/dashboard` | Bearer | Resumo consolidado de custos e alertas respeitando `alertKm`/`alertDays` |
| `GET` | `/maintenance-guide` | Bearer | Checklist informativo, link oficial da fabricante (18 marcas), Senatran e planos |
| `GET` | `/mileage-history` | Bearer | Histórico cronológico de leituras de odômetro por `motorcycleId` |
| `POST` | `/assistant` | Bearer | Assistente orientativo por regras locais (`regras_locais`) |
| `GET / POST / PUT / DELETE` | `/plans`, `/inspections`, `/fuels`, `/quotes`, `/parts`, `/files` | Bearer | CRUD completo dos módulos Pro por `motorcycleId` |

---

## 2. Como Rodar o Projeto

### 2.1 Pré-requisitos

- **Node.js 20+** (`node --version`)
- **Flutter SDK 3.47+ / Dart 3.13+** (`flutter --version`)
- **Google Chrome** ou **Microsoft Edge** (Web) ou **Android Studio / Emulador Android** (Mobile)
- Conexão com a internet na primeira execução para `flutter pub get`

> **Observação:** O servidor Node.js não tem dependências NPM externas; **não é necessário rodar `npm install`**.

### 2.2 Modo Rápido no Windows (scripts `.bat`)

1. Abra a pasta `C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare`.
2. Execute **`INICIAR_SERVIDOR.bat`** (mantenha aberto — API em `http://localhost:8080`).
3. Execute **`INICIAR_APP_CHROME.bat`** (ou **`INICIAR_APP_EDGE.bat`**).

### 2.3 Modo Manual (PowerShell)

```powershell
# Terminal 1 — API REST Node.js
cd "C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare\server"
node server.js
```

```powershell
# Terminal 2 — Aplicativo Flutter
cd "C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare"
flutter pub get
flutter run -d chrome
```

| Ambiente | Comando | URL padrão |
|---|---|---|
| Chrome / Edge / Desktop | `flutter run -d chrome` | `http://localhost:8080` |
| Emulador Android | `flutter run -d <emulator-id>` | `http://10.0.2.2:8080` (automático) |
| Celular físico na rede local | `flutter run --dart-define=API_BASE_URL=http://<IP_DO_PC>:8080` | IP informado |

### 2.4 Credenciais de Demonstração

- **E-mail:** `demo@motocare.app`
- **Senha:** `123456`
- Na tela de login, tocar no card **Acesso de demonstração** preenche os campos automaticamente.

### 2.5 Testes e Análise Estática

```powershell
# Testes da API Node.js (rodam em diretório temporário isolado, sem alterar db.json)
cd "C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare\server"
npm test

# Testes unitários e de widget do Flutter
cd "C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare"
flutter test

# Análise estática Flutter (0 erros e 0 warnings)
flutter analyze --no-fatal-infos
```

### 2.6 Solução de Problemas Comuns

- **Porta 8080 ocupada:** verifique com `netstat -ano | findstr :8080` antes de iniciar outra instância da API.
- **Preservação de dados:** faça backup de `MotoCare/server/data/db.json` antes de mover ou atualizar a pasta.

---

## 3. Requisitos do Sistema

### 3.1 Requisitos Funcionais (RF)

| ID | Módulo | Descrição |
|---|---|---|
| **RF-01** | Autenticação | Permitir cadastro de usuário com nome (≥ 2 caracteres), e-mail válido e senha (≥ 6 caracteres). |
| **RF-02** | Autenticação | Permitir login por e-mail/senha com token Bearer persistido com segurança (`AuthStorage`) e `AutofillGroup`. |
| **RF-03** | Autenticação | Restaurar sessão automaticamente (`GET /me`), permitir logout e encerrar sessão automaticamente ao receber HTTP `401`. |
| **RF-04** | Catálogo Brasil | Disponibilizar catálogo pesquisável com **185 modelos de 21 marcas no Brasil**, filtro por marca e categoria/cilindrada, além de opção para **digitar qualquer outro modelo manualmente**. |
| **RF-05** | Garagem e Ficha | Permitir cadastrar, alternar pelo seletor no topo (`GarageSwitcherSheet`), editar, excluir e abrir a **Ficha da Moto** com perfil completo, evolução do odômetro e links oficiais da marca/Senatran. |
| **RF-06** | Odômetro | Permitir atualização rápida do odômetro via Bottom Sheet (`+50`, `+100`, `+500 km` ou valor manual ≥ atual), animando o painel TFT e gravando `mileageHistory`. |
| **RF-07** | Manutenções | Permitir cadastrar, consultar detalhes (Bottom Sheet), editar, buscar por texto, filtrar por categoria e excluir manutenções, com vínculo opcional ao plano preventivo. |
| **RF-08** | Manutenções | Fornecer calculadora auxiliar de próxima quilometragem (`km do serviço + intervalo informado`). |
| **RF-09** | Alertas | Exibir alertas de revisão próxima ou vencida respeitando `alertKm` e `alertDays` de cada moto, sem contagem duplicada entre plano e serviço vinculado. |
| **RF-10** | Gastos | Exibir na aba **Gastos** o **custo total combinado (Manutenção + Combustível)**, total mensal, média por serviço, **média de consumo (km/L)** e barras proporcionais por categoria (`CategoryBar`). |
| **RF-11** | Plano Preventivo | Gerar automaticamente 12 itens informativos de inspeção ao cadastrar uma moto (mais referência oficial Honda para CG 160 ano 2025). |
| **RF-12** | Plano Preventivo | Permitir filtrar itens na aba **Manutenções** por estado (`Todos`, `Vencidos`, `Próximos`, `Sem histórico`, `Em dia`), ordenar por urgência, consultar manual oficial, editar prazos (inclusive limpar data opcional) e iniciar **Registrar serviço** já pré-vinculado ao item. |
| **RF-13** | Plano Preventivo | Calcular estado (`unknown`, `ok`, `upcoming`, `overdue`), próxima km, próxima data (`dd/MM/yyyy`) e estimativa em meses pela rodagem declarada. |
| **RF-14** | Vínculo Plano | Atualizar `lastKm` e `lastDate` do plano ao criar, editar ou excluir manutenções vinculadas, sem sobrescrever realizações mais recentes com lançamentos retroativos. |
| **RF-15** | Inspeção | Permitir checklist pré-pilotagem de 7 pontos (`ok`, `attention`, `unknown`), histórico e exclusão. |
| **RF-16** | Offline Parcial | Salvar rascunhos de inspeção no dispositivo (`InspectionDraftQueue`) e sincronizar manualmente com a API. |
| **RF-17** | Abastecimento | Registrar, editar e excluir abastecimentos e calcular média real `km/L` entre tanques cheios. |
| **RF-18** | Orçamentos | Cadastrar, editar, excluir e comparar orçamentos de oficinas ordenados do menor para o maior total. |
| **RF-19** | Peças | Manter catálogo pessoal de códigos de peças com confirmação manual de compatibilidade. |
| **RF-20** | Comprovantes | Anexar fotos (JPG, PNG, WebP até ~540 KB), visualizar sob demanda e excluir. |
| **RF-21** | Segurança e Manuais | Fornecer links HTTPS oficiais de manuais para **18 fabricantes no Brasil** e consulta de recall na Senatran. |
| **RF-22** | Assistente | Responder dúvidas simples via regras locais com contexto da moto, odômetro e plano, mais aviso de segurança. |
| **RF-23** | Exportação PDF | Gerar/imprimir relatório A4 em PDF omitindo placa e fotos pessoais. |

### 3.2 Requisitos Não Funcionais (RNF)

| ID | Categoria | Descrição |
|---|---|---|
| **RNF-01** | Segurança | Senhas com PBKDF2-SHA256 (120.000 iterações + salt de 16 bytes + `timingSafeEqual`). |
| **RNF-02** | Segurança | Tokens Bearer (256 bits) armazenados como hash SHA-256 com TTL de 30 dias e limpeza de expirados. |
| **RNF-03** | Privacidade | Isolamento multiusuário rigoroso em todas as rotas (`userId` e posse da `motorcycleId`). |
| **RNF-04** | Segurança / Links | Links externos validados para esquema `https://` e `<queries>` configurado no Android 11+. |
| **RNF-05** | Confiabilidade | Escrita atômica em `db.json` (`tmp` + `renameSync`) e datas alinhadas no fuso local. |
| **RNF-06** | Desempenho | Timeout HTTP de 12s no app e limite de 1 MB de payload no servidor. |
| **RNF-07** | Ergonomia / UI | Estética TFT Dark (`#0F1115`, `#1A1D24`, `#2A2E39`, `#FF5722`), números tabulares, áreas de toque `≥ 44px` e `HapticFeedback`. |
| **RNF-08** | Transparência | Nenhum prazo de fábrica inventado; itens sem dados ficam em `unknown`; assistente claramente identificado como regras locais. |
| **RNF-09** | Portabilidade | Suporte a Web (Chrome/Edge), Android, iOS e Desktop com `API_BASE_URL` configurável. |
| **RNF-10** | Testabilidade | Cobertura automatizada na API (`smoke_test.js`, `advanced_test.js`) e no Flutter (testes unitários + widget tests). |

### 3.3 Regras de Negócio (RN)

- **RN-01 (Catálogo Brasil + Cadastro Livre):** O catálogo oferece 185 modelos de 21 marcas brasileiras para agilizar o cadastro, mas o usuário pode cadastrar livremente qualquer outra marca/modelo válido (marca ≥ 2 caracteres, modelo obrigatório).
- **RN-02 (Histórico Desconhecido):** Um item do plano só sai de `unknown` quando possui intervalo e última realização correspondentes.
- **RN-03 (Meses de Calendário):** Intervalos em meses usam meses exatos de calendário (`addCalendarMonths`).
- **RN-04 (Vínculo Cronológico):** Serviços retroativos não sobrescrevem realizações mais recentes; excluir o serviço mais recente recompõe o plano para o serviço anterior vinculado.
- **RN-05 (Consumo Real):** Média `km/L` calculada somente entre abastecimentos marcados como tanque cheio.
- **RN-06 (Exclusão em Cascata):** Excluir uma moto remove todos os registros vinculados (inclusive `mileageHistory`).
- **RN-07 (Privacidade no PDF):** Placa, documentos e fotos pessoais não entram no relatório PDF.
- **RN-08 (Limites de Comprovante):** Apenas JPG, PNG ou WebP até ~540 KB.

---

## 4. Casos de Uso

### 4.1 Diagrama de Casos de Uso

```mermaid
flowchart LR
    User(["Motociclista"])
    ExtManual(["Portais Oficiais das 18 Fabricantes"])
    ExtRecall(["Portal Senatran (gov.br)"])

    subgraph Auth["Autenticação e Sessão"]
        UC01["UC-01: Cadastrar Conta"]
        UC02["UC-02: Login, Sessão Persistente e Expiração 401"]
    end

    subgraph Garage["Garagem, Odômetro e Manutenções"]
        UC03["UC-03: Escolher no Catálogo Brasil ou Cadastrar Modelo Manual"]
        UC04["UC-04: Alternar Moto, Ver Ficha e Evolução de Odômetro"]
        UC05["UC-05: Registrar, Buscar, Inspecionar Detalhe e Gerenciar Manutenção"]
        UC06["UC-06: Consultar Painel TFT e Gastos Combinados"]
    end

    subgraph Pro["Recursos Preventivos e Financeiros"]
        UC07["UC-07: Gerenciar Plano Preventivo e Lançar Serviço Vinculado"]
        UC08["UC-08: Realizar Inspeção Pré-Pilotagem (Online/Offline)"]
        UC09["UC-09: Registrar Abastecimentos e Consumo km/L"]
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
    UC03 -.->|"gera planos iniciais e 1ª leitura"| UC07
    UC04 --> ExtManual
    UC04 --> ExtRecall
    UC13 --> ExtManual
    UC13 --> ExtRecall
```

### 4.2 Resumo dos Casos de Uso Principais

- **UC-01 / UC-02 (Autenticação):** Cadastro (`POST /auth/register`), login (`POST /auth/login`), restauração na abertura (`GET /me`), logout (`POST /auth/logout`) e encerramento automático em HTTP `401`.
- **UC-03 (Catálogo Brasil + Cadastro Livre):** Usuário busca por marca/modelo/categoria/cilindrada ou filtra entre 21 marcas (`PopularMotorcyclesView`), seleciona um dos 185 modelos ou toca em **Outro modelo (digitar manualmente)**, completa os dados em `MotorcycleFormView` e salva (`POST /motorcycles`).
- **UC-04 (Garagem, Ficha e Odômetro):** Pelo seletor pill no topo (`GarageSwitcherSheet`), alterna entre motos, abre a **Ficha da Moto** (`MotorcycleDetailView` com `GET /mileage-history` e links oficiais) ou atualiza o odômetro pelo `OdometerUpdateSheet` (`+50/+100/+500 km`).
- **UC-05 (Manutenções e Histórico):** Registra serviço pelo FAB **Ação rápida** ou diretamente de um card do plano (`initialPlanId`). Na aba **Histórico**, filtra por busca textual e chips de categoria, toca para abrir o **Bottom Sheet de detalhes** e escolhe `Editar` ou `Excluir`.
- **UC-06 (Painel TFT e Gastos):** Na aba **Início**, acompanha odômetro animado, barra de proximidade da próxima revisão e alertas. Na aba **Gastos**, acompanha custo total combinado (**Manutenção + Combustível**), média `km/L`, média/serviço e barras por categoria.
- **UC-07 a UC-14 (Recursos Preventivos e Financeiros):** Plano preventivo ordenado por urgência na aba **Manutenções** (com botão direto `Registrar serviço` e `Consultar manual oficial`), inspeção pré-pilotagem com fila offline, abastecimentos, orçamentos ordenados pelo menor total, peças, comprovantes em imagem, assistente por regras e exportação PDF.

---

## 5. Fluxogramas

### 5.1 Autenticação, Restauração e Expiração (HTTP 401)

```mermaid
flowchart TD
    A["Abrir App MotoCare"] --> B["SessionController.initialize()"]
    B --> C{"Token salvo em AuthStorage?"}
    C -- "Não" --> L["Exibir LoginView (TFT Dark)"]
    C -- "Sim" --> D["GET /me com Bearer token"]
    D --> E{"HTTP 200?"}
    E -- "Sim" --> H["Exibir HomeView (4 abas TFT)"]
    E -- "Não" --> F["Limpar token local"] --> L

    L --> M{"Ação do usuário"}
    M -- "Entrar" --> N["POST /auth/login"]
    M -- "Criar conta" --> O["POST /auth/register"]
    N --> P{"Sucesso 200/201?"}
    O --> P
    P -- "Não" --> Q["Exibir erro em destaque"] --> L
    P -- "Sim" --> R["Salvar token no AuthStorage"] --> H

    H --> S["Requisições autenticadas"]
    S --> T{"Resposta HTTP 401?"}
    T -- "Não" --> H
    T -- "Sim" --> U["ApiClient.onUnauthorized -> SessionController.expired()"] --> F
```

### 5.2 Cadastro de Motocicleta (Catálogo Brasil ou Manual) e Planos Iniciais

```mermaid
flowchart TD
    A["Adicionar motocicleta"] --> B["PopularMotorcyclesView (185 modelos / 21 marcas)"]
    B --> C{"Escolha do usuário"}
    C -- "Selecionou do catálogo" --> D["MotorcycleFormView (Marca e Modelo preenchidos)"]
    C -- "Outro modelo (manual)" --> E["MotorcycleFormView (Marca e Modelo livres)"]
    D --> F["Preencher versão, ano, odômetro, perfil e alertas"]
    E --> F
    F --> G["POST /motorcycles"]
    G --> H{"Validação OK?"}
    H -- "Não (422)" --> I["Exibir erro de validação"] --> F
    H -- "Sim (201)" --> J["Salvar moto + 1ª leitura em mileageHistory"]
    J --> K["Gerar 12 planos informativos com link oficial da marca"]
    K --> L{"Honda CG 160 ano 2025?"}
    L -- "Sim" --> M["Adicionar plano oficial Honda (6.000 km / 6 meses)"]
    L -- "Não" --> N["Persistir db.json e atualizar Painel TFT"]
    M --> N
```

### 5.3 Manutenção Vinculada e Cálculo de Status do Plano

```mermaid
flowchart TD
    A["Registrar/Editar/Excluir Manutenção"] --> B{"Possui planId vinculado?"}
    B -- "Não" --> Z["Persistir db.json e atualizar abas"]
    B -- "Sim" --> C{"Operação"}
    C -- "Criar / Editar" --> D{"Mais recente que plan.lastDate/lastKm (ou editou o atual)?"}
    D -- "Sim" --> E["Atualizar plan.lastKm e plan.lastDate"]
    D -- "Não (retroativo)" --> F["Preservar realização mais recente"]
    C -- "Excluir" --> G["Recompõe plano para serviço vinculado anterior ou null"]
    E --> H["Recalcular planStatus (local date + addCalendarMonths)"]
    F --> H
    G --> H
    H --> I{"Tem intervalo + histórico?"}
    I -- "Não" --> U["unknown (Sem histórico)"]
    I -- "Sim" --> J{"km >= nextKm OU data <= hoje?"}
    J -- "Sim" --> O["overdue (Vencido)"]
    J -- "Não" --> K{"Faltam <= alertKm OU <= alertDays?"}
    K -- "Sim" --> P["upcoming (Próximo prazo)"]
    K -- "Não" --> OK["ok (Em dia)"]
```

### 5.4 Inspeção Pré-Pilotagem (Online e Fila Offline)

```mermaid
flowchart TD
    A["InspectionView (7 pontos)"] --> B["Informar km, status e observações"]
    B --> C{"Destino"}
    C -- "Enviar agora" --> D["POST /inspections"]
    D --> E{"HTTP 201?"}
    E -- "Sim" --> F["Registrado no servidor"]
    E -- "Não" --> G["Sugerir rascunho offline"] --> B
    C -- "Rascunho offline" --> H["Salvar em InspectionDraftQueue"]
    H --> I["Sincronização manual (Enviar rascunhos offline)"]
    I --> J["Reenviar fila preservando apenas pendentes em caso de falha"]
```

---

## 6. Wireframes das Telas (TFT Dark Edition)

### 6.1 Painel TFT (`Início`) e Ação Rápida (`QuickActionSheet`)

```text
+-----------------------------------------------+   +-----------------------------------------------+
| [ (moto) Honda CG 160 Titan v ]      [Ref][U] |   |               ----- (handle)                  |
+-----------------------------------------------+   | AÇÃO RÁPIDA                                   |
| +===========================================+ |   | Honda CG 160 Titan                            |
| | ● 1 revisão próxima        2025 • ABC1D23 | |   |                                               |
| | Honda CG 160 Titan                        | |   | [  (build) Registrar novo serviço   (#FF5722) ] |
| |                                           | |   | [  (speed) Atualizar odômetro                 ] |
| | ODÔMETRO ATUAL                            | |   |                                               |
| | 23.450 km                                 | |   | +-------------------+  +--------------------+ |
| |                                           | |   | | (gas) Abastecer   |  | (check) Inspeção   | |
| | Troca de óleo              Faltam 350 km  | |   | +-------------------+  +--------------------+ |
| | [============================-------]     | |   +-----------------------------------------------+
| |                                           | |
| | [     (speed) Atualizar odômetro        ] | |   +-----------------------------------------------+
| +===========================================+ |   | ATUALIZAR ODÔMETRO                            |
|                                               |   | Honda CG 160 Titan • atual 23.450 km          |
| +-------------------+ +---------------------+ |   | [ 23550                                 km  ] |
| | TOTAL INVESTIDO   | | ESTE MÊS            | |   | [ +50 km ]   [ +100 km ]   [ +500 km ]        |
| | R$ 1.250,00       | | R$ 180,00           | |   | [         Salvar quilometragem              ] |
| +-------------------+ +---------------------+ |   +-----------------------------------------------+
|                                   [+ Ação]    |
+-----------------------------------------------+
| [Início] [Manutenções] [Histórico] [Gastos]   |
+-----------------------------------------------+
```

### 6.2 Catálogo Brasil (`PopularMotorcyclesView`) e Ficha da Moto (`MotorcycleDetailView`)

```text
+-----------------------------------------------+   +-----------------------------------------------+
| <- Catálogo de motos                          |   | <- Ficha da moto                       [Edit] |
+-----------------------------------------------+   +-----------------------------------------------+
| BRASIL • 185 MODELOS • 21 MARCAS              |   | +===========================================+ |
| Qual é a sua motocicleta?                     |   | | ● Histórico parcial          2025 • ABC1D | |
| [ (lupa) Buscar marca, modelo ou categoria ]  |   | | ODÔMETRO ATUAL: 23.450 km                 | |
| (Todas 185) (Populares 10) (Honda) (Yamaha).. |   | | [       Atualizar odômetro              ] | |
|                                               |   | +===========================================+ |
| +-------------------------------------------+ |   | PERFIL CADASTRADO                             |
| | [edit] Outro modelo (digitar manualmente) | |   | Marca/Modelo ............. Honda CG 160 Titan |
| +-------------------------------------------+ |   | Uso / Alertas ...... Urbano • 500 km / 15 d   |
|                                               |   |                                               |
| +-------------------------------------------+ |   | EVOLUÇÃO DO ODÔMETRO                          |
| | (moto) Bajaj Dominar 400                > | |   | [ Leituras: 4 ]   [ Rodado no app: +1.450 km] |
| |        Naked / Sport • 373 cc             | |   | ● 04/12/2026   +450 km             23.450 km  |
| +-------------------------------------------+ |   | ● 15/11/2026   +1.000 km           23.000 km  |
| +-------------------------------------------+ |   |                                               |
| | (moto) Royal Enfield Meteor 350         > | |   | [ Manual oficial Honda (abrir)              ] |
| |        Custom / Clássica • 350 cc         | |   | [ Consultar recall (Senatran)               ] |
+-----------------------------------------------+   +-----------------------------------------------+
```

### 6.3 Aba `Manutenções`, Aba `Histórico` e Aba `Gastos`

```text
+-----------------------------------------------+   +-----------------------------------------------+
| PLANO PREVENTIVO                [+ Novo item] |   | CUSTO TOTAL REGISTRADO                        |
| Manutenções                                   |   | R$ 1.670,00                                   |
| [Inspeção]    [Manuais]      [Assistente]     |   | Manutenção (R$ 1.250) + Combustível (R$ 420)  |
|                                               |   | Este mês: R$ 180,00   Média/serviço: R$ 208   |
| (Todos 13) (Vencidos 1) (Próximos 1) ...      |   |                                               |
| +-------------------------------------------+ |   | [ Consumo médio: 38.4 km/L ] [ Comb: R$ 420 ] |
| |▌ Óleo do motor                         ^  | |   |                                               |
| |▌ [Próximo prazo] Previsão aos 24.000 km   | |   | MANUTENÇÃO POR CATEGORIA                      |
| |▌ Ação: Trocar conforme manual             | |   | Pneus             R$ 520,00   42% [=======  ] |
| |▌ [Consultar manual oficial]               | |   | Óleo e filtros    R$ 410,00   33% [=====    ] |
| |▌ [Registrar serviço]  [Prazo]             | |   |                                               |
| +-------------------------------------------+ |   | [ Abastecimentos e consumo                > ] |
|                                               |   | [ Comparar orçamentos de oficinas         > ] |
|                                               |   | [ Exportar relatório em PDF               > ] |
+-----------------------------------------------+   +-----------------------------------------------+
```

---

## 7. Backlog do Produto (Product Backlog)

| ID | Épico | História de Usuário | Prioridade | Pontos | Status |
|---|---|---|---|---|---|
| **PB-01** | EP-01 Autenticação | Como motociclista, quero criar conta e fazer login persistente com preenchimento automático para acessar meus dados com segurança. | Must | 5 | Concluído (v3.0) |
| **PB-02** | EP-01 Autenticação | Como motociclista, quero ser desconectado automaticamente ao receber HTTP 401 para evitar erros silenciosos de sessão expirada. | Must | 2 | Concluído (v3.0) |
| **PB-03** | EP-02 Garagem & Catálogo | Como motociclista, quero escolher minha moto em um catálogo completo do Brasil (21 marcas, 185 modelos) ou digitar qualquer outro modelo manualmente. | Must | 8 | Concluído (v3.0) |
| **PB-04** | EP-02 Garagem & Catálogo | Como motociclista, quero atualizar rapidamente o odômetro (`+50/+100/+500 km`) e consultar a Ficha da Moto com evolução de odômetro (`mileageHistory`). | Must | 5 | Concluído (v3.0) |
| **PB-05** | EP-03 Manutenções | Como motociclista, quero registrar, buscar, inspecionar detalhes, filtrar e excluir manutenções sem risco de edição acidental. | Must | 8 | Concluído (v3.0) |
| **PB-06** | EP-04 Plano Preventivo | Como motociclista, quero planos ordenados por urgência com status honesto (`unknown`), datas em `dd/MM/yyyy`, manual oficial da marca e registro de serviço direto do item do plano. | Must | 8 | Concluído (v3.0) |
| **PB-07** | EP-05 Segurança & Offline | Como motociclista, quero checklist pré-pilotagem de 7 pontos com rascunhos offline, links de manuais (18 marcas), Senatran e assistente por regras. | Should | 5 | Concluído (v3.0) |
| **PB-08** | EP-06 Gestão Financeira | Como motociclista, quero visualizar custo total combinado (Manutenção + Combustível), média km/L, categorias, orçamentos de oficina, peças e comprovantes. | Should | 8 | Concluído (v3.0) |
| **PB-09** | EP-07 Design TFT & UX | Como motociclista, quero uma interface Dark Mode inspirada em painéis TFT com números tabulares, 4 abas claras e botão de ação rápida em todas as telas. | Must | 8 | Concluído (v3.0) |
| **PB-10** | EP-07 Relatórios | Como motociclista, quero exportar relatório em PDF sem placa nem fotos pessoais para impressão ou revenda. | Should | 5 | Concluído (v3.0) |
| **PB-11** | EP-08 Qualidade & Evolução | Como motociclista, quero que o PDF embuta fonte TTF Unicode para renderizar acentos sem perda. | Should | 3 | Planejado |
| **PB-12** | EP-08 Qualidade & Evolução | Como desenvolvedor, quero migrar o banco JSON para SQLite e armazenar imagens de comprovantes em disco com validação de *magic bytes*. | Must | 8 | Planejado |
| **PB-13** | EP-08 Qualidade & Evolução | Como motociclista, quero acompanhar vencimentos de documentação (IPVA, Licenciamento, Seguro, CNH) e receber notificações locais de revisão. | Could | 8 | Planejado |
| **PB-14** | EP-08 Qualidade & Evolução | Como desenvolvedor, quero aplicar MVVM completo + Factory + Coordinator + `sealed class Result` + `ListenableBuilder` em todas as cenas (padrão de Mobile II). | Should | 8 | Concluído (v3.0) |

---

## 8. Backlog Refinado (Próximas Sprints)

### Definição de Pronto (DoD)
1. `flutter analyze --no-fatal-infos` com **0 erros e 0 warnings** e `node --check` sem erros.
2. `flutter test` e `cd server; npm test` passando **100%**.
3. Isolamento multiusuário validado em toda rota nova ou alterada.
4. UI aderente ao tema TFT Dark (`MotoCareTheme` + `lib/ui/components/`), áreas de toque `≥ 44px` e números tabulares.

### Sprint 1 — PDF Unicode e Documentação do Motociclista (11 pts)
- **`PB-11` (3 pts) — Fonte TTF Unicode no PDF:**
  - *Dado* que uma manutenção possui título acentuado (`"Revisão — troca de óleo"`), *quando* o usuário gera o PDF, *então* todos os acentos devem ser renderizados corretamente sem exceção.
  - *Tarefas:* incluir fonte TTF em `assets/fonts/`, configurar `pw.ThemeData.withFont(...)` em `_exportPdf()` e adicionar teste unitário gerando bytes do PDF.
- **`PB-13` (8 pts) — Documentos e Vencimentos (IPVA, Licenciamento, Seguro, CNH):**
  - *Dado* que o motociclista cadastra a data de vencimento do licenciamento/seguro/CNH, *quando* faltar até `alertDays`, *então* o app exibe badge âmbar/vermelho na Ficha da Moto e no Dashboard.

### Sprint 2 — Escalabilidade do Backend e Arquitetura Mobile II (16 pts)
- **`PB-12` (8 pts) — SQLite + Uploads em Disco:**
  - *Dado* o envio de múltiplos comprovantes, *quando* o usuário grava novas fotos, *então* os arquivos são salvos em `server/data/uploads/` com validação de *magic bytes* (JPEG/PNG/WebP), os metadados ficam em SQLite e o `pbkdf2` passa a ser assíncrono com rate limiting no login.
- **`PB-14` (8 pts) — Refatoração MVVM + Factory + Coordinator + `Result`:**
  - *Dado* o padrão ensinado em Mobile II (`mobileii-Versao_2`), *quando* uma cena é aberta, *então* suas dependências são montadas por uma `Factory`, o estado vive em um `ViewModel` livre de `BuildContext`, a navegação passa por um `Coordinator` e chamadas HTTP retornam `sealed class Result<T>` (`Success` / `Failure`).

---

## 9. Sugestões de Padrões de Projeto e Evolução Arquitetural

Combinando a análise do MotoCare com os aprendizados do projeto base da disciplina (`mobileii-Versao_2`):

1. **MVVM + Factory + Coordinator + `ListenableBuilder`:** quebrar `HomeView` e `ProHubView` em ViewModels testáveis (sem importar `BuildContext`), `Factory` para injeção de dependências (incluindo repositórios mockáveis para preview offline) e `Coordinator` para navegação desacoplada.
2. **Result Pattern (`sealed class Result<T>`):** substituir blocos repetitivos de `try/catch (ApiException)` por retornos tipados `Success<T>` / `Failure` com `switch` exaustivo do Dart 3.
3. **Repository + Typed Models (DTOs):** criar classes imutáveis tipadas (`PlanItem`, `FuelEntry`, `WorkshopQuote`, `InspectionEntry`, `PartReference`, `MileagePoint`) eliminando `RecordMap` (`Map<String, dynamic>`) no módulo Pro.
4. **Strategy Pattern:** desacoplar `LocalRulesAssistant` de uma futura implementação generativa (`AssistantStrategy`), e `JsonFileStorage` de `SqliteStorage` (`StorageAdapter`).
5. **Decorator / Interceptor no `ApiClient`:** separar injeção de Bearer token, tratamento de `401` e logging de debug em decoradores de `http.BaseClient`.
6. **Factory / Registry para Planos Oficiais por Modelo/Ano:** evoluir `initialPlans()` em [`advanced.js`](../server/advanced.js) para um registro declarativo em JSON por marca/modelo/ano/versão com fonte verificada.
7. **Outbox Pattern (Offline Completo):** evoluir `InspectionDraftQueue` para uma fila persistente com UUID de idempotência (`clientMutationId`) cobrindo também abastecimentos e manutenções offline.
8. **Backend em Camadas (`routes/` → `services/` → `repositories/` → `validators/`):** separar roteamento, regras de negócio e persistência hoje concentrados em [`server.js`](../server/server.js) e [`advanced.js`](../server/advanced.js).
