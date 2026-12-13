// svg.v — grafico.svg gerado à mão, determinístico byte a byte.
//
// A configuração de Pappus do demo: duas retas (y=0 e y=1), os seis
// pontos A B C e A' B' C', as interseções P, Q, R e a reta de Pappus
// que as contém. Coordenadas matemáticas: x ∈ [-0.5, 4.5],
// y ∈ [-0.45, 1.55] mapeadas para o viewBox 760×400.
module ara347

fn px(x f64) string {
	return '${80.0 + (x + 0.5) * 120.0:.0f}'
}

fn py(y f64) string {
	return '${340.0 - (y + 0.45) * 140.0:.0f}'
}

fn segmento(x1 f64, y1 f64, x2 f64, y2 f64, cor string, largura int) string {
	return '  <line x1="${px(x1)}" y1="${py(y1)}" x2="${px(x2)}" y2="${py(y2)}" stroke="${cor}" stroke-width="${largura}"/>'
}

fn marcador(x f64, y f64, rotulo string, cor string) []string {
	return [
		'  <circle cx="${px(x)}" cy="${py(y)}" r="6" fill="${cor}"/>',
		'  <text x="${px(x)}" y="${py(y + 0.16)}" fill="#e6edf3" font-family="monospace" font-size="15" text-anchor="middle">${rotulo}</text>',
	]
}

pub fn gerar_grafico_svg() string {
	pap := pappus()
	p := pap.p.normalizado()
	q := pap.q.normalizado()
	r := pap.r.normalizado()
	mut linhas := []string{}
	linhas << '<svg xmlns="http://www.w3.org/2000/svg" width="760" height="400" viewBox="0 0 760 400">'
	linhas << '  <rect width="760" height="400" fill="#0d1117"/>'
	linhas << '  <text x="380" y="36" fill="#e6edf3" font-family="monospace" font-size="22" font-weight="bold" text-anchor="middle">O infinito fica logo ali</text>'
	linhas << '  <text x="380" y="60" fill="#8b949e" font-family="monospace" font-size="14" text-anchor="middle">teorema de Pappus: P, Q, R colineares</text>'
	// as duas retas-base
	linhas << segmento(-0.4, 0, 4.4, 0, '#30363d', 2)
	linhas << segmento(-0.4, 1, 4.4, 1, '#30363d', 2)
	// os seis segmentos cruzados
	linhas << segmento(0, 0, 2, 1, '#1f6feb', 1)
	linhas << segmento(0, 1, 1, 0, '#1f6feb', 1)
	linhas << segmento(0, 0, 4, 1, '#1f6feb', 1)
	linhas << segmento(0, 1, 3, 0, '#1f6feb', 1)
	linhas << segmento(1, 0, 4, 1, '#1f6feb', 1)
	linhas << segmento(2, 1, 3, 0, '#1f6feb', 1)
	// a reta de Pappus, estendida além de P e R
	linhas << segmento(p.x - 0.9, p.y - 0.9 * (r.y - p.y) / (r.x - p.x), r.x + 0.9,
		r.y + 0.9 * (r.y - p.y) / (r.x - p.x), '#3fb950', 2)
	linhas << marcador(0, 0, 'A', '#58a6ff')
	linhas << marcador(1, 0, 'B', '#58a6ff')
	linhas << marcador(3, 0, 'C', '#58a6ff')
	linhas << marcador(0, 1, "A'", '#d29922')
	linhas << marcador(2, 1, "B'", '#d29922')
	linhas << marcador(4, 1, "C'", '#d29922')
	linhas << marcador(p.x, p.y, 'P', '#3fb950')
	linhas << marcador(q.x, q.y, 'Q', '#3fb950')
	linhas << marcador(r.x, r.y, 'R', '#3fb950')
	linhas << '  <text x="380" y="384" fill="#8b949e" font-family="monospace" font-size="13" text-anchor="middle">ARA 347 — Geometria Projetiva em V</text>'
	linhas << '</svg>'
	return linhas.join('\n') + '\n'
}
