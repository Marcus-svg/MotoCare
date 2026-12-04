# MotoCare Pro 3.0 — projeto de Mobile II

Aplicação Flutter + API REST Node.js para ajudar o motociclista a organizar manutenção, inspeções e despesas. Construída a partir do MotoCare 2.0, preservando o DesignSystem e a garagem existente. **Não é um sistema de diagnóstico mecânico e não possui planos oficiais completos para todos os dez modelos.**

## Instalação no Windows / Android Studio

Requisitos: Flutter 3.47.8 (Dart 3.13.7), Chrome, Node.js 20+, conexão com a internet para baixar dependências Dart.

1. Abra no Android Studio a pasta **que contém `pubspec.yaml`**.
2. Abra um terminal no diretório `server` e execute `node server.js`.
3. Em outro terminal, na raiz do Flutter, execute:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Se quiser executar os testes da API: `cd server; npm test`. Acesse `http://localhost:8080/health` para testar o servidor.

Conta de demonstração: `demo@motocare.app` / `123456` (uso local). Uma conta nova pode ser criada na tela inicial. Por padrão, **não são criadas motos fictícias**.

> Se a porta 8080 estiver ocupada, descubra o processo antes de iniciar outro servidor. Evite rodar várias cópias da API ao mesmo tempo sobre o mesmo banco.

### Atualizar o projeto anterior

**Antes de atualizar, feche o Flutter e o Node e faça backup da pasta inteira.** Especialmente importante: preserve `server/data/db.json` (é onde ficam seus dados; não está incluído nos ZIPs).

Para instalar o pacote incremental, extraia **MotoCare_Pro_Atualizacao.zip** diretamente na raiz do seu MotoCare antigo, substituindo os arquivos de código. A pasta `server/data/` não está no pacote e não será apagada. Depois execute `flutter pub get`, `flutter analyze`, `flutter test`, `cd server; npm test` e reinicie o servidor. **A primeira atualização da API pode exigir login novamente**, pois o formato de sessão mudou.

Comandos de exemplo:

```powershell
cd "C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare"
Copy-Item .\server\data\db.json .\server\data\db.backup-antes-pro.json -ErrorAction SilentlyContinue
Expand-Archive -Path "$env:USERPROFILE\Downloads\MotoCare_Pro_Atualizacao.zip" -DestinationPath . -Force
flutter pub get
flutter analyze
flutter test
cd .\server
npm test
node server.js
```

Em outro terminal (raiz do projeto): `flutter run -d chrome`.

## Recursos utilizáveis

- **Catálogo Brasil completo + cadastro livre**: 185 modelos de 21 marcas comercializadas no Brasil (Honda, Yamaha, Mottu, Shineray, Bajaj, Royal Enfield, Haojue, Suzuki, Dafra, BMW Motorrad, Triumph, Kawasaki, Zontes, Avelloz, Ducati, Harley-Davidson, KTM, CFMoto, MXF, Voltz e Watts), com filtro por marca, busca e opção de digitar qualquer outro modelo manualmente. Não há motos fictícias predefinidas.
- **Autenticação REST**: login, cadastro, token salvo no dispositivo, reabertura com sessão persistente (token armazenado no servidor por hash e validade de 30 dias), logout.
- **Garagem e histórico**: CRUD de motos e serviços, custos e atualização do odômetro.
- **Plano por moto**: 12 itens informativos de inspeção + 1 orientação oficial para CG 160 **ano 2025**. Itens sem histórico/intervalo são marcados **desconhecidos**, não em dia.
- **Vínculo manutenção-plano**: o serviço concluído registra km e data no item associado e permite recalcular o prazo. Antecedência de alertas editável por moto (km/dias); os intervalos definidos em meses usam meses de calendário, sem a aproximação de 30 dias.
- **Inspeção antes de pilotar**: 7 verificações, status 'ok/atenção/não verificado', notas e histórico.
- **Rascunhos offline de inspeção**: salvos no dispositivo e enviados manualmente quando a API voltar. Não é cache offline de toda a aplicação.
- **Combustível**: gastos, litros, registros por km e média km/L entre abastecimentos completos confirmados.
- **Orçamentos de oficina**: preço de peças, mão de obra, garantia e comparação por valor total.
- **Catálogo pessoal de peças**: códigos, marcas e fontes adicionados pelo usuário, confirmação manual de compatibilidade.
- **Comprovantes**: selecionar ou fotografar imagem para anexar à API local; limitado a aproximadamente 540 KB por imagem. Visualizar e excluir.
- **Manuais e recalls**: links para consultas oficiais Honda/Yamaha e Senatran.
- **Assistente baseado em regras**: responde dúvidas simples com contexto do modelo, km e estados do plano. **Não é uma IA generativa nem substitui avaliação profissional.**
- **Relatório PDF**: gerar/imprimir histórico e contagens sem placa, documentos ou fotos pessoais, via `printing`.

