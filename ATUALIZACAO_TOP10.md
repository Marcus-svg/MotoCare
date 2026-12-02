# Atualização MotoCare: Top 10 motos mais vendidas (outubro de 2026)

Este pacote foi preparado para a instalação anterior, aberta em:

`C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare`

## Instalação rápida no Windows / PowerShell

1. Pare a execução Flutter no terminal (pressione `q`). **Não é necessário apagar o projeto ou o servidor**.
2. Faça backup dos seus arquivos alterados, principalmente `lib/scenes/home/home_view.dart` e `lib/scenes/motorcycles/motorcycle_form_view.dart`, caso tenha personalizado esses arquivos.
3. Salve o arquivo `MotoCare_Atualizacao_Top10.zip` na sua pasta Downloads.
4. No PowerShell, entre na pasta do projeto e extraia **diretamente na raiz** dele:

```powershell
cd 'C:\Projetos\MotoCare_Flutter_API_Completo\MotoCare'
Expand-Archive -Path "$env:USERPROFILE\Downloads\MotoCare_Atualizacao_Top10.zip" -DestinationPath . -Force
flutter analyze
flutter test
flutter run -d chrome
```

O `Expand-Archive -Force` sobrescreve os arquivos de Home e cadastro de moto incluídos no patch. Portanto, faça backup se tiver feito modificações próprias nesses dois arquivos.

Não é necessário alterar `pubspec.yaml` nem `server/server.js` e **não exclua** `server/data/db.json` (quando existir).

## Como usar

- Faça login como normalmente.
- Vá para **Motos** → **10 motos mais vendidas do Brasil**.
- Escolha um dos dez modelos para abrir **Cadastrar moto** com marca e modelo preenchidos.
- Complete ano e quilometragem e pressione **Cadastrar moto**.
- Também é possível acessar o seletor de motos populares pelo botão **Nova moto**.
- Para modelos fora do ranking, mantenha **Outro modelo / digitar manualmente** no seletor.

O ranking representa **emplacamentos em outubro de 2026** no Brasil, conforme dados da Fenabrave, e é uma fotografia estática, não um feed atualizado.

Se `flutter analyze` encontrar algum erro, envie a mensagem exata para revisão. O código Flutter não pôde ser compilado neste ambiente; o backend Node já passou seus testes automatizados.
