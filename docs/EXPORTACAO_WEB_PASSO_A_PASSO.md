# Exportação Web — Fortaleza dos Selos

## O que foi preparado

O projeto inclui `export_presets.cfg` com uma preset chamada **Web**. Ela utiliza o renderizador Compatibility já configurado no `project.godot`, desativa threads para evitar a exigência de cabeçalhos de isolamento no servidor e exporta para `build/web/index.html`.

## Requisitos no Windows

- Godot Engine **4.7.2 Standard** (não é necessário .NET, pois o projeto usa GDScript).
- Export Templates **4.7.2** instalados no mesmo perfil de usuário do Windows.
- PowerShell (incluído nas versões modernas do Windows) para compactar a exportação.

Downloads oficiais:
- Godot 4.7.2: https://godotengine.org/download/archive/4.7.2-stable/
- A documentação de exportação Web: https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_web.html

## Exportar com o script

1. Extraia o pacote do projeto em uma pasta local.
2. Abra o `project.godot` no Godot 4.7.2 pelo menos uma vez e confira que o projeto abre sem erros.
3. No editor, abra **Editor → Manage Export Templates** e confirme que os templates 4.7.2 estão instalados. Se não estiverem, clique em **Download and Install**.
4. Feche o editor (opcional, mas recomendado para a primeira exportação).
5. Execute `tools/Exportar_Web_Windows.bat` com duplo clique.
6. Se o script não localizar Godot no PATH, arraste `Godot_v4.7.2-stable_win64.exe` para a janela ou digite o caminho completo.
7. Ao terminar, verifique `build/web/index.html` e `Fortaleza-dos-Selos-Web.zip` na pasta raiz do projeto.

O script executa primeiro uma importação headless; se o parser/importador retornar erro, ele para e não declara a exportação concluída. Depois exporta a preset **Web** e cria o ZIP com `index.html` diretamente na raiz do arquivo.

## Teste local obrigatório

Não abra `index.html` por duplo clique, pois o navegador pode bloquear recursos carregados via `file://`. Sirva a pasta por HTTP. Com Python instalado, abra o terminal na pasta `build/web` e execute:

```bash
python -m http.server 8000
```

Abra `http://localhost:8000` no navegador. Teste menu, movimento, colisões, quatro direções de portas, quiz, áudio, progressão dos cinco andares, vitória e derrota. Confira também o console do navegador (F12).

## Publicação no itch.io

1. Entre em https://itch.io/ e crie um projeto.
2. Escolha o tipo **HTML**.
3. Envie `Fortaleza-dos-Selos-Web.zip`.
4. Marque a opção para executar o jogo no navegador e defina a proporção/tamanho do viewport de acordo com a resolução do projeto.
5. Salve como rascunho ou página privada durante o teste.
6. Abra a página publicada e teste o jogo hospedado. Só depois divulgue o endereço público.

O ZIP é a exportação Web, não o ZIP do projeto-fonte. Não renomeie individualmente os arquivos internos exportados.

## Limitação desta preparação

Este pacote contém a preset e um script local de exportação, mas **não contém uma build Web já exportada**. A exportação real depende do executável e dos Export Templates 4.7.2 instalados no Windows de quem executará o script. O ambiente que preparou este pacote não dispõe desses binários nem consegue baixá-los diretamente; portanto, nenhum link jogável foi criado ou testado aqui.

## Erro "Failed to fetch" ao abrir index.html

Nao abra o arquivo por duplo clique (URL `file://`). O navegador pode bloquear
o fetch dos arquivos `.wasm`, `.pck` e `.js`. Depois de exportar, execute
`ABRIR_JOGO_WEB.bat` na raiz do projeto. O script inicia um servidor HTTP local
em `127.0.0.1`, abre o navegador e fornece os tipos MIME adequados. Mantenha a
janela aberta durante o teste e encerre com Ctrl+C.

Se persistir, confira F12 > Network: uma resposta 404 indica arquivo ausente ou
nome/caminho diferente no `index.html`; 403 indica bloqueio de caminho; falha de
rede indica que o servidor nao esta ativo ou a porta nao abriu.
