# Como aplicar a atualização MotoCare Pro 3.0

1. Pare `flutter run` com `q` e o servidor Node com `Ctrl+C`.
2. Faça backup de sua pasta do projeto ou, no mínimo, de `server/data/db.json` e dos arquivos editados.
3. Baixe `MotoCare_Pro_Atualizacao.zip` e extraia **no diretório em que está `pubspec.yaml`**, com substituição dos arquivos.
4. Rode `flutter pub get`, `flutter analyze` e `flutter test`.
5. No diretório `server`, execute `npm test` e depois `node server.js`.
6. Em outro terminal na raiz, execute `flutter run -d chrome`.
7. Entre com sua conta, abra **Recursos** na barra inferior. Confira **Plano de manutenção** e informe o que você conhece do histórico.

Se a atualização do servidor perder a sessão antiga, entre com seu e-mail e senha novamente: os dados ficam preservados no `server/data/db.json`.

**O ZIP incremental não contém `server/data/` nem qualquer arquivo de dados pessoais.**
