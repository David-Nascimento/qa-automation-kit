#!/usr/bin/env ruby
# frozen_string_literal: true

# Gera o relatório de casos de teste (Markdown) a partir de TODOS os .feature do projeto.
# Mobile (Cucumber, pt/en), API (Karate), Web e API em outras stacks (somente arquivos .feature). Somente biblioteca padrão do Ruby — sem gems.
#
# Uso (na raiz do repositório):
#   ruby .agents/skills/documentar-features/scripts/gerar_relatorio.rb
#   ruby ... --saida docs/relatorio-testes/relatorio-features.md --tipo todos
#   ruby ... --pendentes      # imprime (JSON) os casos ainda sem Objetivo/Critérios enriquecidos
#
# Caminhos vêm de .agents/quality-gate.conf quando existir; senão varre o repositório.

require 'optparse'
require 'json'
require 'time'
require 'fileutils'
require 'pathname'

Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = Encoding::UTF_8

Step     = Struct.new(:keyword, :text, :type, :table, :doc, :line)
Scenario = Struct.new(:name, :outline, :tags, :line, :steps, :headers, :rows)
Feature  = Struct.new(:path, :rel, :name, :description, :tags, :background, :scenarios, :kind)

RE_FEATURE    = /\A(?:Funcionalidade|Característica|Caracteristica|Feature|Business Need|Ability):\s*(.*)\z/.freeze
RE_BACKGROUND = /\A(?:Contexto|Cenário de Fundo|Cenario de Fundo|Background):\s*(.*)\z/.freeze
RE_OUTLINE    = /\A(?:Esquema do Cenário|Esquema do Cenario|Delineação do Cenário|Delineacao do Cenario|Scenario Outline|Scenario Template):\s*(.*)\z/.freeze
RE_SCENARIO   = /\A(?:Cenário|Cenario|Exemplo|Scenario|Example):\s*(.*)\z/.freeze
RE_EXAMPLES   = /\A(?:Exemplos|Cenários|Cenarios|Examples|Scenarios):\s*(.*)\z/.freeze
RE_RULE       = /\A(?:Regra|Rule):\s*(.*)\z/.freeze
RE_STEP       = /\A(Dado|Dada|Dados|Dadas|Given|Quando|When|Então|Entao|Then|E|And|Mas|But|\*)\s+(.*)\z/.freeze

IGNORED_DIRS = %r{(?:\A|/)(?:node_modules|target|build|vendor|\.git|reports|\.agents)(?:/|\z)}.freeze
API_SETUP    = /\A(?:url|path|param|params|header|headers|cookie|cookies|form|multipart|request|def|set|remove|call|callonce|configure|text|json|xml|table|replace|eval|read)\b/.freeze

def kw_type(keyword)
  case keyword
  when 'Dado', 'Dada', 'Dados', 'Dadas', 'Given' then :given
  when 'Quando', 'When' then :when
  when 'Então', 'Entao', 'Then' then :then
  end
end

# ------------------------------------------------------------------ parser
def read_text(path)
  File.binread(path).force_encoding('UTF-8').delete_prefix("﻿").scrub('?')
end

