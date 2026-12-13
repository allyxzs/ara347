// testes.v — harness próprio do ARA 347 (sem framework externo).
// Rode com `make test`. Sai com 0 se tudo passar, 1 se algo falhar.
// Tolerância numérica: 1e-9 (valores conferíveis à mão).
module main

import math
import os
import ara347

struct Harness {
mut:
	total  int
	falhas int
}

fn (mut h Harness) verifica(descricao string, condicao bool) {
	h.total++
	if !condicao {
		h.falhas++
		println('FALHOU: ${descricao}')
	}
}

fn perto(a f64, b f64) bool {
	return math.abs(a - b) < 1e-9
}

fn mesmo_ponto(p ara347.Ponto, q ara347.Ponto) bool {
	n := p.normalizado()
	m := q.normalizado()
	return perto(n.x, m.x) && perto(n.y, m.y) && perto(n.z, m.z)
}

fn main() {
	mut testes := Harness{}
	// pontos homogêneos e incidência
	testes.verifica('(2:4:2) normaliza para (1:2:1)',
		mesmo_ponto(ara347.ponto(2, 4, 2), ara347.afim(1, 2)))
	testes.verifica('(1:0:0) é ideal', ara347.ideal(1, 0).eh_ideal())
	testes.verifica('(2:0:0) normaliza para (1:0:0)',
		mesmo_ponto(ara347.ideal(2, 0), ara347.ideal(1, 0)))
	testes.verifica('(-3:0:0) normaliza para (1:0:0)',
		mesmo_ponto(ara347.ideal(-3, 0), ara347.ideal(1, 0)))
	reta_xy := ara347.reta_por(ara347.afim(1, 0), ara347.afim(0, 1))
	testes.verifica('reta por (1,0),(0,1) é x+y=1',
		reta_xy.contem(ara347.afim(0.5, 0.5)) && !reta_xy.contem(ara347.afim(0, 0)))
	testes.verifica('reta do infinito contém todo ponto ideal',
		ara347.reta_do_infinito().contem(ara347.ideal(3, -2)))
	testes.verifica('reta do infinito não contém ponto afim',
		!ara347.reta_do_infinito().contem(ara347.afim(0, 0)))
	paralelas := ara347.intersecao(ara347.reta_por(ara347.afim(0, 0), ara347.afim(1, 0)),
		ara347.reta_por(ara347.afim(0, 1), ara347.afim(1, 1)))
	testes.verifica('paralelas y=0 e y=1 se encontram em (1:0:0)',
		mesmo_ponto(paralelas, ara347.ideal(1, 0)))
	testes.verifica('verticais x=0 e x=1 se encontram em (0:1:0)',
		mesmo_ponto(ara347.intersecao(ara347.reta_por(ara347.afim(0, 0), ara347.afim(0, 1)),
			ara347.reta_por(ara347.afim(1, 0), ara347.afim(1, 1))), ara347.ideal(0, 1)))

	// dualidade
	p := ara347.ponto(2, 3, 1)
	q := ara347.ponto(1, -1, 1)
	testes.verifica('dual do dual é o ponto', mesmo_ponto(p.dual().dual(), p))
	testes.verifica('interseção das duais = dual da reta por p,q',
		mesmo_ponto(ara347.intersecao(p.dual(), q.dual()), ara347.reta_por(p, q).dual()))
	testes.verifica('incidência é simétrica na dualidade',
		ara347.reta_por(p, q).contem(p) && p.dual().contem(ara347.reta_por(p, q).dual()))
	testes.verifica('três retas por um ponto são concorrentes',
		ara347.concorrentes(ara347.reta_por(p, q), ara347.reta_por(p, ara347.afim(0, 0)),
			ara347.reta_por(p, ara347.afim(5, 5))))

	// razão cruzada
	a, b, c, d := ara347.afim(0, 0), ara347.afim(1, 0), ara347.afim(2, 0), ara347.afim(3, 0)
	testes.verifica('razão cruzada (0,1;2,3) = 4/3',
		perto(ara347.razao_cruzada(a, b, c, d), 4.0 / 3.0))
	testes.verifica('harmônica (-1,1;0,infinito) = -1',
		perto(ara347.razao_cruzada(ara347.afim(-1, 0), ara347.afim(1, 0), ara347.afim(0, 0),
			ara347.ideal(1, 0)), -1.0))
	testes.verifica('trocar C e D inverte a razão cruzada',
		perto(ara347.razao_cruzada(a, b, d, c), 3.0 / 4.0))
	// quatro retas concorrentes pela origem: x=0, y=0, y=x, y=2x
	testes.verifica('razão cruzada de 4 retas concorrentes',
		perto(ara347.razao_cruzada_retas(ara347.reta(1, 0, 0), ara347.reta(0, 1, 0),
			ara347.reta(1, -1, 0), ara347.reta(2, -1, 0)), 2.0))

	// homografias
	h := ara347.homografia_exemplo()
	testes.verifica('determinante da homografia de exemplo = 3', perto(h.determinante(), 3.0))
	testes.verifica('H leva (0,0) em (0,1)', mesmo_ponto(h.aplicar(a), ara347.afim(0, 1)))
	testes.verifica('H leva (1,0) em (1, 1/2)', mesmo_ponto(h.aplicar(b), ara347.afim(1, 0.5)))
	testes.verifica('razão cruzada invariante sob H',
		perto(ara347.razao_cruzada(h.aplicar(a), h.aplicar(b), h.aplicar(c), h.aplicar(d)),
			4.0 / 3.0))
	testes.verifica('H⁻¹ desfaz H', mesmo_ponto(h.inversa().aplicar(h.aplicar(c)), c))
	testes.verifica('H ∘ H⁻¹ = identidade nos pontos',
		mesmo_ponto(h.compor(h.inversa()).aplicar(d), d))
	testes.verifica('identidade não move pontos',
		mesmo_ponto(ara347.identidade().aplicar(q), q))
	// incidência preservada: p sobre r implica H(p) sobre H(r)
	r := ara347.reta_por(p, q)
	testes.verifica('incidência preservada pela homografia',
		h.aplicar_reta(r).contem(h.aplicar(p)) && h.aplicar_reta(r).contem(h.aplicar(q)))
	// projetividade de 4 pontos: quadrado -> quadrilátero
	origem := [ara347.afim(0, 0), ara347.afim(1, 0), ara347.afim(0, 1), ara347.afim(1, 1)]
	destino := [ara347.afim(0, 0), ara347.afim(2, 0), ara347.afim(0, 3), ara347.afim(3, 4)]
	proj := ara347.projetividade_4_pontos(origem, destino)
	for i in 0 .. 4 {
		testes.verifica('projetividade leva ponto ${i} ao destino',
			mesmo_ponto(proj.aplicar(origem[i]), destino[i]))
	}

	// Pappus e Desargues
	pap := ara347.pappus()
	testes.verifica('Pappus P = (2/3, 1/3)', mesmo_ponto(pap.p, ara347.afim(2.0 / 3.0, 1.0 / 3.0)))
	testes.verifica('Pappus Q = (12/7, 3/7)',
		mesmo_ponto(pap.q, ara347.afim(12.0 / 7.0, 3.0 / 7.0)))
	testes.verifica('Pappus R = (5/2, 1/2)', mesmo_ponto(pap.r, ara347.afim(2.5, 0.5)))
	testes.verifica('Pappus: P, Q, R colineares', ara347.colineares(pap.p, pap.q, pap.r))
	testes.verifica('reta de Pappus contém P, Q, R',
		pap.linha.contem(pap.p) && pap.linha.contem(pap.q) && pap.linha.contem(pap.r))
	des := ara347.desargues()
	testes.verifica('Desargues P = (4, 1)', mesmo_ponto(des.p, ara347.afim(4, 1)))
	testes.verifica('Desargues Q = (0:1:0) ideal', mesmo_ponto(des.q, ara347.ideal(0, 1)))
	testes.verifica('Desargues R = (4, -3)', mesmo_ponto(des.r, ara347.afim(4, -3)))
	testes.verifica('Desargues: P, Q, R colineares', ara347.colineares(des.p, des.q, des.r))
	testes.verifica('eixo de Desargues é x=4',
		des.eixo.contem(ara347.afim(4, 100)) && !des.eixo.contem(ara347.afim(0, 0)))

	// perspectividade
	centro := ara347.afim(0, 2)
	destino_reta := ara347.reta_por(ara347.afim(0, 1), ara347.afim(1, 1))
	projetados := [ara347.projetar(centro, a, destino_reta), ara347.projetar(centro, b, destino_reta),
		ara347.projetar(centro, c, destino_reta), ara347.projetar(centro, d, destino_reta)]
	testes.verifica('perspectividade leva 1 em (1/2, 1)',
		mesmo_ponto(projetados[1], ara347.afim(0.5, 1)))
	testes.verifica('perspectividade preserva a razão cruzada',
		perto(ara347.razao_cruzada(projetados[0], projetados[1], projetados[2],
			projetados[3]), 4.0 / 3.0))

	// cônicas
	circ := ara347.circulo()
	testes.verifica('círculo contém (3:4:5)', circ.contem(ara347.ponto(3, 4, 5)))
	testes.verifica('círculo contém (1:0:1) e (0:1:1)',
		circ.contem(ara347.ponto(1, 0, 1)) && circ.contem(ara347.ponto(0, 1, 1)))
	testes.verifica('círculo não contém a origem', !circ.contem(ara347.afim(0, 0)))
	testes.verifica('círculo não contém pontos ideais reais',
		!circ.contem(ara347.ideal(1, 0)) && !circ.contem(ara347.ideal(1, 1)))
	tangente := circ.polar(ara347.ponto(1, 0, 1))
	testes.verifica('tangente ao círculo em (1:0:1) é x=z',
		tangente.contem(ara347.afim(1, 5)) && !tangente.contem(ara347.afim(0, 0)))
	testes.verifica('polar de (2:0:1) é 2x=z',
		circ.polar(ara347.ponto(2, 0, 1)).contem(ara347.afim(0.5, 7)))
	testes.verifica('polo da polar é o ponto',
		mesmo_ponto(circ.polo(circ.polar(p)), p))
	testes.verifica('polar é simétrica: q sobre polar de p ⟺ p sobre polar de q',
		circ.polar(p).contem(q) == circ.polar(q).contem(p))
	cortes := circ.intersecao_reta(ara347.reta(0, 1, 0))
	testes.verifica('reta y=0 corta o círculo em 2 pontos', cortes.len == 2)
	testes.verifica('cortes são (1,0) e (-1,0)',
		mesmo_ponto(cortes[0], ara347.afim(1, 0)) && mesmo_ponto(cortes[1], ara347.afim(-1, 0)))
	testes.verifica('reta tangente x=z toca em 1 ponto',
		circ.intersecao_reta(ara347.reta(1, 0, -1)).len == 1)
	testes.verifica('reta x=2z não corta o círculo',
		circ.intersecao_reta(ara347.reta(1, 0, -2)).len == 0)
	hip := ara347.hiperbole()
	testes.verifica('hipérbole xy=z² contém (1:1:1) e (2:1/2:1)',
		hip.contem(ara347.ponto(1, 1, 1)) && hip.contem(ara347.afim(2, 0.5)))
	testes.verifica('hipérbole contém os pontos ideais dos eixos',
		hip.contem(ara347.ideal(1, 0)) && hip.contem(ara347.ideal(0, 1)))
	par := ara347.parabola()
	testes.verifica('parábola x²=yz contém (1:1:1) e (2:4:1)',
		par.contem(ara347.ponto(1, 1, 1)) && par.contem(ara347.afim(2, 4)))
	testes.verifica('parábola tangente à reta do infinito em (0:1:0)',
		par.contem(ara347.ideal(0, 1)) && par.polar(ara347.ideal(0, 1)).contem(ara347.ideal(1, 0)))

	// json / svg / demo
	testes.verifica('JSON objeto', ara347.json_objeto([['n', ara347.json_numero(347)]]) == '{"n": 347.000000}')
	testes.verifica('JSON escapa aspas', ara347.json_texto('a"b') == '"a\\"b"')
	grafico := ara347.gerar_grafico_svg()
	testes.verifica('grafico começa com <svg', grafico[..4] == '<svg')
	testes.verifica('grafico termina com </svg> e quebra de linha',
		grafico[grafico.len - 7..] == '</svg>\n')
	testes.verifica('grafico determinístico', grafico == ara347.gerar_grafico_svg())
	commitado := os.read_file('assets/grafico.svg') or { '' }
	testes.verifica('assets/grafico.svg é byte a byte o gerador', commitado == grafico)
	demo := ara347.demo_texto()
	testes.verifica('demo menciona ARA 347', demo.contains('ARA 347'))
	testes.verifica('demo menciona Pappus', demo.contains('Pappus'))
	testes.verifica('demo determinístico', demo == ara347.demo_texto())

	println('${testes.total - testes.falhas}/${testes.total} testes passaram')
	if testes.falhas > 0 {
		println('${testes.falhas} falha(s)!')
		exit(1)
	}
}
