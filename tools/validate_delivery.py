#!/usr/bin/env python3
"""Validação estática do pacote Fortaleza dos Selos V26.

Execute na raiz do projeto: python tools/validate_delivery.py
Este utilitário não substitui a importação/teste de runtime no Godot.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
EXPECTED_META = {
    1: ("Fácil", 1),
    2: ("Básico", 2),
    3: ("Intermediário", 2),
    4: ("Avançado", 3),
    5: ("Difícil", 4),
}
errors: list[str] = []
checks: list[str] = []


def ok(message: str) -> None:
    checks.append(message)
    print(f"[OK] {message}")


def fail(message: str) -> None:
    errors.append(message)
    print(f"[ERRO] {message}")


# 1) Bancos de questões e regras do enunciado.
question_ids: set[str] = set()
question_texts: set[str] = set()
total_questions = 0
total_required = 0
for floor in range(1, 6):
    path = ROOT / "assets" / "data" / "questions" / f"fase{floor}.json"
    if not path.is_file():
        fail(f"Banco ausente: {path.relative_to(ROOT)}")
        continue
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except Exception as exc:  # noqa: BLE001
        fail(f"JSON inválido em {path.relative_to(ROOT)}: {exc}")
        continue

    expected_level, expected_hits = EXPECTED_META[floor]
    if data.get("fase") != floor:
        fail(f"fase{floor}.json: campo 'fase' deveria ser {floor}")
    if data.get("nivel") != expected_level:
        fail(f"fase{floor}.json: nível esperado '{expected_level}', recebido '{data.get('nivel')}'")
    if data.get("acertos_para_avancar") != expected_hits:
        fail(f"fase{floor}.json: meta esperada {expected_hits}, recebida {data.get('acertos_para_avancar')}")

    questions = data.get("questoes")
    if not isinstance(questions, list) or not 10 <= len(questions) <= 20:
        fail(f"fase{floor}.json: banco deve ter entre 10 e 20 questões")
        continue
    if len(questions) != 15:
        fail(f"fase{floor}.json: edição de entrega espera 15 questões; encontrou {len(questions)}")

    for index, question in enumerate(questions, start=1):
        qid = question.get("id", f"fase{floor}_item{index}")
        if qid in question_ids:
            fail(f"ID duplicado: {qid}")
        question_ids.add(qid)
        statement = str(question.get("enunciado", "")).strip()
        if not statement:
            fail(f"{qid}: enunciado vazio")
        normalized_statement = re.sub(r"\s+", " ", statement).casefold()
        if normalized_statement in question_texts:
            fail(f"{qid}: enunciado repetido em outro item")
        question_texts.add(normalized_statement)

        alternatives = question.get("alternativas")
        if not isinstance(alternatives, list) or len(alternatives) != 5:
            fail(f"{qid}: deve conter exatamente cinco alternativas")
        elif len({str(value).strip().casefold() for value in alternatives}) != 5:
            fail(f"{qid}: possui alternativas duplicadas")

        correct = question.get("correta")
        if not isinstance(correct, int) or isinstance(correct, bool) or not isinstance(alternatives, list) or not 0 <= correct < len(alternatives):
            fail(f"{qid}: índice da alternativa correta inválido")
        if not str(question.get("resolucao", "")).strip():
            fail(f"{qid}: resolução matemática ausente")
        if question.get("fase") != floor:
            fail(f"{qid}: campo fase inconsistente")

    total_questions += len(questions)
    total_required += expected_hits
    ok(f"Fase {floor}: {len(questions)} questões, cinco alternativas e resoluções presentes; meta {expected_hits} ({expected_level})")

if total_questions == 75:
    ok("Total de 75 questões (15 por fase)")
else:
    fail(f"Total de questões deveria ser 75; encontrado {total_questions}")
if total_required == 12:
    ok("Soma de metas de progressão = 12 Selos (1 + 2 + 2 + 3 + 4)")
else:
    fail(f"Soma das metas deveria ser 12; encontrada {total_required}")

# 2) Recursos estáticos referenciados no projeto.
missing_resources: list[str] = []
skipped_dynamic = 0
resource_pattern = re.compile(r"res://[^\s\"'\),]+")
for source in ROOT.rglob("*"):
    if not source.is_file() or source.suffix.lower() not in {".gd", ".tscn", ".tres", ".godot", ".gdshader"}:
        continue
    try:
        content = source.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        continue
    for match in resource_pattern.findall(content):
        resource = match.rstrip(".;]")
        if any(token in resource for token in ("%", "{", "}")):
            skipped_dynamic += 1
            continue
        target = ROOT / resource.removeprefix("res://")
        if not target.exists():
            missing_resources.append(f"{source.relative_to(ROOT)} -> {resource}")

if missing_resources:
    for item in missing_resources:
        fail(f"Recurso res:// ausente: {item}")
else:
    ok("Todos os caminhos res:// estáticos encontrados nos scripts/cenas/configuração existem")
if skipped_dynamic:
    ok(f"{skipped_dynamic} referência(s) dinâmicas com placeholder foram ignoradas na checagem de caminhos")

# 3) Recursos críticos e estrutura de projeto.
project_file = ROOT / "project.godot"
if project_file.is_file():
    config = project_file.read_text(encoding="utf-8")
    if 'run/main_scene="res://src/scenes/MainMenu.tscn"' not in config:
        fail("A cena principal não está configurada para MainMenu.tscn")
    else:
        ok("Cena inicial configurada para MainMenu.tscn")
    for autoload in ("EventBus", "GameState", "MathEngine", "AudioManager"):
        if f'{autoload}="*res://' not in config:
            fail(f"Autoload ausente: {autoload}")
    ok("Autoloads EventBus, GameState, MathEngine e AudioManager declarados")
else:
    fail("project.godot ausente")

for audio_file in sorted((ROOT / "assets" / "audio").glob("*.ogg")):
    if audio_file.stat().st_size < 1000:
        fail(f"Áudio vazio ou pequeno demais: {audio_file.name}")
    elif audio_file.read_bytes()[:4] != b"OggS":
        fail(f"Cabeçalho OGG inválido: {audio_file.name}")
if len(list((ROOT / "assets" / "audio").glob("*.ogg"))) >= 7:
    ok("Trilha e efeitos OGG presentes e com cabeçalho válido")
else:
    fail("Esperados ao menos sete arquivos OGG na pasta assets/audio")

for required in (
    "docs/Banco_de_Questoes_Gabarito_Comentado.docx",
    "docs/Banco_de_Questoes_Gabarito_Comentado.md",
    "docs/Relatorio_Tecnico_Fortaleza_dos_Selos.docx",
    "docs/Roteiro_de_Demonstracao.docx",
    "docs/Apresentacao_Fortaleza_dos_Selos.pptx",
    "docs/Apresentacao_Fortaleza_dos_Selos.pdf",
    "docs/Especificacao_Projeto_2.pdf",
    "docs/INDICE_DA_ENTREGA.md",
    "docs/GITHUB_PUBLICACAO.md",
    "docs/QA_CHECKLIST.md",
):
    if not (ROOT / required).is_file():
        fail(f"Material de entrega ausente: {required}")
if not errors:
    ok("Materiais acadêmicos e de publicação presentes")

# 4) Cena e arquivos principais.
for path in ("src/scenes/MainMenu.tscn", "src/scenes/dungeon_room.tscn", "src/scenes/hud.tscn", "src/scenes/question_modal.tscn"):
    if not (ROOT / path).is_file():
        fail(f"Cena obrigatória ausente: {path}")
if not errors:
    ok("Cenas principais encontradas")

print("\nResumo: %d verificações informativas; %d erro(s)." % (len(checks), len(errors)))
if errors:
    sys.exit(1)
print("VALIDAÇÃO ESTÁTICA CONCLUÍDA. Abra o projeto no Godot para validar parsing/importação e runtime.")
