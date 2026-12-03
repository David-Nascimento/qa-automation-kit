from lib import *
W=1500; H=860
c=Canvas(W,H)
c.header("Como o kit trabalha","Leitura obrigatória antes de qualquer tarefa (em cima) e a rotina de uma história nova (embaixo).")
def box(x,y,w,h,title,sub,col,mono=False):
    c.rr((x,y,x+w,y+h),12,fill=WHITE,outline=col,width=3); c.rr((x,y,x+w,y+10),6,fill=col)
    c.t((x+w/2,y+h/2-6 if sub else y+h/2+3),title,F(15,bold=True,mono=mono),NAVY,"mm")
    if sub: c.t((x+w/2,y+h/2+18),sub,F(12),GRAY,"mm")
c.t((48,140),"1. LEITURA OBRIGATÓRIA (AGENTS.md)",F(15,bold=True),BLUE)
bw=300;bh=86;y=175
xs=[48,48+bw+70,48+2*(bw+70),48+3*(bw+70)]
data=[("AGENTS.md","regras e hierarquia de decisão",BLUE),(".agents/project-profile.md","fonte da verdade do projeto",ORANGE),("skill da área + references/","só a da ferramenta do projeto",GREEN),("exemplos de referência","do perfil: imitar, não inventar",GRAY)]
for x,(a,b,col) in zip(xs,data): box(x,y,bw-10,bh,a,b,col,mono=True)
for i in range(3): c.arrow((xs[i]+bw-10,y+bh/2),(xs[i+1],y+bh/2),GRAY)
c.t((48,310),"Se a seção da stack no perfil estiver `nenhum`: informar e parar. Se houver PREENCHER: /mapear-projeto ou perguntar. Nunca inventar caminho ou nome.",F(13,italic=True),GRAY)
c.t((48,352),"2. ROTINA DE UMA HISTÓRIA NOVA",F(15,bold=True),BLUE)
y2=395; bw2=190; gap2=34
steps=[("/mapear-projeto","uma vez por repo",TEAL),("/projetar-testes","regras, casos, camada",TEAL),("/nova-feature\n/novo-teste-*","escreve o teste",TEAL),("quality gate","pré-check estático",ORANGE),("/revisar","revisor-qa-geral + áreas",PURPLE),("PR","você decide",NAVY)]
xs2=[48+i*(bw2+gap2) for i in range(len(steps))]
for x,(a,b,col) in zip(xs2,steps):
    c.rr((x,y2,x+bw2,y2+110),12,fill=WHITE,outline=col,width=3); c.rr((x,y2,x+bw2,y2+10),6,fill=col)
    lines=a.split("\n")
    for k,l in enumerate(lines): c.t((x+bw2/2,y2+46+k*20-(len(lines)-1)*10),l,F(15,bold=True,mono=True),NAVY,"mm")
    c.t((x+bw2/2,y2+86),b,F(12),GRAY,"mm")
for i in range(len(steps)-1): c.arrow((xs2[i]+bw2,y2+55),(xs2[i+1],y2+55),GRAY)
# laço de correção
c.ln((xs2[4]+bw2/2,y2+112),(xs2[4]+bw2/2,y2+170),RED,3)
c.ln((xs2[4]+bw2/2,y2+170),(xs2[3]+bw2/2,y2+170),RED,3)
c.arrow((xs2[3]+bw2/2,y2+170),(xs2[3]+bw2/2,y2+114),RED,3)
c.rr((xs2[3]+bw2/2+30,y2+150,xs2[3]+bw2/2+330,y2+192),8,fill=WHITE,outline=RED,width=2)
c.t((xs2[3]+bw2/2+180,y2+171),"reprovou? /corrigir e roda de novo",F(13,bold=True),RED,"mm")
# laterais
c.t((48,640),"AUDITORIA E DOCUMENTAÇÃO (a qualquer momento)",F(15,bold=True),BLUE)
for x,(a,b,col) in zip([48,48+bw+70],[("/revisar-cobertura","lacunas, redundâncias, camada errada",PURPLE),("/documentar-features","relatório de casos a partir das features",TEAL)]):
    box(x,675,bw+60,86,a,b,col,mono=True)
c.t((830,700),"Conduta: não faz commit, push nem baseline sem pedido.",F(13,bold=True),NAVY)
c.t((830,724),"Ferramenta do gate ausente = \"não verificado\", nunca \"aprovado\".",F(13),GRAY)
c.t((830,748),"Princípio: testar na camada mais baixa que prova o comportamento.",F(13),GRAY)
c.footer(); c.save(OUT+"/04-fluxo.png")
