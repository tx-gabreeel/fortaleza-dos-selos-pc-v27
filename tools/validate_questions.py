#!/usr/bin/env python3
"""Validador automático dos bancos de questões de Análise Combinatória."""
import json
import glob
import sys

def validate():
    files = sorted(glob.glob("assets/data/questions/fase*.json"))
    if not files:
        print("ERRO: Nenhum arquivo fase*.json encontrado.")
        sys.exit(1)

    seen_ids = set()
    errors = 0

    for path in files:
        with open(path, "r", encoding="utf-8") as f:
            data = json.load(f)

        questoes = data.get("questoes", [])
        print(f"Verificando {path}: {len(questoes)} questões encontradas.")

        if not (10 <= len(questoes) <= 20):
            print(f"  AVISO: {path} possui {len(questoes)} questões (recomendado: 10 a 20).")

        for q in questoes:
            qid = q.get("id", "SEM_ID")
            if qid in seen_ids:
                print(f"  ERRO: ID duplicado '{qid}' em {path}")
                errors += 1
            seen_ids.add(qid)

            alts = q.get("alternativas", [])
            correta = q.get("correta", -1)
            if len(alts) != 5:
                print(f"  ERRO: {qid} deve ter exatamente 5 alternativas (tem {len(alts)}).")
                errors += 1
            if not (0 <= correta < len(alts)):
                print(f"  ERRO: Índice 'correta' inválido ({correta}) em {qid}.")
                errors += 1
            if len(set(alts)) != len(alts):
                print(f"  ERRO: Alternativas duplicadas em {qid}.")
                errors += 1

    if errors > 0:
        print(f"\nFALHA: {errors} erro(s) encontrado(s).")
        sys.exit(1)
    print("\nSUCESSO: Todos os bancos de questões estão íntegros e validados!")

if __name__ == "__main__":
    validate()
