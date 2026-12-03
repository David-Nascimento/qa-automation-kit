# Contribuindo

> O kit é proprietário. Contribuições são aceitas apenas se você concordar que o autor passa a deter os direitos sobre o que enviar (cessão ao autor).

Obrigado por ajudar! Regras curtas:

1. Abra uma issue antes de mudanças grandes.
2. Uma mudança por PR; descreva o *porquê*.
3. Atualize o `CHANGELOG.md` (seção *Não lançado*) e o `README.md` quando algo mudar na estrutura.
4. Rode a validação local (abaixo) antes de abrir o PR.

## Criando uma skill nova

```
.agents/skills/<nome-em-kebab-case>/SKILL.md
```

O `SKILL.md` precisa começar com frontmatter:

```markdown
---
name: <nome-igual-ao-da-pasta>
description: <uma linha: o que faz e quando usar>
---

# Título

Instruções objetivas, em português.
```

Tipos: **conhecimento** (consultada pelas outras), **`revisor-*`** (revisa código/artefatos), **comando** (acionada por `.gemini/commands/<nome>.toml`).
Se criar um comando, siga o formato dos `.toml` existentes.

## Validação local

```bash
# frontmatter das skills
for f in .agents/skills/*/SKILL.md; do
  d=$(basename "$(dirname "$f")")
  head -1 "$f" | grep -q '^---$' && grep -q "^name: $d$" "$f" && grep -q '^description: .\+' "$f" || echo "inválida: $f"
done

# gate nos exemplos (bom=0, ruim≠0)
cd exemplos/projeto-bom && QG_CONF="$PWD/quality-gate.conf" bash ../../.agents/skills/static-quality-gate/scripts/quality_gate.sh
```

## Conteúdo

Não inclua dados internos de empresas, URLs privadas, tokens ou nomes de clientes.
