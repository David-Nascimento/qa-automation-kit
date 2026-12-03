from lib import *
cols = [
 ("CONHECIMENTO", "10 skills · padrões e técnicas", GREEN, [
  ("design-de-teste/",0,1),("references/tecnicas.md",1,0),
  ("gherkin-bdd/",0,1),
  ("appium-page-objects/",0,1),
  ("karate-api/",0,1),
  ("web-e2e/",0,1),("references/cypress.md",1,0),("references/playwright.md",1,0),("references/selenium.md",1,0),
  ("api-outras-stacks/",0,1),("references/rest-assured.md",1,0),("references/postman-newman.md",1,0),("references/pytest-requests.md",1,0),
  ("testes-de-performance/",0,1),("references/k6.md",1,0),("references/jmeter.md",1,0),
  ("bdd-outras-linguagens/",0,1),("references/cucumber-jvm.md",1,0),("references/cucumber-js.md",1,0),("references/behave-pytest-bdd.md",1,0),
  ("static-quality-gate/",0,1),("scripts/quality_gate.sh",1,0),
  ("documentar-features/",0,1),("scripts/gerar_relatorio.rb",1,0),("exemplo/relatorio-exemplo.md",1,0)]),
 ("REVISÃO", "8 skills · papéis (revisor-*)", PURPLE, [
  ("revisor-qa-geral/",0,1),("roda o gate e aplica as demais",1,2),
  ("revisor-gherkin/",0,1),("revisor-appium-pom/",0,1),("revisor-karate-api/",0,1),
  ("revisor-web-e2e/",0,1),("revisor-api-outras-stacks/",0,1),("revisor-performance/",0,1),
  ("revisor-bdd-outras-linguagens/",0,1)]),
 ("COMANDOS", "10 comandos · cada um é uma skill + um .toml", TEAL, [
  ("mapear-projeto/",0,1),("projetar-testes/",0,1),("revisar-cobertura/",0,1),
  ("documentar-features/",0,1),("nova-feature/",0,1),("novo-teste-api/",0,1),
  ("novo-teste-web/",0,1),("novo-teste-performance/",0,1),("revisar/",0,1),("corrigir/",0,1),
  ("(1 .toml por comando em .gemini/commands/)",0,2)]),
]
RH=30; top=150; colw=440; gap=24
n=max(len(c[3]) for c in cols)
W=48*2+colw*3+gap*2; H=top+80+n*RH+100
c=Canvas(W,H)
c.header("As 27 skills de .agents/skills/","Conhecimento (padrões), revisão (papéis) e comandos. Documentar-features é de conhecimento e também comando.")
for i,(title,sub,col,items) in enumerate(cols):
    x0=48+i*(colw+gap)
    c.rr((x0,top-20,x0+colw,H-60),14,fill=WHITE,outline=col,width=2)
    c.rr((x0,top-20,x0+colw,top+38),14,fill=col); c.rr((x0,top+20,x0+colw,top+38),0,fill=col)
    c.t((x0+18,top+9),title,F(17,bold=True),WHITE,"lm")
    c.t((x0+18,top+54),sub,F(12),GRAY,"lm")
    y=top+80
    for name,lvl,kind in items:
        x=x0+22+lvl*30
        if kind==2:
            c.t((x+2,y+RH/2),name,F(12,italic=True),GRAY,"lm")
        else:
            if lvl==0: c.folder(x,y+4,col)
            else: c.file(x+2,y+4,GRAY)
            c.t((x+30,y+RH/2),name,F(14,bold=(lvl==0),mono=True),NAVY if lvl==0 else GRAY,"lm")
        y+=RH
c.footer(); c.save(OUT+"/02-skills-por-tipo.png")
