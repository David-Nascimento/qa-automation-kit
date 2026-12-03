from lib import *
hdr=["Frente","Skill de conhecimento","Revisor","Comando","Perfil"]
rows=[
 ("Mobile (Ruby + Appium + Cucumber)","gherkin-bdd\nappium-page-objects","revisor-gherkin\nrevisor-appium-pom","/nova-feature","seções 2 e 3",GREEN),
 ("API com Karate","karate-api\ngherkin-bdd","revisor-karate-api","/novo-teste-api","seção 4",BLUE),
 ("Web E2E (Playwright, Cypress, Selenium)","web-e2e","revisor-web-e2e","/novo-teste-web","seção 8",PURPLE),
 ("API em outras stacks (REST Assured, Postman, pytest)","api-outras-stacks","revisor-api-outras-stacks","/novo-teste-api","seção 9",ORANGE),
 ("Performance (k6, JMeter)","testes-de-performance","revisor-performance","/novo-teste-performance","seção 10",TEAL),
 ("BDD em outras linguagens (JVM, JS, Python)","bdd-outras-linguagens","revisor-bdd-outras-linguagens","—","seção 11",RED),
 ("Transversal: design e cobertura","design-de-teste","revisor-qa-geral","/projetar-testes\n/revisar-cobertura","seção 7",GRAY),
 ("Transversal: gate e correção","static-quality-gate","revisor-qa-geral","/revisar\n/corrigir","quality-gate.conf",GRAY),
 ("Transversal: mapeamento e relatório","documentar-features","—","/mapear-projeto\n/documentar-features","project-profile.md",GRAY),
]
cw=[400,290,300,230,200]; X=48; RH=70; top=150
W=X*2+sum(cw); H=top+50+len(rows)*RH+70
c=Canvas(W,H)
c.header("Mapa por frente: o que ativa o quê","Para cada frente de teste: skill de conhecimento, revisor, comando e a seção do perfil que a habilita (seção `nenhum` = a stack não existe no repositório).")
x=X
c.rr((X,top,W-X,top+46),10,fill=NAVY)
for h,w in zip(hdr,cw):
    c.t((x+16,top+23),h,F(14,bold=True),WHITE,"lm"); x+=w
y=top+54
for i,(a,b,r,cm,p,col) in enumerate(rows):
    c.rr((X,y,W-X,y+RH-8),10,fill=WHITE,outline=(222,225,240),width=1)
    c.rr((X,y,X+8,y+RH-8),4,fill=col)
    x=X
    for j,(val,w) in enumerate(zip((a,b,r,cm,p),cw)):
        f=F(14,bold=(j==0),mono=(j in(1,2,3)))
        lines=val.split("\n")
        if j==0:
            # quebra manual em 2 linhas se longo
            if c.tw(val,f)>w-30:
                words=val.split(" "); acc="";out=[]
                for wd in words:
                    if c.tw((acc+" "+wd).strip(),f)>w-30: out.append(acc);acc=wd
                    else: acc=(acc+" "+wd).strip()
                out.append(acc); lines=out
        f2=F(13,bold=(j==0),mono=(j in(1,2,3)))
        n=len(lines); y0=y+(RH-8)/2-(n-1)*9
        for k,l in enumerate(lines):
            c.t((x+20,y0+k*18),l,f2,NAVY if j!=4 else GRAY,"lm")
        x+=w
    y+=RH
c.footer(); c.save(OUT+"/03-mapa-por-frente.png")
