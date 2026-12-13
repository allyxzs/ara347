// cli.v — interface de linha de comando do ARA 347.
module ara347

import strconv

pub fn executar(args []string) int {
	if args.len < 2 {
		return ajuda()
	}
	match args[1] {
		'--version' {
			println('ARA 347 1.0.0')
			return 0
		}
		'demo' {
			print(demo_texto())
			return 0
		}
		'razao' {
			return comando_razao(args[2..])
		}
		'pappus' {
			return comando_pappus()
		}
		'desargues' {
			return comando_desargues()
		}
		'conica' {
			return comando_conica(args[2..])
		}
		'dualidade' {
			return comando_dualidade()
		}
		'serve' {
			return comando_serve(args[2..])
		}
		else {
			return ajuda()
		}
	}
}

// razao <a> <b> <c> <d>: razão cruzada de quatro pontos do eixo x.
fn comando_razao(resto []string) int {
	if resto.len != 4 {
		return ajuda()
	}
	mut t := []f64{}
	for s in resto {
		v := strconv.atof64(s) or { return ajuda() }
		t << v
	}
	if t[2] == t[1] || t[3] == t[1] || t[3] == t[0] {
		eprintln('Erro: pontos repetidos não têm razão cruzada.')
		return 1
	}
	a, b, c, d := afim(t[0], 0), afim(t[1], 0), afim(t[2], 0), afim(t[3], 0)
	println('Razão cruzada (${fmt(t[0])}, ${fmt(t[1])}; ${fmt(t[2])}, ${fmt(t[3])}) = ${fmt(razao_cruzada(a, b, c, d))}')
	h := homografia_exemplo()
	println('Sob a homografia H do demo: ${fmt(razao_cruzada(h.aplicar(a), h.aplicar(b), h.aplicar(c), h.aplicar(d)))} (invariante)')
	return 0
}

fn comando_pappus() int {
	pap := pappus()
	println('Teorema de Pappus')
	println('  A=(0,0) B=(1,0) C=(3,0) sobre y=0')
	println("  A'=(0,1) B'=(2,1) C'=(4,1) sobre y=1")
	println("  P = AB' ∩ A'B = ${pap.p.texto()}")
	println("  Q = AC' ∩ A'C = ${pap.q.texto()}")
	println("  R = BC' ∩ B'C = ${pap.r.texto()}")
	println('  reta de Pappus: ${pap.linha.texto()}')
	println('  determinante = ${fmt(pap.determinante)} (colineares)')
	return 0
}

fn comando_desargues() int {
	des := desargues()
	println('Teorema de Desargues')
	println('  triângulos em perspectiva a partir da origem:')
	println("  ABC = (1,0), (0,1), (1,1); A'B'C' = (2,0), (0,3), (2,2)")
	println("  P = BC ∩ B'C' = ${des.p.texto()}")
	println("  Q = AC ∩ A'C' = ${des.q.texto()} (ponto ideal: AC ∥ A'C')")
	println("  R = AB ∩ A'B' = ${des.r.texto()}")
	println('  eixo de Desargues: ${des.eixo.texto()} (a reta x = 4)')
	println('  determinante = ${fmt(des.determinante)} (colineares)')
	return 0
}

// conica [circulo|hiperbole|parabola]
fn comando_conica(resto []string) int {
	nome := if resto.len == 1 {
		resto[0]
	} else if resto.len == 0 {
		'circulo'
	} else {
		''
	}
	mut k := circulo()
	mut descricao := 'x² + y² = z²'
	match nome {
		'circulo' {}
		'hiperbole' {
			k = hiperbole()
			descricao = 'xy = z²'
		}
		'parabola' {
			k = parabola()
			descricao = 'x² = yz'
		}
		else {
			return ajuda()
		}
	}
	println('Cônica projetiva: ${descricao}')
	// Um ponto conhecido sobre cada cônica e sua tangente (polar).
	p := if nome == 'circulo' { ponto(3, 4, 5) } else { ponto(1, 1, 1) }
	println('  ponto ${p.texto()} sobre a cônica: ${if k.contem(p) { 'sim' } else { 'não' }}')
	println('  tangente (polar) em ${p.texto()}: ${k.polar(p).texto()}')
	cortes := k.intersecao_reta(reta(0, 1, 0))
	println('  interseção com a reta y=0: ${cortes.len} ponto(s)')
	for corte in cortes {
		println('    ${corte.texto()}')
	}
	return 0
}

fn comando_dualidade() int {
	p := ponto(2, 3, 1)
	q := ponto(1, -1, 1)
	r := reta_por(p, q)
	println('Dualidade ponto ↔ reta')
	println('  reta por ${p.texto()} e ${q.texto()}: ${r.texto()}')
	println('  interseção das duais de p e q: ${intersecao(p.dual(), q.dual()).texto()}')
	println('  (é o dual da reta pq: ${r.dual().texto()})')
	paralelas := intersecao(reta_por(afim(0, 0), afim(1, 0)), reta_por(afim(0, 1),
		afim(1, 1)))
	println('  paralelas y=0 e y=1 se encontram em ${paralelas.texto()},')
	println('  sobre a reta do infinito ${reta_do_infinito().texto()}')
	return 0
}

fn comando_serve(resto []string) int {
	mut porta := 3470
	if resto.len == 2 && resto[0] == '--port' {
		v := strconv.atoi(resto[1]) or { return ajuda() }
		if v < 1 || v > 65535 {
			return ajuda()
		}
		porta = v
	} else if resto.len != 0 {
		return ajuda()
	}
	servir(porta)
	return 0
}

fn ajuda() int {
	eprintln('ARA 347 — Geometria Projetiva em V')
	eprintln('Uso: ./bin/ara347 <comando> [argumentos]')
	eprintln('Comandos:')
	eprintln('  --version              mostra a versão')
	eprintln('  demo                   demonstração determinística')
	eprintln('  razao <a> <b> <c> <d>  razão cruzada no eixo x')
	eprintln('  pappus                 teorema de Pappus com coordenadas')
	eprintln('  desargues              teorema de Desargues com coordenadas')
	eprintln('  conica [nome]          cônica projetiva (circulo, hiperbole, parabola)')
	eprintln('  dualidade              dualidade ponto ↔ reta e o infinito')
	eprintln('  serve [--port 3470]    interface web em 127.0.0.1')
	return 1
}