def parse_feature(path, rel)
  feat = Feature.new(path, rel, nil, [], [], [], [], :mobile)
  pending = []
  mode = :none
  target = nil
  scenario = nil
  last_step = nil
  prev_type = :given
  in_doc = false
  doc_delim = nil
  example_header = nil

  read_text(path).each_line.with_index(1) do |raw, n|
    line = raw.strip

    if in_doc
      if line == doc_delim
        in_doc = false
      else
        last_step&.doc&.push(line)
      end
      next
    end

    next if line.empty? || line.start_with?('#')

    if line.start_with?('"""', '```')
      in_doc = true
      doc_delim = line[0, 3]
      last_step&.doc = [] if last_step && last_step.doc.nil?
      next
    end

    if line.start_with?('@')
      pending.concat(line.split(/\s+/).take_while { |t| !t.start_with?('#') }.select { |t| t.start_with?('@') })
      next
    end

    if line.start_with?('|')
      cells = line.sub(/\A\|/, '').sub(/\|\z/, '').split('|', -1).map(&:strip)
      if mode == :examples && scenario
        if example_header.nil?
          example_header = cells
          cells.each { |h| scenario.headers << h unless scenario.headers.include?(h) }
        else
          scenario.rows << example_header.zip(cells).to_h
        end
      elsif last_step
        (last_step.table ||= []) << cells
      end
      next
    end

    if (m = RE_FEATURE.match(line))
      feat.name = m[1]
      feat.tags = pending
      pending = []
      mode = :desc
    elsif RE_BACKGROUND.match?(line)
      mode = :background
      target = feat.background
      pending = []
      prev_type = :given
      last_step = nil
    elsif RE_RULE.match?(line)
      mode = :none
      pending = []
    elsif (m = RE_OUTLINE.match(line)) || (m = RE_SCENARIO.match(line))
      outline = RE_OUTLINE.match?(line)
      scenario = Scenario.new(m[1], outline, (feat.tags + pending).uniq, n, [], [], [])
      feat.scenarios << scenario
      target = scenario.steps
      mode = :scenario
      pending = []
      prev_type = :given
      last_step = nil
    elsif RE_EXAMPLES.match?(line)
      mode = :examples
      example_header = nil
      pending = []
    elsif %i[background scenario].include?(mode) && (m = RE_STEP.match(line))
      type = kw_type(m[1]) || prev_type
      step = Step.new(m[1], m[2].strip, type, nil, nil, n)
      target << step
      last_step = step
      prev_type = type
    elsif mode == :desc
      feat.description << line
    end
  end
  feat
end

def reclassify_api!(steps)
  steps.each do |s|
    case s.text[/\A\w+/]
    when 'match', 'status', 'assert' then s.type = :then
    when 'method' then s.type = :when
    else s.type = :given if s.keyword == '*' && s.text =~ API_SETUP
    end
  end
end

# ------------------------------------------------------------------ descoberta
def read_conf(root)
  path = File.join(root, '.agents', 'quality-gate.conf')
  return {} unless File.exist?(path)

  read_text(path).each_line.each_with_object({}) do |l, h|
    h[Regexp.last_match(1)] = Regexp.last_match(2) if l =~ /\A\s*([A-Z_]+)="([^"]*)"/
  end
end

def feature_files(root, base, dirs)
  return [] if base.nil?

  dirs.split.flat_map do |d|
    dir = File.join(root, base, d)
    File.directory?(dir) ? Dir.glob(File.join(dir, '**', '*.feature')) : []
  end
end

def relative(root, path)
  Pathname.new(path).cleanpath.relative_path_from(Pathname.new(root).cleanpath).to_s.tr('\\', '/')
end

def discover(root)
  conf = read_conf(root)
  api = []
  mobile = []
  web = []
  api_alt = []
  if conf['KARATE_ROOT'].to_s != '' || conf['RUBY_ROOT'].to_s != '' || conf['WEB_ROOT'].to_s != '' || conf['API_ALT_ROOT'].to_s != ''
    api = feature_files(root, conf['KARATE_ROOT'].to_s == '' ? nil : conf['KARATE_ROOT'],
                        conf.fetch('KARATE_FEATURES_DIRS', 'src/test/java'))
    mobile = feature_files(root, conf['RUBY_ROOT'].to_s == '' ? nil : conf['RUBY_ROOT'],
                           conf.fetch('FEATURES_DIRS', 'features'))
    # Web e API em outras stacks: só entram as .feature (Gherkin). Specs Playwright/Cypress, pytest, Postman e k6 não têm Gherkin.
    web = feature_files(root, conf['WEB_ROOT'].to_s == '' ? nil : conf['WEB_ROOT'],
                        conf['WEB_TESTS_DIRS'].to_s == '' ? '.' : conf['WEB_TESTS_DIRS'])
    api_alt = feature_files(root, conf['API_ALT_ROOT'].to_s == '' ? nil : conf['API_ALT_ROOT'],
                            conf['API_ALT_DIRS'].to_s == '' ? '.' : conf['API_ALT_DIRS'])
  else
    all = Dir.glob(File.join(root, '**', '*.feature')).reject { |p| IGNORED_DIRS.match?(relative(root, p)) }
    all.each do |p|
      (read_text(p) =~ /^\s*(?:\*|Given|When|And)\s+(?:url|path|method)\b/ ? api : mobile) << p
    end
  end
  # prioridade quando a mesma .feature cai em mais de uma raiz: Karate > web > API outra stack > mobile
  api = api.uniq
  web = web.uniq - api
  api_alt = api_alt.uniq - api - web
  mobile = mobile.uniq - api - web - api_alt
  [mobile.sort.map { |p| [p, :mobile] }, api.sort.map { |p| [p, :api] },
   web.sort.map { |p| [p, :web] }, api_alt.sort.map { |p| [p, :api_alt] }].flatten(1)
                                                                          .reject { |p, _| IGNORED_DIRS.match?(relative(root, p)) }
