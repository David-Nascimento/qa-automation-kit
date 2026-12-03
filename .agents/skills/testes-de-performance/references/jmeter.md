# Apache JMeter — referência

Confirme a versão e as convenções no perfil (seção 10). O plano é um `.jmx` (XML).

- **Montar na GUI, executar sem GUI**: `jmeter -n -t plano.jmx -l resultados.jtl -e -o relatorio/ -Jthreads=50 -Jramp=120 -Jduration=600 -JbaseUrl=host.exemplo.com`. Nunca rodar carga pela GUI.
- **Parametrização**: nada de host, porta, usuários ou duração literais no plano; use propriedades `${__P(baseUrl)}` e *User Defined Variables* alimentadas por `-J`. Segredos por propriedade no CI, nunca no `.jmx`.
- **Massa**: *CSV Data Set Config* (um arquivo, `Sharing mode` adequado, `Recycle on EOF` conforme a regra de unicidade). Extração de valores dinâmicos (token, ids) com *JSON Extractor*/*Regular Expression Extractor*, não valores fixos.
- **Autenticação**: obtenha o token uma vez (*setUp Thread Group* ou *Once Only Controller*) e reuse via variável/*HTTP Header Manager* de escopo adequado.
- **Think time**: *Constant/Uniform Random Timer*; sem timers a carga é irreal.
- **Critério de aprovação**: *Response Assertion*/*JSON Assertion* (status e conteúdo) em cada sampler relevante, e **gate no CI** sobre o `.jtl`/relatório (ex.: falhar se taxa de erro > limite ou p95 acima do SLO, via plugin/script que lê o resultado).
- **Listeners**: nenhum listener gráfico (*View Results Tree*, *Aggregate Graph*, *Graph Results*) habilitado no plano de carga: consomem memória e distorcem o resultado. Use só o relatório HTML do modo `-e -o` e o `.jtl` em CSV.
- **Controle de carga**: *Thread Group* (usuários/ramp-up/duração) ou *Concurrency/Ultimate Thread Group*; para vazão fixa, *Constant Throughput Timer*/*Precise Throughput Timer*.
- **Versionamento**: `.jmx` é XML; mantenha planos pequenos e legíveis, nomes de samplers descritivos, um plano por jornada/objetivo; revise o diff.
- **Gerador**: ajuste heap da JVM (`JVM_ARGS="-Xms1g -Xmx4g"`), monitore CPU/rede; para volumes altos use execução distribuída (controller + agents).
