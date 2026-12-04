# MotoCare Pro — Roteiro para Apresentação de Mobile II (4 minutos)

**0:00–0:30 — Problema e Estética**
Nem todo motociclista sabe quais itens revisar ou em que momento fazer manutenção, pois os prazos variam conforme fabricante, modelo, versão e histórico. O MotoCare Pro 3.0 foi desenhado em **Dark Mode inspirado em painéis TFT de motocicletas** (`#0F1115`, `#1A1D24`, destaque `#FF5722`) com números tabulares e navegação limpa em 4 abas (`Início`, `Manutenções`, `Histórico`, `Gastos`).

**0:30–1:00 — Tecnologia e Arquitetura**
Flutter/Dart preservando o `carteira_design_system` da disciplina com uma camada de componentes TFT reutilizáveis (`lib/ui/components/`) e API REST em Node.js puro com autenticação PBKDF2-SHA256, tokens com hash SHA-256, expiração automática (HTTP 401), isolamento multiusuário e persistência local atômica em JSON.

**1:00–2:15 — Demonstração Principal**
1. Entrar com a conta de demonstração (`demo@motocare.app` / `123456`).
2. Abrir o **Catálogo Brasil** (**185 modelos de 21 marcas** com filtro por marca, busca e opção de digitar qualquer outro modelo manualmente), escolher uma moto e informar versão, odômetro e perfil de uso.
3. Mostrar o **Painel TFT** na aba `Início` (odômetro animado e atualização rápida com `+50 / +100 / +500 km` pelo FAB **Ação rápida**).
4. Abrir a aba **Manutenções**: mostrar os filtros por status (`Vencidos`, `Próximos`, `Sem histórico`, `Em dia`), registrar um serviço diretamente a partir de um item do plano e ver o recálculo automático do próximo prazo.

**2:15–3:20 — Recursos Integrados e Valor Financeiro**
1. Abrir a aba **Histórico**: demonstrar busca textual, chips de categoria e o card de detalhes do serviço.
2. Abrir a aba **Gastos**: mostrar o **custo total combinado (Manutenção + Combustível)**, média **km/L** entre tanques cheios, distribuição por categoria, comparação de **orçamentos de oficinas** e exportação de **relatório em PDF** (sem placa nem fotos pessoais).
3. Abrir pelo seletor de moto a **Ficha da moto**, exibindo a **evolução do odômetro (`mileageHistory`)**, link direto para o manual oficial da fabricante (18 marcas) e consulta de recall na Senatran. Destacar também a **Inspeção pré-pilotagem** com salvamento offline.

**3:20–4:00 — Segurança, Testes e Evolução**
Reforçar a transparência: itens sem histórico nunca são marcados como "em dia", o assistente é baseado em regras locais (não substitui mecânico) e o projeto conta com testes automatizados na API (`smoke_test.js` e `advanced_test.js`) e no Flutter (testes unitários e de widget). Próximos passos: persistência em SQLite, uploads em disco, fonte TTF Unicode no PDF e arquitetura MVVM + Coordinator por cena.
