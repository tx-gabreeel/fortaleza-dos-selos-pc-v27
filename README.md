# Fortaleza dos Selos — V27 (Hotfix de derrota e portas)

🎮 **Baixar o Jogo (Windows):** [Clique aqui para baixar a Versão Final (v27)](https://github.com/tx-gabreeel/fortaleza-dos-selos-pc-v27/releases/tag/v27-final)

**Projeto 2 — Escape Room: Jogo Digital de Análise Combinatória**  
Engine: **Godot 4.3 ou superior** · Linguagem: **GDScript** · Gênero: **Escape Room 2D top-down**

## Visão geral

Kael explora uma fortaleza dividida em cinco andares. Para escapar, precisa purificar 12 Selos resolvendo problemas de Análise Combinatória. A resposta correta progride a campanha; o erro aumenta a instabilidade e invoca inimigos, transformando o raciocínio matemático em parte essencial do jogo.

## Executar o projeto

1. Extraia a pasta do projeto.
2. Abra o **Godot 4.3+** (o projeto também declara compatibilidade com versões 4.x recentes).
3. Na janela do Project Manager, escolha **Importar** e selecione o arquivo `project.godot`.
4. Abra o projeto e aguarde a importação dos recursos.
5. Pressione **F6** para testar uma cena ou **F5** para iniciar pelo menu principal.

A cena inicial configurada é `res://src/scenes/MainMenu.tscn`.

## Controles

| Ação | Controle |
|---|---|
| Movimentar Kael | W, A, S, D |
| Mirar | Setas direcionais ou mouse |
| Atirar | Botão esquerdo do mouse ou Espaço |
| Esquiva | Shift |
| Interagir com altar | E |
| Selecionar flecha | 1, 2 ou 3 |
| Responder à pergunta | 1–5 ou A–E |
| Fechar feedback da questão | Enter ou E |

## Regras da campanha

| Andar | Dificuldade | Conteúdo | Questões no banco | Acertos exigidos |
|---|---|---|---:|---:|
| 1 — Raízes Esquecidas | Fácil | Princípio Fundamental da Contagem | 15 | 1 |
| 2 — Catacumbas Azuis | Básico | Permutação simples e com repetição | 15 | 2 |
| 3 — Arquivo Arcano | Intermediário | Arranjo e combinação | 15 | 2 |
| 4 — Forja Abissal | Avançado | Contagem com restrições | 15 | 3 |
| 5 — Santuário dos Selos | Difícil | Integração de conceitos | 15 | 4 |

A campanha exige **12 acertos**. As perguntas são selecionadas por uma *shuffle bag* separada em cada fase: não há repetição enquanto ainda houver questões inéditas no banco daquele andar. Uma resposta incorreta não apaga acertos; ela eleva a instabilidade e aciona uma horda.

A partida termina ao ocorrer uma destas condições: 30 minutos decorridos (o relógio continua contando durante o modal de pergunta), seis respostas incorretas acumuladas ou perda dos cinco corações. A vitória exige purificar os 12 Selos e alcançar a escada final do quinto andar. A tela de encerramento oferece nova partida, retorno ao menu ou saída.

## Conteúdos matemáticos

- Princípio Fundamental da Contagem (PFC).
- Permutação simples e permutação com repetição.
- Arranjo simples.
- Combinação simples.
- Problemas com restrições e integração de técnicas de contagem.

Cada questão possui cinco alternativas, índice de resposta correta e resolução matemática. Os bancos executáveis estão em `assets/data/questions/fase1.json` até `fase5.json`.

## Estrutura do projeto

```text
assets/
  audio/                 Trilha ambiente e efeitos OGG
  data/questions/        Cinco bancos JSON (15 questões por fase)
  raw/                   Referências e sprites-fonte
  tilesets/              Cenários dos cinco andares e recursos visuais
src/
  autoload/              EventBus, GameState, MathEngine e AudioManager
  gameplay/              Player, inimigos e lógica de mundo
  scenes/                Cenas .tscn
  ui/                    Menu, HUD, minimapa e modais
  gameplay/world/        Geração de salas, portas e temas dos andares
docs/                    Gabarito, relatório, roteiro, apresentação e especificação
tools/                   Validadores e utilitários do projeto
```

## Correções V27 — derrota e portas

- A tela de derrota agora é exibida acima dos modais e seus botões continuam processando com o jogo pausado.
- Os modais de pergunta e bênção são fechados automaticamente quando a campanha termina.
- O jogador para de receber comandos, mover-se ou sofrer novos golpes assim que a partida termina.
- Os fechamentos de parede continuam presentes, mas sem contornos verdes brilhantes.
- Após substituir o projeto pela V27, execute `EXPORTAR_WEB.bat` novamente: a exportação HTML anterior não recebe alterações automaticamente.

## Áudio

A pasta `assets/audio/` inclui uma trilha ambiente em loop e efeitos para pergunta, resposta correta/incorreta, porta, vitória, derrota e seleção. O `AudioManager` é um autoload e mantém a música ativa durante modais e telas pausadas.

## Validação local

No terminal, a partir da raiz do projeto:

```bash
python tools/validate_questions.py
python tools/validate_delivery.py
```

Esses utilitários verificam os bancos JSON, requisitos de progressão, recursos referenciados estaticamente, arquivos de áudio e estrutura básica de entrega. Eles não substituem a abertura e os testes no próprio Godot.

### Smoke test obrigatório antes da apresentação

1. Importar o projeto no Godot 4.x e verificar se não há erros no painel **Debugger**.
2. Iniciar uma partida pelo menu.
3. Testar movimentação, esquiva, ataque, troca de flechas e colisão com paredes.
4. Passar por uma porta conectada e confirmar que uma parede sem vizinha permanece fechada.
5. Interagir com um altar, responder corretamente e incorretamente e observar o feedback/resolução.
6. Confirmar que o erro não remove acertos e que a horda pode ser eliminada.
7. Confirmar o avanço nos marcos 1/2/2/3/4 e a soma de 12 Selos.
8. Testar derrota por seis erros, por corações zerados e por tempo esgotado (pode reduzir temporariamente o limite apenas em cópia de teste).
9. Testar a tela de vitória, a tela de derrota, **Jogar novamente**, **Menu principal** e **Sair**.
10. Confirmar trilha, efeitos sonoros, minimapa, relógio e ausência de contornos de depuração no jogo normal.

## Exportar e publicar

As exportações Windows/Web dependem dos **Export Templates** instalados na mesma versão do Godot usada para exportar. Consulte `docs/GITHUB_PUBLICACAO.md` para preparar o repositório e `docs/QA_CHECKLIST.md` para a verificação final.

**Estado da publicação nesta cópia:** o código-fonte está organizado para versionamento, mas ainda não há URL de repositório remoto, build exportada ou link público de jogo declarado. Não invente nem divulgue um link antes de publicar e testar a exportação.

## Pacote acadêmico incluído

- `docs/Banco_de_Questoes_Gabarito_Comentado.docx`, `.pdf` e `.md` — 75 perguntas, alternativas, respostas e resoluções.
- `docs/Relatorio_Tecnico_Fortaleza_dos_Selos.docx` e `.pdf` — proposta, arquitetura, regras e aderência ao enunciado.
- `docs/Roteiro_de_Demonstracao.docx` e `.pdf` — roteiro de apresentação oral e smoke test.
- `docs/Apresentacao_Fortaleza_dos_Selos.pptx` e `.pdf` — apresentação de 12 slides.
- `docs/INDICE_DA_ENTREGA.md` — índice de todos os materiais e últimos passos.
- `docs/Especificacao_Projeto_2.pdf` — enunciado de referência enviado pela equipe.

## Créditos e autoria

Projeto temático desenvolvido para a atividade acadêmica Projeto 2 — Escape Room. Preencher os campos de equipe, disciplina/turma e data nos documentos antes de entregar. As questões estão contextualizadas no universo do jogo e acompanhadas de resoluções para revisão pela equipe e pelo docente.

## Exportar a versão Web

A preset **Web** já está configurada em `export_presets.cfg`. No Windows, instale o Godot 4.7.2 Standard e os Export Templates 4.7.2 e execute `EXPORTAR_WEB.bat` na raiz do projeto. O script realiza a importação headless, exporta para `build/web/` e cria `Fortaleza-dos-Selos-Web.zip` para hospedagem HTML5. Leia `docs/EXPORTACAO_WEB_PASSO_A_PASSO.md` antes de publicar. A build Web só existe depois que esse script termina com sucesso e o resultado é testado por HTTP.
