# Checklist de qualidade — Fortaleza dos Selos V26

## Verificações estáticas incluídas

- [x] Cinco bancos JSON independentes.
- [x] 15 questões em cada banco (75 no total).
- [x] Cinco alternativas por questão.
- [x] Índice da resposta correta dentro do intervalo.
- [x] Resolução textual em cada questão.
- [x] IDs únicos e enunciados sem duplicatas exatas.
- [x] Metas de acerto por fase: 1, 2, 2, 3 e 4 (soma 12).
- [x] Cena inicial configurada como `MainMenu.tscn`.
- [x] Autoloads de EventBus, GameState, MathEngine e AudioManager declarados.
- [x] Referências estáticas `res://` dos scripts/cenas/configuração verificadas.
- [x] Trilha e efeitos sonoros OGG presentes.
- [x] Relatório, roteiro, banco comentado, slides e especificação incluídos.
- [x] ZIP de entrega testado quanto à integridade.

Execute as verificações novamente na raiz do projeto:

```bash
python tools/validate_questions.py
python tools/validate_delivery.py
```

## Testes de runtime a executar no Godot 4.x

- [ ] Importar o projeto e confirmar ausência de erros de parser no painel Debugger.
- [ ] Iniciar pelo menu e confirmar que a cena principal abre.
- [ ] Testar WASD, mira, tiro, dash, troca de flecha e colisões de parede.
- [ ] Confirmar câmera estática e enquadramento adequado.
- [ ] Testar portas com sala vizinha e paredes fechadas sem vizinha.
- [ ] Testar sensor de porta sem contornos de colisão no visual normal.
- [ ] Abrir altar, responder e visualizar gabarito e resolução.
- [ ] Errar uma questão, eliminar a horda e confirmar que os acertos anteriores permanecem.
- [ ] Avançar pelos cinco marcos 1/2/2/3/4 e confirmar 12/12 Selos.
- [ ] Testar derrota por seis erros, cinco corações perdidos e tempo esgotado.
- [ ] Testar vitória, derrota, nova partida, menu principal e saída.
- [ ] Confirmar música e todos os efeitos sonoros; verificar volume em alto-falantes/fones.
- [ ] Exportar Windows ou Web e testar o build fora do editor.

## Limites da validação desta edição

O ambiente de preparação não tinha um executável do Godot disponível. Portanto, as verificações marcadas acima como estáticas foram realizadas, mas a importação do projeto, o parser GDScript do editor e o comportamento em runtime precisam ser confirmados no Godot instalado pela equipe. Não apresente os testes de runtime como concluídos antes de executar esta lista.

## Verificação da exportação Web

- [ ] Godot 4.7.2 Standard instalado.
- [ ] Export Templates 4.7.2 instalados.
- [ ] `EXPORTAR_WEB.bat` concluiu sem erros.
- [ ] `build/web/index.html` e arquivos `.wasm`/`.pck` foram gerados.
- [ ] Testado via HTTP local (não por `file://`).
- [ ] Testados controles, áudio, quiz, portas, progressão, vitória e derrota.
- [ ] ZIP HTML enviado ao itch.io e link público testado.
