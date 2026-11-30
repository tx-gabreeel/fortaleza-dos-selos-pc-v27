# Publicação do código no GitHub

O diretório do projeto está preparado para ser transformado em um repositório Git: já inclui `.gitignore`, `.gitattributes`, README e materiais de documentação.

## 1. Criar o repositório remoto

1. Entre em sua conta do GitHub.
2. Crie um repositório chamado `fortaleza-dos-selos`.
3. Escolha público ou privado conforme a orientação do professor.
4. Ao criar, não marque a opção para adicionar README, `.gitignore` ou licença: esses arquivos já estão no projeto.

## 2. Enviar o código-fonte

Abra o terminal na pasta que contém `project.godot` e execute:

```bash
git init -b main
git add .
git status
git commit -m "Entrega academica - Fortaleza dos Selos V26"
git remote add origin https://github.com/SEU_USUARIO/fortaleza-dos-selos.git
git push -u origin main
```

Substitua `SEU_USUARIO` pelo nome da conta GitHub que criou o repositório. O GitHub poderá solicitar autenticação pelo navegador ou token pessoal; nunca coloque senha ou token dentro de arquivos do projeto.

Se o diretório já for um repositório Git, não repita `git init`; confira `git status` e `git remote -v`, então configure apenas o remoto correto.

## 3. Gerar o link jogável

O repositório GitHub contém o código-fonte; ele não é, por si só, um jogo executável no navegador. Para entregar um link de jogo:

1. Abra o projeto na mesma versão do Godot 4.x que será usada para exportar.
2. Instale os Export Templates correspondentes à versão do editor.
3. Abra **Projeto → Exportar** e adicione **Windows Desktop** para gerar uma versão executável; ou **Web** para gerar os arquivos HTML/WASM/PCK.
4. Execute a exportação e teste o resultado em uma máquina/pasta limpa.
5. Para Web, hospede os arquivos exportados em um serviço compatível com aplicações WebAssembly e teste o endereço HTTPS público. Para Windows, compacte o executável e os arquivos de dados necessários.
6. Registre no README do repositório o endereço público efetivamente testado.

Não publique o link antes de testar a exportação. Uma exportação que apenas concluiu sem erros ainda precisa ser aberta e jogada.

## Estado desta preparação

O pacote local está organizado para Git e inclui instruções reproduzíveis. Nenhum repositório remoto ou link jogável foi declarado nesta edição: o push e a hospedagem precisam ser feitos na conta de destino, e a exportação exige os templates do Godot instalados na máquina de publicação.