end

KIND_LABEL = { mobile: 'Mobile (Appium)', api: 'API (Karate)', web: 'Web (E2E)', api_alt: 'API' }.freeze
KIND_SHORT = { mobile: 'Mobile', api: 'API', web: 'Web', api_alt: 'API' }.freeze

def kind_match?(tipo, kind)
  return true if tipo == 'todos'
  return %i[api api_alt].include?(kind) if tipo == 'api'

  tipo == kind.to_s
end

# ------------------------------------------------------------------ montagem dos casos
def cell(text)
  text.to_s.gsub('|', '\\|').gsub(/\s*\n\s*/, ' ')
end

def cap(text)
  text.to_s.sub(/\A(.)/) { Regexp.last_match(1).upcase }
end

def with_data(step)
  txt = cap(step.text)
  if step.table && !step.table.empty?
    head, *body = step.table
    shown = body.first(5).map { |r| head.zip(r).map { |h, v| "#{h}=#{v}" }.join(', ') }
    txt << " — dados: #{shown.join('; ')}"
    txt << " (+#{body.size - 5} linhas)" if body.size > 5
  end
  txt << " — texto: #{step.doc.first.to_s[0, 80]}…" if step.doc && !step.doc.empty?
  txt
end

def mobile_case(bg, steps)
  pre = bg.map { |s| with_data(s) }
  rows = []
  steps.each do |s|
    case s.type
    when :given
      rows.empty? ? pre << with_data(s) : rows << { acao: with_data(s), res: [] }
    when :when
      rows << { acao: with_data(s), res: [] }
    when :then
      rows << { acao: '—', res: [] } if rows.empty?
      rows.last[:res] << with_data(s)
    end
  end
  [pre, rows]
end

