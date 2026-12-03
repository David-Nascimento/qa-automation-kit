from lib import *
# nó: (nome, tipo, cor, nota, grupo, filhos)
T = ("qa-automation-kit/", "dir", NAVY, "", None, [
 ("AGENTS.md","file",BLUE,"Instruções do projeto para a IA (fonte única)","INSTRUÇÕES",[]),
 ("GEMINI.md","file",BLUE,"Só importa o AGENTS.md  (@AGENTS.md)","INSTRUÇÕES",[]),
 ("README.md","file",GRAY,"Documentação de referência","DOCS",[]),
 ("GUIA-RAPIDO.md","file",GRAY,"Recomendações e rotina diária (1 página)","DOCS",[]),
 ("docs/","dir",GRAY,"","",[
   ("EXEMPLOS.md","file",GRAY,"Resultado esperado de cada comando","DOCS",[]),
   ("ESTRUTURA.md","file",GRAY,"Estado atual do kit (inventário e fluxo)","DOCS",[]),
   ("img/","dir",GRAY,"Imagens das árvores (estas figuras)","DOCS",[])]),
 (".agents/","dir",ORANGE,"","",[
   ("project-profile.md","file",ORANGE,"Perfil do scaffold: fonte da verdade","CONFIG",[]),
   ("quality-gate.conf","file",ORANGE,"Caminhos e regras do quality gate","CONFIG",[]),
   ("skills/","dir",GREEN,"27 skills em Markdown (SKILL.md)","SKILLS",[
      ("10 skills de conhecimento","note",GREEN,"padrões por stack + design de teste + gate","SKILLS",[]),
      ("8 skills de revisão (revisor-*)","note",PURPLE,"papéis de revisão por área","REVISÃO",[]),
      ("9 skills-comando (/nome)","note",TEAL,"cada uma é um comando do kit","COMANDOS",[])])]),
 (".gemini/","dir",TEAL,"","",[
   ("commands/","dir",TEAL,"10 comandos .toml para o Gemini CLI","COMANDOS",[])]),
])
GC = {"INSTRUÇÕES":BLUE,"DOCS":GRAY,"CONFIG":ORANGE,"SKILLS":GREEN,"REVISÃO":PURPLE,"COMANDOS":TEAL}
rows=[]
def walk(n, depth, parent):
    rows.append((n, depth, parent)); 
    for c in n[5]: walk(c, depth+1, n)
walk(T,0,None)
RH=50; top=140
W=1500; H=top+len(rows)*RH+90
c=Canvas(W,H)
c.header("Estrutura do kit: visão geral","Onde fica cada peça. Cores: azul = instruções · cinza = documentação · laranja = configuração · verde = skills · roxo = revisão · turquesa = comandos")
pos={}
for i,(n,dp,par) in enumerate(rows):
    y=top+i*RH; pos[id(n)]=(dp,y)
    x=60+dp*44
    name,kind,col,note,grp,ch=n
    if kind=="dir": c.folder(x,y+8,col)
    elif kind=="file": c.file(x,y+8,col)
    else: c.rr((x+4,y+14,x+16,y+26),3,fill=col)
    f=F(19,bold=(kind=="dir"),mono=(kind!="note"),italic=False)
    c.t((x+32,y+19),name,f,NAVY if kind!="note" else col,"lm")
    if note:
        if grp:
            c.chip(840,y+8,grp,GC[grp],12)
        c.t((990,y+21),note,F(15),GRAY,"lm")
# conectores
for n,dp,par in rows:
    if par is None: continue
    pdp,py=pos[id(par)]; dp2,y=pos[id(n)]
    px=60+pdp*44+11
    c.ln((px,y+19),(px+22,y+19),LINE,2)
for n,dp,par in rows:
    if not n[5]: continue
    pdp,py=pos[id(n)]; px=60+pdp*44+11
    last=pos[id(n[5][-1])][1]
    c.ln((px,py+34),(px,last+19),LINE,2)
c.footer(); c.save(OUT+"/01-arvore-geral.png")
