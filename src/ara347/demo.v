// demo.v — demonstração determinística do ARA 347.
module ara347

pub fn demo_texto() string {
	a := afim(0, 0)
	b := afim(1, 0)
	c := afim(2, 0)
	d := afim(3, 0)
	h := homografia_exemplo()
	pap := pappus()
	des := desargues()
	circ := circulo()
	centro := afim(0, 2)
	destino := reta_por(afim(0, 1), afim(1, 1))
	projetados := [projetar(centro, a, destino), projetar(centro, b, destino),
		projetar(centro, c, destino), projetar(centro, d, destino)]
	paralelas := intersecao(reta_por(afim(0, 0), afim(1, 0)), reta_por(afim(0, 1),
		afim(1, 1)))
	mut linhas := []string{}
	linhas << 'ARA 347 — Geometria Projetiva em V'
	linhas << '"O infinito fica logo ali."'
	linhas << ''
	linhas << '== Pontos homogêneos e o infinito =='
	linhas << '  paralelas y=0 e y=1 se encontram em ${paralelas.texto()} (ponto ideal)'
	linhas << '  reta por (1,0) e (0,1): ${reta_por(afim(1, 0), afim(0, 1)).texto()} (x + y = 1)'
	linhas << '  dualidade: o ponto (2:3:1) vira a reta ${ponto(2, 3, 1).dual().texto()}'
	linhas << ''
	linhas << '== Razão cruzada =='
	linhas << '  (A,B;C,D) com A=0 B=1 C=2 D=3 no eixo x: ${fmt(razao_cruzada(a, b, c, d))} = 4/3'
	linhas << '  harmônica (-1, 1; 0, infinito): ${fmt(razao_cruzada(afim(-1, 0), afim(1, 0), afim(0, 0), ideal(1, 0)))}'
	linhas << '  sob a homografia H: ${fmt(razao_cruzada(h.aplicar(a), h.aplicar(b), h.aplicar(c), h.aplicar(d)))} (invariante)'
	linhas << '  perspectividade de (0,2) sobre y=1: ${fmt(razao_cruzada(projetados[0], projetados[1], projetados[2], projetados[3]))} (preservada)'
	linhas << ''
	linhas << '== Pappus e Desargues =='
	linhas << '  Pappus: P=${pap.p.texto()} Q=${pap.q.texto()} R=${pap.r.texto()}'
	linhas << '  determinante (colinearidade) = ${fmt(pap.determinante)}'
	linhas << '  Desargues: P=${des.p.texto()} Q=${des.q.texto()} R=${des.r.texto()}'
	linhas << '  eixo de Desargues: ${des.eixo.texto()} (a reta x = 4)'
	linhas << ''
	linhas << '== Cônica projetiva =='
	linhas << '  círculo x²+y²=z² contém (3:4:5): ${if circ.contem(ponto(3, 4, 5)) {
		'sim'
	} else {
		'não'
	}}'
	linhas << '  tangente em (1:0:1): ${circ.polar(ponto(1, 0, 1)).texto()} (a reta x = z)'
	linhas << '  polar de (2:0:1): ${circ.polar(ponto(2, 0, 1)).texto()} (a reta 2x = z)'
	cortes := circ.intersecao_reta(reta(0, 1, 0))
	linhas << '  reta y=0 corta o círculo em ${cortes.len} pontos: ${cortes[0].texto()} e ${cortes[1].texto()}'
	return linhas.join('\n') + '\n'
}