def api_path(tokens)
  parts = tokens.to_s.split(/\s*,\s*/).reject(&:empty?).map do |t|
    t =~ /\A(['"])(.*)\1\z/ ? Regexp.last_match(2) : "{#{t}}"
  end
  "/#{parts.join('/')}"
end

def api_result(step)
  t = step.text
  return "Status HTTP #{Regexp.last_match(1)}" if t =~ /\Astatus\s+(\d{3})\b/

  "Validar `#{t}`"
end

def new_request
  { path: nil, params: [], headers: [], body: nil }
end

def api_case(bg, steps)
  pre = bg.reject { |s| s.text =~ /\Aurl\b/ }.map { |s| "`#{s.text}`" }
  rows = []
  req = new_request
  steps.each do |s|
    t = s.text
    first = t[/\A\w+/]
    if first == 'method'
      verb = t.split[1].to_s.upcase
      det = []
      det << "parâmetros: #{req[:params].join(', ')}" unless req[:params].empty?
      det << "headers: #{req[:headers].join(', ')}" unless req[:headers].empty?
      det << "corpo: `#{req[:body]}`" if req[:body]
      acao = "Enviar `#{verb} #{api_path(req[:path])}`"
      acao += " (#{det.join('; ')})" unless det.empty?
      rows << { acao: acao, res: [] }
      req = new_request
    elsif s.type == :then
      rows << { acao: '—', res: [] } if rows.empty?
      rows.last[:res] << api_result(s)
    elsif first == 'url'
      next
    elsif first == 'path'
      req[:path] = t.sub(/\Apath\s+/, '')
    elsif %w[param params form multipart cookie cookies].include?(first)
      req[:params] << t.sub(/\A\w+\s+/, '')
    elsif %w[header headers].include?(first)
      req[:headers] << t.sub(/\Aheaders?\s+/, '')[/\A[\w-]+/].to_s
    elsif first == 'request'
      req[:body] = t.sub(/\Arequest\s+/, '')
    elsif rows.empty?
      pre << "`#{t}`"
    elsif t =~ /\Adef\s+\w+\s*=.*response/
      rows.last[:res] << "Capturar `#{t}`"
    end
  end
  [pre, rows]
end

def build_cases(features, enrich)
  used = features.flat_map { |f| f.scenarios.flat_map(&:tags) }.map { |t| t[$id_re, 1] }.compact.map(&:upcase)
  seq = 0
  features.flat_map do |f|
    f.scenarios.reject { |s| s.tags.include?('@ignore') }.map do |s|
      tag_id = s.tags.map { |t| t[$id_re, 1] }.compact.first
      id = if tag_id
             tag_id.upcase
           else
             loop do
               seq += 1
               cand = format('%<p>s%<n>03d', p: $id_prefix, n: seq)
               break cand unless used.include?(cand)
             end
           end
      pre, rows = f.kind == :api ? api_case(f.background, s.steps) : mobile_case(f.background, s.steps)
      results = rows.flat_map { |r| r[:res] }.uniq
      key = "#{f.rel}::#{s.name}"
      extra = enrich[key] || {}
      auto_crit = [results.size == 1 ? "A verificação do cenário é atendida." : "Todas as #{results.size} verificações do cenário são atendidas."]
      auto_crit << "O resultado vale para cada uma das #{s.rows.size} combinações de Exemplos." if s.outline && !s.rows.empty?
      {
        id: id, key: key, feature: f, scenario: s, pre: pre, rows: rows, results: results,
        objetivo: extra['objetivo'].to_s.strip.empty? ? "Validar o cenário: #{s.name}." : extra['objetivo'].strip,
        criterios: extra['criterios'].is_a?(Array) && !extra['criterios'].empty? ? extra['criterios'] : auto_crit,
        enriched: !extra['objetivo'].to_s.strip.empty?
      }
    end
  end
end

# ------------------------------------------------------------------ renderização
def render_case(c)
  s = c[:scenario]
  f = c[:feature]
  out = []
  out << "## #{c[:id]} - #{s.name}"
  out << ''
  tags = s.tags.empty? ? '—' : s.tags.map { |t| "`#{t}`" }.join(' ')
  tipo = KIND_LABEL.fetch(f.kind)
  out << "**Tipo:** #{tipo} · **Tags:** #{tags} · **Origem:** `#{f.rel}:#{s.line}`"
  out << ''
  out << '### Objetivo'
  out << ''
  out << c[:objetivo]
  out << ''
  out << '### Pré-Condições'
  out << ''
  if c[:pre].empty?
    out << '- Nenhuma pré-condição específica.'
  else
    c[:pre].each { |p| out << "- #{p}" }
  end
  out << ''
  out << '### Passos'
  out << ''
  out << '| Id | Ação | Resultado Esperado |'
  out << '|---|---|---|'
  if c[:rows].empty?
    out << '| 1 | — | — |'
  else
    c[:rows].each_with_index do |r, i|
      res = r[:res].empty? ? '—' : r[:res].map { |x| cell(x) }.join('<br>')
      out << "| #{i + 1} | #{cell(r[:acao])} | #{res} |"
    end
  end
  out << ''
  out << '### Resultados Esperados'
  out << ''
  if c[:results].empty?
    out << '- Nenhuma verificação explícita no cenário.'
  else
    c[:results].each { |r| out << "- #{r}" }
  end
  out << ''
  out << '### Critérios de Aceitação'
  out << ''
  c[:criterios].each { |r| out << "- #{r}" }
  out << ''
  if s.outline && !s.headers.empty?
    out << '### Massa de Dados (Exemplos)'
    out << ''
    out << "| #{s.headers.map { |h| cell(h) }.join(' | ')} |"
    out << "|#{'---|' * s.headers.size}"
    s.rows.each { |r| out << "| #{s.headers.map { |h| cell(r[h]) }.join(' | ')} |" }
    out << ''
  end
  out << '---'
  out << ''
  out.join("\n")
end

def render_report(title, features, cases, ignored, stale)
  by_feat = cases.group_by { |c| c[:feature] }
  total = cases.size
  mob = cases.count { |c| c[:feature].kind == :mobile }
  web = cases.count { |c| c[:feature].kind == :web }
  api = total - mob - web
  outlines = cases.count { |c| c[:scenario].outline }
  variantes = cases.select { |c| c[:scenario].outline }.sum { |c| c[:scenario].rows.size }
  tag_count = Hash.new(0)
  cases.each { |c| c[:scenario].tags.each { |t| tag_count[t] += 1 } }

  out = []
  out << "# #{title}"
  out << ''
  out << "Gerado em #{Time.now.strftime('%Y-%m-%d %H:%M')} a partir de #{features.size} arquivo(s) `.feature`. " \
         'Este arquivo é gerado: edite as features (ou o `enriquecimento.json`) e gere novamente.'
  out << ''
  out << '## Resumo'
  out << ''
  out << '| Indicador | Valor |'
  out << '|---|---|'
  out << "| Features | #{features.size} |"
  out << "| Casos de teste (cenários) | #{total} |"
  out << "| Mobile / API / Web | #{mob} / #{api} / #{web} |"
  out << "| Esquemas do Cenário (com Exemplos) | #{outlines} (#{variantes} variações) |"
  out << "| Cenários ignorados (`@ignore`) | #{ignored} |"
  out << "| Casos com Objetivo/Critérios enriquecidos | #{cases.count { |c| c[:enriched] }} de #{total} |"
  out << ''
  unless tag_count.empty?
    out << '### Casos por tag'
    out << ''
    out << '| Tag | Casos |'
    out << '|---|---|'
    tag_count.sort_by { |t, n| [-n, t] }.first(20).each { |t, n| out << "| `#{t}` | #{n} |" }
    out << ''
  end
  out << '### Features'
  out << ''
  out << '| Feature | Tipo | Casos | Arquivo |'
  out << '|---|---|---|---|'
  by_feat.each do |f, cs|
    out << "| #{cell(f.name)} | #{KIND_SHORT.fetch(f.kind)} | #{cs.size} | `#{f.rel}` |"
  end
  out << ''
  out << '### Índice de casos'
  out << ''
  by_feat.each do |f, cs|
    out << "**#{f.name}**"
    out << ''
    cs.each { |c| out << "- #{c[:id]} — #{c[:scenario].name}" }
    out << ''
  end
  unless stale.empty?
    out << '> Atenção: há entradas no `enriquecimento.json` sem cenário correspondente (renomeado ou removido):'
    stale.each { |k| out << "> - `#{k}`" }
    out << ''
  end
  out << '---'
  out << ''
  by_feat.each do |f, cs|
    out << "# #{f.name}"
    out << ''
    out << f.description.map { |d| "> #{d}" }.join("\n") << '' unless f.description.empty?
    cs.each { |c| out << render_case(c) }
  end
  out.join("\n").gsub(/\n{3,}/, "\n\n") + "\n"
end

# ------------------------------------------------------------------ main
opts = { raiz: '.', saida: nil, enriquecimento: nil, tipo: 'todos', pendentes: false,
         titulo: 'Relatório de Casos de Teste', id_tag: 'CT[-_]?\d+', prefixo: 'CT' }
OptionParser.new do |o|
  o.banner = 'Uso: ruby gerar_relatorio.rb [opções]'
  o.on('--raiz DIR', 'Raiz do repositório (padrão: .)') { |v| opts[:raiz] = v }
  o.on('--saida ARQ', 'Arquivo .md de saída (padrão: docs/relatorio-testes/relatorio-features.md)') { |v| opts[:saida] = v }
  o.on('--enriquecimento ARQ', 'JSON com objetivo/critérios por cenário (padrão: ao lado da saída)') { |v| opts[:enriquecimento] = v }
  o.on('--tipo TIPO', %w[mobile api web todos], 'mobile | api | web | todos (api inclui Karate e outras stacks de API)') { |v| opts[:tipo] = v }
  o.on('--titulo TXT', 'Título do relatório') { |v| opts[:titulo] = v }
  o.on('--id-tag REGEX', 'Tag que já traz o ID do caso, sem @ (padrão: CT[-_]?\\d+)') { |v| opts[:id_tag] = v }
  o.on('--prefixo TXT', 'Prefixo dos IDs sequenciais quando não há tag (padrão: CT)') { |v| opts[:prefixo] = v }
  o.on('--pendentes', 'Imprime JSON dos casos ainda sem enriquecimento e sai') { opts[:pendentes] = true }
end.parse!

$id_re = Regexp.new("\\A@(#{opts[:id_tag]})", Regexp::IGNORECASE)
$id_prefix = opts[:prefixo]
root = File.expand_path(opts[:raiz])
saida = File.expand_path(opts[:saida] || File.join('docs', 'relatorio-testes', 'relatorio-features.md'), root)
enrich_path = File.expand_path(opts[:enriquecimento] || File.join(File.dirname(saida), 'enriquecimento.json'), root)

enrich = {}
if File.exist?(enrich_path)
  begin
    enrich = JSON.parse(read_text(enrich_path))
  rescue JSON::ParserError => e
    warn "ERRO: #{enrich_path} não é um JSON válido (#{e.message.lines.first.strip})"
    exit 2
  end
end

files = discover(root)
files = files.select { |_, k| kind_match?(opts[:tipo], k) } unless opts[:tipo] == 'todos'
if files.empty?
  warn 'Nenhum arquivo .feature encontrado. Confira .agents/quality-gate.conf ou use --raiz.'
  exit 1
end

features = files.filter_map do |path, kind|
  f = parse_feature(path, relative(root, path))
  f.kind = kind
  f.name ||= File.basename(path, '.feature')
  reclassify_api!(f.background) if kind == :api
  f.scenarios.each { |s| reclassify_api!(s.steps) } if kind == :api
  f if f.scenarios.any? && !f.tags.include?('@ignore')
end
ignored = features.sum { |f| f.scenarios.count { |s| s.tags.include?('@ignore') } }
cases = build_cases(features, enrich)
keys = cases.map { |c| c[:key] }
stale = enrich.keys.reject { |k| k.start_with?('_') } - keys

if opts[:pendentes]
  skeleton = {}
  cases.reject { |c| c[:enriched] }.each do |c|
    ctx = (c[:pre].map { |p| "Pré: #{p}" } +
           c[:rows].map { |r| "#{r[:acao]} => #{r[:res].join(' / ')}" }).join(' | ')
    skeleton[c[:key]] = { 'objetivo' => '', 'criterios' => [], '_contexto' => ctx }
  end
  puts JSON.pretty_generate(skeleton).gsub(/("criterios": )\[\s*\]/, '\\1[]')
  exit 0
end

FileUtils.mkdir_p(File.dirname(saida))
File.write(saida, render_report(opts[:titulo], features, cases, ignored, stale), mode: 'w', encoding: 'UTF-8')

puts "Relatório gerado: #{relative(root, saida)}"
puts "  #{features.size} feature(s), #{cases.size} caso(s) — #{cases.count { |c| c[:feature].kind == :mobile }} mobile, " \
     "#{cases.count { |c| %i[api api_alt].include?(c[:feature].kind) }} API, #{cases.count { |c| c[:feature].kind == :web }} web; " \
     "enriquecidos: #{cases.count { |c| c[:enriched] }}"
puts "  Entradas obsoletas no enriquecimento: #{stale.size}" unless stale.empty?
