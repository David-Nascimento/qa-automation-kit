#!/usr/bin/env bash
# Quality gate estático — Ruby/Appium/Cucumber + Karate
# Caminhos e regras vêm de .agents/quality-gate.conf (estrutura do scaffold).
#
# Uso (na raiz do repositório):
#   bash .agents/skills/static-quality-gate/scripts/quality_gate.sh              # verifica (usa a baseline, se existir)
#   bash .agents/skills/static-quality-gate/scripts/quality_gate.sh --baseline   # congela a dívida atual (bloqueadores existentes)
#   bash .agents/skills/static-quality-gate/scripts/quality_gate.sh --sem-baseline  # ignora a baseline
#
# Requer bash >= 4 (Git Bash e WSL atendem).
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGENTS_DIR="$(cd "$SCRIPT_DIR/../../.." && pwd)"
CONF="${QG_CONF:-$AGENTS_DIR/quality-gate.conf}"

MODE="check"; USE_BASELINE=1
for arg in "$@"; do
  case "$arg" in
    --baseline) MODE="baseline" ;;
    --sem-baseline) USE_BASELINE="" ;;
    -h|--help) sed -n '2,10p' "${BASH_SOURCE[0]}"; exit 0 ;;
  esac
done

# Defaults (sobrescritos pelo .conf)
RUBY_ROOT=""; FEATURES_DIRS="features"; PAGES_DIRS="features/pages"
STEPS_DIRS="features/step_definitions"; SUPPORT_DIRS="features/support"; EXTRA_RUBY_DIRS=""
CUCUMBER_DRY_RUN_ARGS="--dry-run --strict --format progress"
KARATE_ROOT=""; KARATE_FEATURES_DIRS="src/test/java"; KARATE_BUILD="auto"
FORBIDDEN_TAGS="@wip @focus"; REQUIRED_TAG_REGEX=""; ALLOW_XPATH="warn"; LINT_GHERKIN="auto"
PUTS_POLICY="warn"; PAGE_ASSERTS="block"; FILE_NAMING="any"; BASELINE_FILE=""
WEB_ROOT=""; WEB_TOOL=""; WEB_TESTS_DIRS=""; WEB_PAGES_DIRS=""
API_ALT_ROOT=""; API_ALT_TOOL=""; API_ALT_DIRS=""
PERF_ROOT=""; PERF_TOOL=""; PERF_DIRS=""
SECRETS_SCAN="on"; SECRETS_POLICY="warn"
SECURITY_TOOLS="auto"; GITLEAKS_MODE="auto"; GITLEAKS_POLICY="block"; GITLEAKS_ARGS=""; AUDIT_POLICY="warn"
SECRETS_IGNORE="(changeme|change_me|example|exemplo|placeholder|dummy|sample|your[-_ ]|<[^>]+>|\$\{|\{\{|xxxx|\*\*\*)"

if [ -f "$CONF" ]; then
  # shellcheck disable=SC1090
  source "$CONF"
else
  echo "⚠️  $CONF não encontrado — nenhuma stack ativa. Rode /mapear-projeto para gerar o conf a partir da estrutura real."
fi
[ -z "$BASELINE_FILE" ] && BASELINE_FILE="$AGENTS_DIR/quality-gate.baseline"
STACKS_ATIVAS=""
[ -n "$RUBY_ROOT" ] && [ -d "$RUBY_ROOT" ] && STACKS_ATIVAS="$STACKS_ATIVAS mobile"
[ -n "$KARATE_ROOT" ] && [ -d "$KARATE_ROOT" ] && STACKS_ATIVAS="$STACKS_ATIVAS karate"
[ -n "$WEB_ROOT" ] && [ -d "$WEB_ROOT" ] && STACKS_ATIVAS="$STACKS_ATIVAS web"
[ -n "$API_ALT_ROOT" ] && [ -d "$API_ALT_ROOT" ] && STACKS_ATIVAS="$STACKS_ATIVAS api-alt"
[ -n "$PERF_ROOT" ] && [ -d "$PERF_ROOT" ] && STACKS_ATIVAS="$STACKS_ATIVAS performance"
echo "Stacks ativas:${STACKS_ATIVAS:- nenhuma (configure o .conf ou rode /mapear-projeto)}"

TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
: > "$TMP/newkeys"; : > "$TMP/matched"
FALHAS=0; AVISOS=0; LEGADO=0
BASELINE_ATIVA=""
if [ "$MODE" = "check" ] && [ -n "$USE_BASELINE" ] && [ -s "$BASELINE_FILE" ]; then BASELINE_ATIVA=1; fi

ok()    { printf '  ✅ %s\n' "$1"; }
falha() { printf '  ❌ %s\n' "$1"; FALHAS=$((FALHAS + 1)); }
aviso() { printf '  ⚠️  %s\n' "$1"; AVISOS=$((AVISOS + 1)); }
secao() { printf '\n== %s ==\n' "$1"; }

existentes() {  # existentes <raiz> <dirs...> → imprime só as que existem
  local raiz="$1"; shift
  for d in $*; do
    local c="$raiz/$d"; [ "$raiz" = "." ] && c="$d"
    [ -e "$c" ] && printf '%s\n' "$c"
  done
}

