# Atualização MotoCare 2.0 — garagem, manutenção e catálogo Top 10

Este pacote atualiza **o projeto que já está instalado** e não inclui `server/data/db.json`.

## Instruções para Windows / PowerShell

1. Pare o Flutter (`q`) e o Node.js (`Ctrl+C`) nos respectivos terminais. Se houver outro servidor usando 8080, identifique-o antes de encerrar.
2. Faça um backup da pasta do projeto no Explorador de Arquivos, principalmente das suas alterações de código e do arquivo `server/data/db.json`.
3. Baixe `MotoCare_Atualizacao_Garagem.zip` em Downloads.
4. Dentro do PowerShell:

```powershell
cd 'C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare'
Expand-Archive -Path "$env:USERPROFILE\Downloads\MotoCare_Atualizacao_Garagem.zip" -DestinationPath . -Force
flutter pub get
flutter analyze
flutter test
node .\server\smoke_test.js
```

5. Reinicie o servidor e, em outro terminal, o Flutter:

```powershell
# Terminal A
cd 'C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare\server'
node server.js
```

```powershell
# Terminal B
cd 'C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare'
flutter run -d chrome
```

## Remover somente a MT-03 fictícia (instalações antigas)

O banco antigo pode continuar trazendo `moto_demo`, apesar da atualização. **Não exclua o banco inteiro**. Pare o servidor Node e execute:

```powershell
cd 'C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare\server'
node limpar_exemplos.js
node server.js
```

O script cria um backup de `db.json` e remove somente registros antigos de exemplo. Se existirem serviços criados por você vinculados à moto de exemplo, ele aborta sem excluir nada.

## Principais novidades

- Dashboard com a moto selecionada e indicadores reais.
- Catálogo somente com as dez motos mais emplacadas em outubro/2026, sem dados de modelos fictícios.
- Formulário de novas motos aceita somente modelos desse catálogo.
- Botão para atualizar o odômetro.
- Intervalo de revisão escolhido pelo usuário, com cálculo do próximo km.
- Aba Relatórios com gastos por categoria.
- Garagem inicial vazia em instalações novas; seus dados reais antigos continuam preservados.

> Os testes da API foram executados ao preparar a atualização. A compilação Flutter deve ser validada localmente no seu SDK.