## Pontos que exigem integrações externas/validação adicional

Esta entrega foi construída como **projeto acadêmico funcional**, não como produto pronto para publicar. Alguns recursos solicitados **não podem ser corretamente completados apenas com o ZIP**:

1. **Intervalos oficiais para 10 motos, todos os anos e versões**: o app contém checklists genéricos sem prazos, e **uma orientação de revisão da Honda CG 160 ano 2025** respaldada por fonte oficial. São necessários os manuais específicos para preencher os demais planos, item por item. Não há prazos inventados.
2. **IA generativa e OCR automático**: o assistente é baseado em regras e o envio de fotos é real, mas as imagens não são interpretadas automaticamente. Para IA/OCR reais seria necessário integrar serviços, consentimentos, tratamento de dados e credenciais.
3. **Notificações com o app fechado**: os alertas de plano aparecem **dentro do aplicativo**. Push/background exige integrações e permissões adicionais nos dispositivos.
4. **Sincronização offline integral**: somente rascunhos de inspeção. Outros cadastros exigem API ativa.
5. **Recall automático e peças compatíveis verificadas**: o app oferece os links oficiais e registros pessoais, sem consultar bases governamentais/fornecedores automaticamente.

## Fontes oficiais utilizadas

- Honda, busca de manuais por modelo/ano: https://www.honda.com.br/pos-venda/motos/manual-e-guia
- Honda, comunicação da CG 160 2025 (1ª revisão aos 1.000 km ou seis meses e revisões posteriores conforme plano): https://saladeimprensa.honda.com.br/releases/honda-cg-160-2025-nova-geracao-da-motocicleta-preferida-dos-brasileiros-traz-importantes
- Yamaha, manuais e catálogos: https://www.yamaha-motor.com.br/manuais-e-catalogos
- Senatran, consulta oficial de recall: https://www.gov.br/pt-br/servicos/realizar-consulta-sobre-recall-de-veiculos

A fonte exata do manual fornecido com a motocicleta deve prevalecer quando houver divergências. Serviços de desgaste (freios/pneus/corrente) não recebem substituição automática por km arbitrários.

## Estrutura

```text
lib/
  catalog/         # catálogo completo de motos no Brasil (21 marcas, 185 modelos)
  core/            # API, sessão, garagem, cálculos, rascunhos offline
  models/          # moto e manutenção
  scenes/
    login/          # login/cadastro
    home/           # dashboard, garagem, histórico e relatórios
    motorcycles/    # cadastro guiado
    maintenance/    # serviço com vínculo a plano
    pro/            # plano, checklist, combustível, oficinas, peças, arquivos, assistente e PDF
packages/design_system/  # componentes da disciplina
server/
  server.js        # REST + autenticação e dados existentes
  advanced.js      # novos recursos e estados de planos
  smoke_test.js    # testes básicos
  advanced_test.js # novos testes integrados
  data/db.json     # CRIADO LOCALMENTE, preservar em backups
```

## Cuidados de segurança

A API é local e acadêmica, sem infraestrutura de produção, gestão central de credenciais, hardening contra ataques, backups automatizados, SSL, limites de acesso e auditoria. **Não publique o servidor em rede pública** nem guarde nela fotografias sensíveis ou documentos reais sem implementar proteção apropriada. A senha da conta demonstrativa é pública. Para acessar no Android Emulator: API `http://10.0.2.2:8080`; no Chrome do mesmo computador: `http://localhost:8080`.

## Validação

**Testado nesta entrega:** `node --check` e `npm test` da API, incluindo armazenamento, propriedade dos registros, vínculo ao plano, reinício do servidor, documentação e assistente local.

**Não testado neste ambiente:** compilação e execução Flutter, devido à ausência do SDK nesta máquina. É necessário rodar `flutter pub get`, `flutter analyze`, `flutter test` e `flutter run -d chrome` no seu Windows antes da apresentação.