# Chave estável (sem número de linha): regra|arquivo|conteúdo da linha
key_of() {
  local rule="$1" line="$2" path rest content
  path="${line%%:*}"; rest="${line#*:}"; content="${rest#*:}"
  content="$(printf '%s' "$content" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
  printf '%s|%s|%s' "$rule" "$path" "$content"
}

# handle_findings <regra> <block|warn> <linhas "arquivo:linha:conteudo">
handle_findings() {
  local rule="$1" nivel="$2" findings="$3" l k novos="" legado=0
  while IFS= read -r l; do
    [ -z "$l" ] && continue
    if [ "$nivel" = "block" ]; then
      k="$(key_of "$rule" "$l")"
      if [ "$MODE" = "baseline" ]; then printf '%s\n' "$k" >> "$TMP/newkeys"; legado=$((legado + 1)); continue; fi
      if [ -n "$BASELINE_ATIVA" ] && grep -Fxq -- "$k" "$BASELINE_FILE"; then
        printf '%s\n' "$k" >> "$TMP/matched"; legado=$((legado + 1)); continue
      fi
    fi
    novos+="$l"$'\n'
  done <<< "$findings"

  LEGADO=$((LEGADO + legado))
  if [ -n "$novos" ]; then
    if [ "$nivel" = "block" ]; then falha "$rule"; else aviso "$rule"; fi
    printf '%s' "$novos" | sed 's/^/      /' | head -n 40
  elif [ "$legado" -gt 0 ]; then
    if [ "$MODE" = "baseline" ]; then printf '  📌 %s — %d registrada(s) na baseline\n' "$rule" "$legado"
    else printf '  ✅ %s — sem ocorrências novas (%d legada(s) na baseline)\n' "$rule" "$legado"; fi
  else
    ok "$rule"
  fi
}

