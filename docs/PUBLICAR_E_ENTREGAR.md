# Publicar e entregar — Fortaleza dos Selos V27

Este guia organiza as entregas em três partes: código-fonte, jogo jogável e materiais acadêmicos.

## 1. Antes de publicar: teste a V27 localmente

1. Abra esta pasta no Godot 4.7.2 Standard usando `project.godot`.
2. Aguarde a importação e confirme que o painel Depurador não apresenta erros de parser.
3. Pressione F5 e teste: início, controles, portas, perguntas, progressão, derrota, reinício e vitória.
4. Só apresente como versão final os comportamentos que você efetivamente testou.

## 2. Publicar o código-fonte no GitHub Desktop

1. Baixe e instale GitHub Desktop: https://desktop.github.com/.
2. Entre na sua conta GitHub dentro do GitHub Desktop.
3. Extraia o projeto e localize esta pasta: a que contém diretamente `project.godot`, `README.md`, `assets/`, `src/` e `docs/`.
4. No GitHub Desktop, use **File > Add Local Repository** e escolha essa pasta.
5. Se o GitHub Desktop avisar que a pasta ainda não é um repositório Git e oferecer criar um repositório ali, escolha essa opção.
6. Na aba Changes, confira os arquivos que serão enviados. O `.gitignore` já exclui `.godot/`, caches e `build/`; também exclui `Fortaleza-dos-Selos-Web.zip`.
7. Em Summary, escreva `Entrega acadêmica — Fortaleza dos Selos V27` e clique em **Commit to main**.
8. Clique em **Publish repository**. Use o nome `fortaleza-dos-selos`, escreva uma descrição e deixe **Keep this code private** desmarcado se o professor precisa acessar sem convite.
9. Clique em **Publish Repository** e depois **View on GitHub**.
10. Copie a URL pública do repositório e guarde para a entrega.

Não envie senhas, tokens, chaves privadas ou dados pessoais ao repositório. Não envie a pasta `.godot/` nem a build exportada como se fossem código-fonte.

## 3. Gerar e testar o jogo Web

Pré-requisitos: Godot 4.7.2 Standard e Export Templates 4.7.2 instalados.

1. Abra `project.godot` no Godot e confirme que os recursos foram importados.
2. Execute `REEXPORTAR_E_ABRIR_WEB.bat` na raiz do projeto.
3. O script chama a exportação e abre um servidor HTTP local. Mantenha a janela aberta durante o teste.
4. Confirme que `build/web/index.html` foi criado e que os recursos `.wasm`, `.pck` e `.js` estão na pasta exportada.
5. Teste o jogo por `http://127.0.0.1:8000/` (ou o endereço indicado pelo script). Não abra o HTML com duplo clique (`file://`).
6. Teste menu, áudio, controles, portas, quiz, cinco andares, derrota, vitória e reinício.

O ZIP `Fortaleza-dos-Selos-Web.zip` gerado pelo script deve conter `index.html` diretamente na raiz e todos os demais arquivos exportados.

## 4. Publicar o link jogável no itch.io

1. Entre em https://itch.io/ e crie um projeto novo.
2. Selecione o tipo **HTML Game**.
3. Envie `Fortaleza-dos-Selos-Web.zip`, não o ZIP do projeto-fonte.
4. Configure a página para executar o jogo no navegador e salve inicialmente como rascunho/não listado, se preferir testar antes.
5. Abra a página como visitante e jogue até confirmar que carrega e funciona.
6. Só depois deixe a página pública e copie a URL final.

O ZIP HTML precisa incluir `index.html` na raiz e todos os arquivos da exportação. Não envie somente o `index.html`.

## 5. Materiais acadêmicos

Na pasta `docs/` estão:

- `Banco_de_Questoes_Gabarito_Comentado.pdf` e `.docx`;
- `Relatorio_Tecnico_Fortaleza_dos_Selos.pdf` e `.docx`;
- `Roteiro_de_Demonstracao.pdf` e `.docx`;
- `Apresentacao_Fortaleza_dos_Selos.pdf` e `.pptx`;
- `Especificacao_Projeto_2.pdf` e checklists/validações.

Antes de entregar, preencham nomes da equipe, turma/disciplina e data nos documentos em que esses campos aparecem.

## 6. O que enviar ao professor

1. URL pública do jogo no itch.io (testada).
2. URL pública do código-fonte no GitHub.
3. Banco de questões com gabarito e resoluções.
4. Apresentação e demonstração do jogo.

Se o professor pedir também um executável Windows, exporte **Windows Desktop** separadamente; o link itch.io de HTML5 continua sendo a versão para navegador.

## Estado honesto desta preparação

A V27 foi organizada localmente e possui o preset/script para exportação Web. A preparação deste pacote não publica automaticamente em contas GitHub/itch.io e não substitui a validação em runtime no computador da equipe. Registre apenas links que vocês tenham publicado e aberto/testado de fato.
