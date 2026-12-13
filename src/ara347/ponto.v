// ponto.v — pontos e retas em coordenadas homogêneas (x:y:z).
//
// No plano projetivo, um ponto é uma classe de equivalência de
// vetores não nulos de R³ a menos de escala: (x:y:z) ~ (λx:λy:λz).
// Pontos afins têm z ≠ 0 e correspondem a (x/z, y/z); pontos com
// z = 0 são os pontos ideais (direções), que vivem na reta do
// infinito z = 0. Uma reta também é um vetor (a:b:c), e a
// incidência ponto-reta é o produto escalar nulo: ax + by + cz = 0.
// A reta por dois pontos e a interseção de duas retas são o mesmo
// produto vetorial — é a dualidade ponto ↔ reta em ação.
module ara347

import math

pub struct Ponto {
pub:
	x f64
	y f64
	z f64
}

pub struct Reta {
pub:
	a f64
	b f64
	c f64
}

pub fn ponto(x f64, y f64, z f64) Ponto {
	return Ponto{x, y, z}
}

// Ponto afim (x, y) embutido como (x:y:1).
pub fn afim(x f64, y f64) Ponto {
	return Ponto{x, y, 1.0}
}

// Ponto ideal na direção (dx, dy): (dx:dy:0), sobre a reta do infinito.
pub fn ideal(dx f64, dy f64) Ponto {
	return Ponto{dx, dy, 0.0}
}

pub fn reta(a f64, b f64, c f64) Reta {
	return Reta{a, b, c}
}

// A reta do infinito: z = 0.
pub fn reta_do_infinito() Reta {
	return Reta{0.0, 0.0, 1.0}
}

pub fn (p Ponto) eh_ideal() bool {
	return math.abs(p.z) < 1e-12
}

// Coordenadas afins (x/z, y/z); só faz sentido se z ≠ 0.
pub fn (p Ponto) afins() (f64, f64) {
	return p.x / p.z, p.y / p.z
}

// Forma canônica: z = 1 quando possível; senão, norma 1 com o
// primeiro componente não nulo positivo.
pub fn (p Ponto) normalizado() Ponto {
	if math.abs(p.z) > 1e-12 {
		return Ponto{p.x / p.z, p.y / p.z, 1.0}
	}
	n := math.sqrt(p.x * p.x + p.y * p.y)
	mut s := 1.0
	if p.x < 0 || (p.x == 0 && p.y < 0) {
		s = -1.0
	}
	return Ponto{s * p.x / n, s * p.y / n, 0.0}
}

pub fn (r Reta) normalizada() Reta {
	if math.abs(r.c) > 1e-12 {
		return Reta{r.a / r.c, r.b / r.c, 1.0}
	}
	n := math.sqrt(r.a * r.a + r.b * r.b)
	mut s := 1.0
	if r.a < 0 || (r.a == 0 && r.b < 0) {
		s = -1.0
	}
	return Reta{s * r.a / n, s * r.b / n, 0.0}
}

// Incidência: o ponto está sobre a reta se ax + by + cz = 0.
pub fn (r Reta) contem(p Ponto) bool {
	return math.abs(r.a * p.x + r.b * p.y + r.c * p.z) < 1e-9
}

// Reta por dois pontos: produto vetorial.
pub fn reta_por(p Ponto, q Ponto) Reta {
	return Reta{p.y * q.z - p.z * q.y, p.z * q.x - p.x * q.z, p.x * q.y - p.y * q.x}
}

// Interseção de duas retas: o mesmo produto vetorial (dualidade).
pub fn intersecao(r Reta, s Reta) Ponto {
	return Ponto{r.b * s.c - r.c * s.b, r.c * s.a - r.a * s.c, r.a * s.b - r.b * s.a}
}

// Dualidade: o ponto (x:y:z) vira a reta xX + yY + zZ = 0 e vice-versa.
pub fn (p Ponto) dual() Reta {
	return Reta{p.x, p.y, p.z}
}

pub fn (r Reta) dual() Ponto {
	return Ponto{r.a, r.b, r.c}
}

// Colinearidade de três pontos: determinante nulo.
pub fn colineares(p Ponto, q Ponto, r Ponto) bool {
	return math.abs(determinante(p, q, r)) < 1e-9
}

// Concorrência de três retas: o dual da colinearidade.
pub fn concorrentes(r Reta, s Reta, t Reta) bool {
	return colineares(r.dual(), s.dual(), t.dual())
}

pub fn determinante(p Ponto, q Ponto, r Ponto) f64 {
	return p.x * (q.y * r.z - q.z * r.y) - p.y * (q.x * r.z - q.z * r.x) +
		p.z * (q.x * r.y - q.y * r.x)
}

// Razão cruzada (A,B;C,D) de quatro pontos colineares:
//   ((C-A)/(C-B)) / ((D-A)/(D-B))   em qualquer parâmetro afim da reta.
// Calculada por determinantes 2×2 após projetar na reta: escolhemos
// as duas coordenadas em que a reta não degenera. É o invariante
// fundamental da geometria projetiva: não muda sob homografias.
pub fn razao_cruzada(a Ponto, b Ponto, c Ponto, d Ponto) f64 {
	// A reta por A e B diz quais coordenadas usar: descartamos a
	// coordenada correspondente ao maior |componente| da reta.
	l := reta_por(a, b)
	aa := [a.x, a.y, a.z]
	bb := [b.x, b.y, b.z]
	cc := [c.x, c.y, c.z]
	dd := [d.x, d.y, d.z]
	mut i := 0
	mut j := 1
	if math.abs(l.b) >= math.abs(l.a) && math.abs(l.b) >= math.abs(l.c) {
		i, j = 0, 2
	} else if math.abs(l.c) >= math.abs(l.a) && math.abs(l.c) >= math.abs(l.b) {
		i, j = 0, 1
	} else {
		i, j = 1, 2
	}
	det := fn [i, j] (u []f64, v []f64) f64 {
		return u[i] * v[j] - u[j] * v[i]
	}
	// (C-A)/(C-B) em coordenadas homogêneas da reta vira razão de
	// determinantes: det(C,A)/det(C,B); idem para D. Os fatores de
	// escala de cada ponto cancelam na divisão final.
	return (det(cc, aa) / det(cc, bb)) / (det(dd, aa) / det(dd, bb))
}

// Razão cruzada de quatro retas concorrentes: pela dualidade, é a
// razão cruzada dos pontos duais (que são colineares).
pub fn razao_cruzada_retas(r Reta, s Reta, t Reta, u Reta) f64 {
	return razao_cruzada(r.dual(), s.dual(), t.dual(), u.dual())
}

// Formatação estável com 6 casas (sem "-0.000000").
pub fn fmt(v f64) string {
	mut x := v
	if math.abs(x) < 0.0000005 {
		x = 0.0
	}
	return '${x:.6f}'
}

pub fn (p Ponto) texto() string {
	n := p.normalizado()
	return '(${fmt(n.x)} : ${fmt(n.y)} : ${fmt(n.z)})'
}

pub fn (r Reta) texto() string {
	n := r.normalizada()
	return '[${fmt(n.a)} : ${fmt(n.b)} : ${fmt(n.c)}]'
}