# grep_check <regra> <padrao> <block|warn> <caminhos...>
grep_check() {
  local desc="$1" padrao="$2" nivel="$3"; shift 3
  [ $# -eq 0 ] && return 0
  local achados
  achados=$(grep -rnE --include='*.rb' --include='*.feature' --include='*.js' "$padrao" "$@" 2>/dev/null \
            | grep -vE '^[^:]+:[0-9]+:[[:space:]]*#' || true)
  handle_findings "$desc" "$nivel" "$achados"
}

raiz_ok() { [ -n "$1" ] && [ -d "$1" ]; }

# grep_check_ext <extensões separadas por espaço> <regra> <padrao> <block|warn> <caminhos...>
# Como grep_check, mas para outras linguagens (web, API, performance); ignora pastas de dependências e build.
grep_check_ext() {
  local exts="$1" desc="$2" padrao="$3" nivel="$4"; shift 4
  [ $# -eq 0 ] && return 0
  local inc=() e achados
  for e in $exts; do inc+=("--include=*.$e"); done
  achados=$(grep -rnE "${inc[@]}" --exclude-dir=node_modules --exclude-dir=target --exclude-dir=build \
              --exclude-dir=.git --exclude-dir=venv --exclude-dir=.venv --exclude-dir=__pycache__ \
              -e "$padrao" "$@" 2>/dev/null \
            | grep -vE '^[^:]+:[0-9]+:[[:space:]]*(#|//)' || true)
  handle_findings "$desc" "$nivel" "$achados"
}

# ---------- Varredura de segredos (pré-check; não substitui gitleaks/SonarQube) ----------
hash_curto() {
  if command -v sha256sum >/dev/null 2>&1; then printf '%s' "$1" | sha256sum | cut -c1-12
  elif command -v shasum >/dev/null 2>&1; then printf '%s' "$1" | shasum -a 256 | cut -c1-12
  else printf '%s' "$1" | cksum | cut -d' ' -f1; fi
}

# Raízes a varrer (sem repetir: descarta raiz contida em outra, ex.: "." contém "web")
raizes_segredos() {
  local cand=() r a b skip
  for r in "$RUBY_ROOT" "$KARATE_ROOT" "$WEB_ROOT" "$API_ALT_ROOT" "$PERF_ROOT"; do
    raiz_ok "$r" || continue
    r="${r#./}"; r="${r%/}"; [ -z "$r" ] && r="."
    cand+=("$r")
  done
  for a in "${cand[@]}"; do
    skip=""
    for b in "${cand[@]}"; do
      [ "$a" = "$b" ] && continue
      if [ "$b" = "." ] || [[ "$a" == "$b"/* ]]; then skip=1; break; fi
    done
    [ -z "$skip" ] && printf '%s\n' "$a"
  done | sort -u
}

# grep_secrets <regra> <padrao> <block|warn> <filtrar_placeholders 0|1> <ignorar_maiusculas 0|1> <caminhos...>
# O valor encontrado NUNCA é impresso nem gravado na baseline: a saída traz arquivo:linha e uma referência (hash) da linha.
grep_secrets() {
  local desc="$1" padrao="$2" nivel="$3" filtrar="$4" ci="$5"; shift 5
  [ $# -eq 0 ] && return 0
  local inc=() e flags="-rnIE" achados redigido="" l rest content h arq
  for e in $SEC_EXTS; do inc+=("--include=*.$e"); done
  inc+=("--include=.env*")
  [ "$ci" = "1" ] && flags="-rnIiE"
  achados=$(grep $flags "${inc[@]}" --exclude-dir=node_modules --exclude-dir=target --exclude-dir=build \
              --exclude-dir=.git --exclude-dir=.agents --exclude-dir=venv --exclude-dir=.venv --exclude-dir=__pycache__ \
              --exclude=package-lock.json --exclude='*.min.js' --exclude='*.lock' \
              -e "$padrao" "$@" 2>/dev/null || true)
  [ "$filtrar" = "1" ] && achados=$(printf '%s\n' "$achados" | grep -viE "$SECRETS_IGNORE" || true)
  while IFS= read -r l; do
    [ -z "$l" ] && continue
    rest="${l#*:}"; content="${rest#*:}"
    content="$(printf '%s' "$content" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
    h="$(hash_curto "$content")"
    arq="${l%%:*}"; arq="${arq#./}"
    redigido+="${arq}:${rest%%:*}:possível segredo (valor ocultado, ref $h)"$'\n'
  done <<< "$achados"
  handle_findings "$desc" "$nivel" "$redigido"
}

# ---------- Segurança com ferramentas externas (só rodam se instaladas) ----------
raizes_todas() {
  local r
  for r in "$RUBY_ROOT" "$KARATE_ROOT" "$WEB_ROOT" "$API_ALT_ROOT" "$PERF_ROOT"; do
    raiz_ok "$r" || continue
    r="${r#./}"; r="${r%/}"; [ -z "$r" ] && r="."
    printf '%s\n' "$r"
  done | sort -u
}
nivel_msg() { if [ "$1" = "block" ]; then falha "$2"; else aviso "$2"; fi; }

lista_features() { find "$@" -name '*.feature' 2>/dev/null; }

gherkin_estrutura() {
  local rotulo="$1"; shift
  [ $# -eq 0 ] && return 0
  local arquivos; arquivos=$(lista_features "$@")
  [ -z "$arquivos" ] && return 0

  local sem_entao
  sem_entao=$(printf '%s\n' "$arquivos" | xargs awk '
    function fecha() { if (em && !ent) print arq ":" lin ":" tit }
    FNR == 1 { fecha(); em = 0 }
    /^[[:space:]]*(Cenário|Cenario|Esquema do Cenário|Esquema do Cenario|Delineação do Cenário|Exemplo|Scenario|Scenario Outline|Scenario Template|Example):/ {
      fecha(); em = 1; ent = 0; lin = FNR; tit = $0; arq = FILENAME; next }
    /^[[:space:]]*(Funcionalidade|Característica|Feature|Regra|Rule|Contexto|Cenário de Fundo|Background):/ { fecha(); em = 0; next }
    /^[[:space:]]*(Então|Entao|Then)[[:space:]]/ { ent = 1 }
    /^[[:space:]]*(\*|And|E)[[:space:]]+(match|status|assert)[[:space:]]/ { ent = 1 }
    END { fecha() }')
  handle_findings "Cenários sem verificação ($rotulo)" block "$sem_entao"

  local dup
  dup=$(printf '%s\n' "$arquivos" | xargs awk '
    /^[[:space:]]*(Cenário|Cenario|Esquema do Cenário|Scenario|Scenario Outline):/ {
      t = $0; sub(/^[[:space:]]+/, "", t); sub(/[[:space:]]+$/, "", t)
      n[t]++; loc[t] = loc[t] FILENAME ":" FNR ":" t "\n" }
    END { for (t in n) if (n[t] > 1) printf "%s", loc[t] }')
  handle_findings "Títulos de cenário duplicados ($rotulo)" block "$dup"
}

# Exige REQUIRED_TAG_REGEX em cada cenário (na linha de tags dele ou na da Funcionalidade)
tag_obrigatoria() {
  local rotulo="$1"; shift
  { [ -z "$REQUIRED_TAG_REGEX" ] || [ $# -eq 0 ]; } && return 0
  local arquivos; arquivos=$(lista_features "$@"); [ -z "$arquivos" ] && return 0
  local faltando
  faltando=$(printf '%s\n' "$arquivos" | xargs awk -v re="$REQUIRED_TAG_REGEX" '
    FNR == 1 { tags = ""; feat = 0 }
    /^[[:space:]]*@/ { tags = tags " " $0; next }
    /^[[:space:]]*(Funcionalidade|Característica|Feature):/ { feat = (tags ~ re); tags = ""; next }
    /^[[:space:]]*(Cenário|Cenario|Esquema do Cenário|Scenario|Scenario Outline):/ {
      if (!feat && tags !~ re) print FILENAME ":" FNR ":" $0; tags = ""; next }
    /^[[:space:]]*[^@[:space:]#]/ { tags = "" }')
  handle_findings "Cenários sem tag obrigatória /$REQUIRED_TAG_REGEX/ ($rotulo)" block "$faltando"
}

# Convenção de nome de arquivo .rb (FILE_NAMING: snake_case | camelCase | PascalCase | any)
nomes_de_arquivo() {
  local re
  case "$FILE_NAMING" in
    snake_case) re='^[a-z0-9]+(_[a-z0-9]+)*\.rb$' ;;
    camelCase)  re='^[a-z][A-Za-z0-9]*\.rb$' ;;
    PascalCase) re='^[A-Z][A-Za-z0-9]*\.rb$' ;;
    *) return 0 ;;
  esac
  [ $# -eq 0 ] && return 0
  local f b off=""
  while IFS= read -r f; do
    b="$(basename "$f")"
    [[ "$b" =~ $re ]] || off+="$f:1:nome de arquivo fora do padrão $FILE_NAMING"$'\n'
  done < <(find "$@" -name '*.rb' 2>/dev/null | sort)
  handle_findings "Nome de arquivo fora do padrão $FILE_NAMING" block "$off"
}

tags_regex() { local r; r=$(echo "$FORBIDDEN_TAGS" | sed -E 's/@//g; s/[[:space:]]+/|/g'); printf '(^|[[:space:]])@(%s)([[:space:]]|$)' "$r"; }

if [ "$MODE" = "baseline" ]; then
  echo "Modo baseline: registrando a dívida atual (bloqueadores existentes)."
elif [ -n "$BASELINE_ATIVA" ]; then
  echo "Baseline ativa: $(wc -l < "$BASELINE_FILE" | tr -d ' ') ocorrência(s) legada(s) conhecidas serão ignoradas; só o que for NOVO reprova."
fi

# ================= MOBILE =================
if [ -n "$RUBY_ROOT" ] && [ -d "$RUBY_ROOT" ]; then
  secao "Mobile (raiz: $RUBY_ROOT)"
  mapfile -t FEAT < <(existentes "$RUBY_ROOT" $FEATURES_DIRS)
  mapfile -t PAGES < <(existentes "$RUBY_ROOT" $PAGES_DIRS)
  mapfile -t STEPS < <(existentes "$RUBY_ROOT" $STEPS_DIRS)
  mapfile -t SUP < <(existentes "$RUBY_ROOT" $SUPPORT_DIRS)
  mapfile -t EXTRA < <(existentes "$RUBY_ROOT" $EXTRA_RUBY_DIRS)
  [ ${#FEAT[@]} -eq 0 ] && aviso "Nenhuma pasta de features encontrada ($FEATURES_DIRS) — confira o quality-gate.conf"
  [ ${#PAGES[@]} -eq 0 ] && aviso "Nenhuma pasta de pages encontrada ($PAGES_DIRS) — confira o quality-gate.conf"

  if command -v bundle >/dev/null && [ -f "$RUBY_ROOT/Gemfile" ]; then
    if (cd "$RUBY_ROOT" && bundle exec rubocop --format simple) >"$TMP/rubocop" 2>&1; then ok "RuboCop sem ofensas"
    else falha "RuboCop encontrou ofensas (dívida antiga: use 'rubocop --auto-gen-config' para gerar o .rubocop_todo.yml)"; tail -n 60 "$TMP/rubocop" | sed 's/^/      /'; fi

    # shellcheck disable=SC2086
    if (cd "$RUBY_ROOT" && bundle exec cucumber $CUCUMBER_DRY_RUN_ARGS) >"$TMP/cuke" 2>&1; then
      ok "Cucumber dry-run: steps definidos e sem ambiguidade"
    else
      falha "Cucumber dry-run falhou (steps indefinidos, ambíguos, pendentes ou erro de load)"
      grep -iE 'undefined|ambiguous|pending|error' "$TMP/cuke" | head -n 40 | sed 's/^/      /'
    fi
  else
    aviso "bundle/Gemfile ausente em $RUBY_ROOT — RuboCop e dry-run não executados"
  fi

  if [ "$LINT_GHERKIN" != "off" ] && [ -f "$RUBY_ROOT/.gherkin-lintrc" ] && command -v npx >/dev/null && [ ${#FEAT[@]} -gt 0 ]; then
    if (cd "$RUBY_ROOT" && npx --no-install gherkin-lint $FEATURES_DIRS) >"$TMP/glint" 2>&1; then ok "gherkin-lint sem problemas"
    else falha "gherkin-lint encontrou problemas"; head -n 60 "$TMP/glint" | sed 's/^/      /'; fi
  fi

  grep_check "Tags proibidas ($FORBIDDEN_TAGS)" "$(tags_regex)" block "${FEAT[@]}"
  grep_check "Debug esquecido (binding.pry/byebug/debugger)" '\b(binding\.pry|byebug|debugger)\b' block "${PAGES[@]}" "${STEPS[@]}" "${SUP[@]}" "${EXTRA[@]}"
  if [ "$PUTS_POLICY" != "allow" ]; then
    lvl=warn; [ "$PUTS_POLICY" = "block" ] && lvl=block
    grep_check "puts/pp em pages, steps e helpers (log ou debug esquecido?)" '^[[:space:]]*(puts|pp)[[:space:]]' "$lvl" "${PAGES[@]}" "${STEPS[@]}" "${SUP[@]}" "${EXTRA[@]}"
  fi
  grep_check "sleep em pages/steps" '\bsleep[[:space:](]' block "${PAGES[@]}" "${STEPS[@]}"
  grep_check "Driver acessado direto nos steps" '(find_element|find_elements|\$driver)' block "${STEPS[@]}"
  if [ "$PAGE_ASSERTS" != "allow" ]; then
    lvl=block; [ "$PAGE_ASSERTS" = "warn" ] && lvl=warn
    grep_check "expect/assert dentro de pages" '\b(expect|assert)[[:space:](]' "$lvl" "${PAGES[@]}"
  fi
  if [ "$ALLOW_XPATH" != "allow" ]; then
    lvl=warn; [ "$ALLOW_XPATH" = "block" ] && lvl=block
    grep_check "xpath em pages (justifique em comentário)" 'xpath' "$lvl" "${PAGES[@]}"
  fi
  nomes_de_arquivo "${PAGES[@]}" "${STEPS[@]}"
  gherkin_estrutura "mobile" "${FEAT[@]}"
  tag_obrigatoria "mobile" "${FEAT[@]}"
fi

# ================= KARATE =================
if [ -n "$KARATE_ROOT" ] && [ -d "$KARATE_ROOT" ]; then
  secao "API Karate (raiz: $KARATE_ROOT)"
  mapfile -t KF < <(existentes "$KARATE_ROOT" $KARATE_FEATURES_DIRS)
  [ ${#KF[@]} -eq 0 ] && aviso "Nenhuma pasta de features Karate encontrada ($KARATE_FEATURES_DIRS)"

  grep_check "Tags proibidas ($FORBIDDEN_TAGS)" "$(tags_regex)" block "${KF[@]}"
  grep_check "URL hardcoded em feature (use a config do scaffold)" "^[[:space:]]*(\*|Given|And)[[:space:]]+url[[:space:]]+['\"]https?://" block "${KF[@]}"
  grep_check "print esquecido" '^[[:space:]]*\*[[:space:]]+print[[:space:]]' warn "${KF[@]}"
  gherkin_estrutura "karate" "${KF[@]}"

  build="$KARATE_BUILD"
  if [ "$build" = "auto" ]; then
    if [ -f "$KARATE_ROOT/pom.xml" ]; then build=maven
    elif [ -f "$KARATE_ROOT/build.gradle" ] || [ -f "$KARATE_ROOT/build.gradle.kts" ]; then build=gradle
    else build=none; fi
  fi
  case "$build" in
    maven)
      if command -v mvn >/dev/null; then
        if (cd "$KARATE_ROOT" && mvn -q -DskipTests test-compile) >"$TMP/build" 2>&1; then ok "Projeto Karate compila (Maven)"
        else falha "Falha ao compilar (Maven)"; tail -n 40 "$TMP/build" | sed 's/^/      /'; fi
      else aviso "mvn não instalado — compilação não verificada"; fi ;;
    gradle)
      gw="gradle"; [ -x "$KARATE_ROOT/gradlew" ] && gw="./gradlew"
      if (cd "$KARATE_ROOT" && $gw -q compileTestJava) >"$TMP/build" 2>&1; then ok "Projeto Karate compila (Gradle)"
      else falha "Falha ao compilar (Gradle)"; tail -n 40 "$TMP/build" | sed 's/^/      /'; fi ;;
    *) aviso "Build Karate não verificado" ;;
  esac
fi

# ================= WEB E2E (Playwright / Cypress / Selenium) =================
if raiz_ok "$WEB_ROOT"; then
  secao "Web E2E (raiz: $WEB_ROOT${WEB_TOOL:+, $WEB_TOOL})"
  mapfile -t WT < <(existentes "$WEB_ROOT" $WEB_TESTS_DIRS)
  mapfile -t WP < <(existentes "$WEB_ROOT" $WEB_PAGES_DIRS)
  [ ${#WT[@]} -eq 0 ] && aviso "Nenhuma pasta de testes web encontrada ($WEB_TESTS_DIRS) — confira o quality-gate.conf"
  WEB_EXTS="ts tsx js jsx mjs cjs java kt py feature"

  grep_check_ext "$WEB_EXTS" "Espera fixa em testes web (sleep/waitForTimeout/cy.wait(ms))" \
    '(waitForTimeout[[:space:]]*\(|cy\.wait[[:space:]]*\([[:space:]]*[0-9]|Thread\.sleep|\btime\.sleep|\bsleep[[:space:]]*\()' block "${WT[@]}" "${WP[@]}"
  grep_check_ext "$WEB_EXTS" "Foco em teste (.only/fit/fdescribe)" \
    '(\b(test|it|describe|context)\.only[[:space:]]*\(|\b(fit|fdescribe)[[:space:]]*\()' block "${WT[@]}" "${WP[@]}"
  grep_check_ext "$WEB_EXTS" "Debug esquecido em testes web (debugger/page.pause/cy.debug/cy.pause)" \
    '(\bdebugger\b|page\.pause[[:space:]]*\(|cy\.debug[[:space:]]*\(|cy\.pause[[:space:]]*\()' block "${WT[@]}" "${WP[@]}"
  grep_check_ext "$WEB_EXTS" "URL hardcoded em testes web (use baseURL/config)" \
    '(goto|visit|\.get)[[:space:]]*\([[:space:]]*f?[^[:alnum:][:space:]_(]https?://' block "${WT[@]}" "${WP[@]}"
  if [ "$PUTS_POLICY" != "allow" ]; then
    lvl=warn; [ "$PUTS_POLICY" = "block" ] && lvl=block
    grep_check_ext "$WEB_EXTS" "console.log/print em testes web (log ou debug esquecido?)" \
      '(console\.log[[:space:]]*\(|System\.out\.print|^[[:space:]]*print[[:space:]]*\()' "$lvl" "${WT[@]}" "${WP[@]}"
  fi
  if [ "$PAGE_ASSERTS" != "allow" ]; then
    lvl=block; [ "$PAGE_ASSERTS" = "warn" ] && lvl=warn
    grep_check_ext "$WEB_EXTS" "expect/assert dentro de pages web" \
      '(\bexpect[[:space:]]*\(|\bassert[A-Za-z]*[[:space:]]*\(|^[[:space:]]*assert[[:space:]])' "$lvl" "${WP[@]}"
  fi
  if [ "$ALLOW_XPATH" != "allow" ]; then
    lvl=warn; [ "$ALLOW_XPATH" = "block" ] && lvl=block
    grep_check_ext "$WEB_EXTS" "xpath em pages web (justifique em comentário)" '[Xx][Pp]ath' "$lvl" "${WP[@]}"
  fi
  grep_check_ext "feature" "Tags proibidas ($FORBIDDEN_TAGS)" "$(tags_regex)" block "${WT[@]}"
  gherkin_estrutura "web" "${WT[@]}"
  tag_obrigatoria "web" "${WT[@]}"
fi

# ================= API — outras stacks (REST Assured / Postman / pytest) =================
if raiz_ok "$API_ALT_ROOT"; then
  secao "API outras stacks (raiz: $API_ALT_ROOT${API_ALT_TOOL:+, $API_ALT_TOOL})"
  mapfile -t AT < <(existentes "$API_ALT_ROOT" $API_ALT_DIRS)
  [ ${#AT[@]} -eq 0 ] && aviso "Nenhuma pasta de testes de API encontrada ($API_ALT_DIRS) — confira o quality-gate.conf"
  API_CODE_EXTS="java kt py js ts"

  grep_check_ext "$API_CODE_EXTS" "URL hardcoded em teste de API (use configuração/ambiente)" \
    '(baseUri|baseURI|setBaseUri|base_url|BASE_URL|requests\.(get|post|put|patch|delete|head|request)|\.(get|post|put|patch|delete))[[:space:]]*[(=][[:space:]]*f?[^[:alnum:][:space:]_(]https?://' block "${AT[@]}"
  grep_check_ext "json" "URL hardcoded em coleção Postman (use {{baseUrl}})" \
    '"raw":[[:space:]]*"https?://' block "${AT[@]}"
  grep_check_ext "java kt py" "Espera fixa em teste de API (Thread.sleep/time.sleep)" \
    '(Thread\.sleep|\btime\.sleep)' warn "${AT[@]}"

  sem_timeout=$(grep -rnE --include='*.py' --exclude-dir=venv --exclude-dir=.venv --exclude-dir=__pycache__ \
      'requests\.(get|post|put|patch|delete|head|request)[[:space:]]*\(' "${AT[@]}" 2>/dev/null \
      | grep -v 'timeout' | grep -vE ':[0-9]+:[[:space:]]*#' || true)
  handle_findings "requests sem timeout (a biblioteca não tem timeout padrão; centralize em um cliente/sessão)" warn "$sem_timeout"
fi

# ================= PERFORMANCE (k6 / JMeter) =================
if raiz_ok "$PERF_ROOT"; then
  secao "Performance (raiz: $PERF_ROOT${PERF_TOOL:+, $PERF_TOOL})"
  mapfile -t PT < <(existentes "$PERF_ROOT" $PERF_DIRS)
  [ ${#PT[@]} -eq 0 ] && aviso "Nenhuma pasta de scripts de performance encontrada ($PERF_DIRS) — confira o quality-gate.conf"

  grep_check_ext "js ts mjs" "URL hardcoded em script k6 (use __ENV)" \
    '(http\.[a-z]+[[:space:]]*\([[:space:]]*[^[:alnum:][:space:]_(]https?://|http\.request[[:space:]]*\([^,]*,[[:space:]]*[^[:alnum:][:space:]_(]https?://)' block "${PT[@]}"
  grep_check_ext "js ts mjs" "console.log em script k6 (degrada o gerador de carga)" \
    'console\.log[[:space:]]*\(' warn "${PT[@]}"

  sem_thr=""
  while IFS= read -r f; do
    [ -z "$f" ] && continue
    if grep -q 'export default' "$f" && ! grep -q 'thresholds' "$f"; then
      sem_thr+="$f:1:script k6 sem thresholds (sem critério de aprovação automático; se estão em módulo importado, registre na baseline)"$'\n'
    fi
  done < <(grep -rlE --include='*.js' --include='*.ts' --include='*.mjs' --exclude-dir=node_modules 'k6/http' "${PT[@]}" 2>/dev/null)
  handle_findings "Script k6 sem thresholds" block "$sem_thr"

  grep_check_ext "jmx" "Host literal em plano JMeter (use \${__P(...)} / variável)" \
    'HTTPSampler\.domain">[^$<][^<]*<' block "${PT[@]}"
  grep_check_ext "jmx" "Listener gráfico habilitado em plano JMeter (distorce a carga)" \
    'guiclass="(ViewResultsFullVisualizer|GraphVisualizer|StatVisualizer|TableVisualizer|AssertionVisualizer)"[^>]*enabled="true"' warn "${PT[@]}"

  sem_assert=""
  while IFS= read -r f; do
    [ -z "$f" ] && continue
    grep -q 'Assertion' "$f" || sem_assert+="$f:1:plano JMeter sem nenhuma assertion (status/conteúdo)"$'\n'
  done < <(find "${PT[@]}" -name '*.jmx' 2>/dev/null)
  handle_findings "Plano JMeter sem assertions" block "$sem_assert"
fi

# ================= SEGREDOS (todas as frentes) =================
if [ "$SECRETS_SCAN" != "off" ]; then
  mapfile -t SEC_ROOTS < <(raizes_segredos)
  if [ ${#SEC_ROOTS[@]} -gt 0 ]; then
    secao "Segredos (pré-check; o valor nunca é exibido)"
    SEC_EXTS="rb feature js ts tsx jsx mjs cjs java kt py json yml yaml jmx properties env sh"
    grep_secrets "Segredo de alta confiança (chave privada, AWS, GitHub, Slack, Google, JWT, credencial em URL)" \
      '(-----BEGIN ([A-Z]+ )?PRIVATE KEY-----|\b(AKIA|ASIA)[0-9A-Z]{16}\b|\bgh[pousr]_[A-Za-z0-9]{36,}|\bxox[baprs]-[A-Za-z0-9-]{10,}|\bAIza[0-9A-Za-z_-]{35}\b|\beyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}|[a-zA-Z][a-zA-Z0-9+.-]*://[^/[:space:]:@]+:[^/[:space:]@]{3,}@[A-Za-z0-9.-]+)' \
      block 0 0 "${SEC_ROOTS[@]}"
    grep_secrets "Bearer token hardcoded" 'Bearer [A-Za-z0-9._-]{20,}' block 1 0 "${SEC_ROOTS[@]}"
    if [ "$SECRETS_POLICY" != "allow" ]; then
      lvl=warn; [ "$SECRETS_POLICY" = "block" ] && lvl=block
      grep_secrets "Senha/segredo literal em código ou dados (use variável de ambiente)" \
        "(password|passwd|pwd|senha|secret|segredo|api[_-]?key|apikey|access[_-]?key|auth[_-]?token|client[_-]?secret|private[_-]?key)[A-Za-z0-9_-]*[\"']?[[:space:]]*[:=][[:space:]]*[\"'][^\"'<>\$ {}]{6,}[\"']" \
        "$lvl" 1 1 "${SEC_ROOTS[@]}"
    fi
  fi
fi

# ================= SEGURANÇA — ferramentas externas (gitleaks, npm audit, pip-audit, bundler-audit) =================
if [ "$SECURITY_TOOLS" != "off" ]; then
  secao "Segurança (ferramentas externas; só rodam se estiverem instaladas)"
  EXT_RAN=0

  if command -v gitleaks >/dev/null 2>&1; then
    EXT_RAN=1
    gl_args="--source . --redact --no-banner"
    case "$GITLEAKS_MODE" in
      dir) gl_args="$gl_args --no-git" ;;
      git) : ;;
      *) [ -d .git ] || gl_args="$gl_args --no-git" ;;
    esac
    # shellcheck disable=SC2086
    gitleaks detect $gl_args $GITLEAKS_ARGS >"$TMP/gitleaks" 2>&1; rc=$?
    if [ "$rc" -eq 0 ]; then ok "gitleaks: nenhum segredo encontrado"
    elif [ "$rc" -eq 1 ]; then
      nivel_msg "$GITLEAKS_POLICY" "gitleaks encontrou segredos (valores ocultados). Rotacione-os; para dívida antiga use --baseline-path do gitleaks em GITLEAKS_ARGS"
      grep -E 'File:|Line:|RuleID:|Commit:' "$TMP/gitleaks" | head -n 40 | sed 's/^/      /'
    else
      aviso "gitleaks falhou (código $rc) — segredos não verificados por ele"; tail -n 8 "$TMP/gitleaks" | sed 's/^/      /'
    fi
  fi

  mapfile -t TODAS < <(raizes_todas)
  for r in "${TODAS[@]}"; do
    if [ -f "$r/package.json" ] && command -v npm >/dev/null 2>&1; then
      EXT_RAN=1
      if [ ! -f "$r/package-lock.json" ] && [ ! -f "$r/npm-shrinkwrap.json" ]; then
        aviso "npm audit não executado em $r: sem package-lock.json (commite o lockfile)"
      else
        (cd "$r" && npm audit --audit-level=high) >"$TMP/npmaudit" 2>&1; rc=$?
        if [ "$rc" -eq 0 ]; then ok "npm audit ($r): sem vulnerabilidades high/critical"
        elif grep -q 'Severity:' "$TMP/npmaudit"; then
          nivel_msg "$AUDIT_POLICY" "npm audit ($r): vulnerabilidades high/critical em dependências"
          grep -E 'Severity:|^[a-z@]' "$TMP/npmaudit" | head -n 20 | sed 's/^/      /'
        else aviso "npm audit ($r) não conseguiu consultar (rede ou registro?) — não verificado"; fi
      fi
    fi
    if command -v pip-audit >/dev/null 2>&1; then
      for req in "$r"/requirements*.txt; do
        [ -f "$req" ] || continue
        EXT_RAN=1
        pip-audit -r "$req" >"$TMP/pipaudit" 2>&1; rc=$?
        if [ "$rc" -eq 0 ]; then ok "pip-audit ($req): sem vulnerabilidades conhecidas"
        elif grep -qE 'Found [0-9]+ known vulnerabilit' "$TMP/pipaudit"; then
          nivel_msg "$AUDIT_POLICY" "pip-audit ($req): dependências com vulnerabilidade conhecida"
          head -n 20 "$TMP/pipaudit" | sed 's/^/      /'
        else aviso "pip-audit ($req) não conseguiu consultar — não verificado"; fi
      done
    fi
    if [ -f "$r/Gemfile.lock" ] && command -v bundle-audit >/dev/null 2>&1; then
      EXT_RAN=1
      (cd "$r" && bundle-audit check --update) >"$TMP/bundleaudit" 2>&1; rc=$?
      if [ "$rc" -eq 0 ]; then ok "bundler-audit ($r): sem vulnerabilidades conhecidas"
      elif grep -q 'Vulnerabilities found' "$TMP/bundleaudit"; then
        nivel_msg "$AUDIT_POLICY" "bundler-audit ($r): gems com vulnerabilidade conhecida"
        grep -E 'Name:|Version:|Advisory:|Criticality:' "$TMP/bundleaudit" | head -n 24 | sed 's/^/      /'
      else aviso "bundler-audit ($r) não conseguiu atualizar/consultar — não verificado"; fi
    fi
  done

  if [ "$EXT_RAN" -eq 0 ]; then
    echo "  ℹ️  Nenhuma ferramenta aplicável instalada (gitleaks, npm, pip-audit, bundle-audit) — etapa pulada. Instale-as ou cubra isto no CI."
  fi
fi

if ! raiz_ok "$RUBY_ROOT" && ! raiz_ok "$KARATE_ROOT" && ! raiz_ok "$WEB_ROOT" && ! raiz_ok "$API_ALT_ROOT" && ! raiz_ok "$PERF_ROOT"; then
  aviso "Nenhuma raiz (RUBY_ROOT, KARATE_ROOT, WEB_ROOT, API_ALT_ROOT, PERF_ROOT) existe — ajuste .agents/quality-gate.conf"
fi

# ================= RESULTADO =================
secao "Resultado"
if [ "$MODE" = "baseline" ]; then
  sort -u "$TMP/newkeys" > "$BASELINE_FILE"
  printf '📌 Baseline gerada: %d ocorrência(s) legada(s) em %s\n' "$(wc -l < "$BASELINE_FILE" | tr -d ' ')" "$BASELINE_FILE"
  echo "   Commite este arquivo. A partir de agora só o que for NOVO reprova. Corrija a dívida aos poucos e rode --baseline de novo para atualizar."
  [ "$FALHAS" -gt 0 ] && echo "   (Itens não congeláveis ainda reprovam: RuboCop, dry-run, gherkin-lint e compilação.)"
  [ "$FALHAS" -gt 0 ] && exit 1
  exit 0
fi

if [ -n "$BASELINE_ATIVA" ]; then
  obsoletas=$(grep -Fvxf "$TMP/matched" "$BASELINE_FILE" | grep -c . || true)
  [ "${obsoletas:-0}" -gt 0 ] && aviso "$obsoletas ocorrência(s) da baseline já foram corrigidas — rode com --baseline para atualizá-la"
fi

if [ "$FALHAS" -gt 0 ]; then
  printf '❌ REPROVADO — %d bloqueador(es) novo(s), %d legado(s) ignorado(s) pela baseline, %d aviso(s)\n' "$FALHAS" "$LEGADO" "$AVISOS"
  exit 1
fi
printf '✅ APROVADO — 0 bloqueadores novos, %d legado(s) na baseline, %d aviso(s)\n' "$LEGADO" "$AVISOS"
exit 0
