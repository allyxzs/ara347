// conica.v — cônicas projetivas: formas quadráticas simétricas 3×3.
//
// Uma cônica é {p : pᵀCp = 0} com C simétrica. A polar de um ponto p
// é a reta Cp; se p está sobre a cônica, a polar é a reta tangente.
// Círculo, elipse, parábola e hipérbole afins são a mesma cônica
// projetiva vista com retas do infinito diferentes.
module ara347

import math

pub struct Conica {
pub:
	c Matriz // simétrica
}

pub fn conica(c Matriz) Conica {
	return Conica{c}
}

// Círculo unitário projetivo: x² + y² = z².
pub fn circulo() Conica {
	return Conica{matriz([[1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0.0, 0.0, -1.0]])}
}

// Hipérbole xy = z² (assíntotas são os eixos).
pub fn hiperbole() Conica {
	return Conica{matriz([[0.0, 0.5, 0.0], [0.5, 0.0, 0.0], [0.0, 0.0, -1.0]])}
}

// Parábola y z = x² (tangente à reta do infinito).
pub fn parabola() Conica {
	return Conica{matriz([[1.0, 0.0, 0.0], [0.0, 0.0, -0.5], [0.0, -0.5, 0.0]])}
}

// Valor da forma quadrática pᵀCp (0 sobre a cônica).
pub fn (k Conica) valor(p Ponto) f64 {
	q := k.c.aplicar(p)
	return p.x * q.x + p.y * q.y + p.z * q.z
}

pub fn (k Conica) contem(p Ponto) bool {
	return math.abs(k.valor(p)) < 1e-9
}

// Polar de p: a reta Cp. Se p ∈ cônica, é a tangente em p.
pub fn (k Conica) polar(p Ponto) Reta {
	q := k.c.aplicar(p)
	return Reta{q.x, q.y, q.z}
}

// Polo de uma reta r: o ponto C⁻¹r (inverso da polar).
pub fn (k Conica) polo(r Reta) Ponto {
	return k.c.inversa().aplicar(Ponto{r.a, r.b, r.c})
}

// Interseção de uma reta com a cônica: sobre a reta, os pontos são
// α·p0 + β·p1 e a cônica vira a quadrática homogênea
// qc·α² + qb·αβ + qa·β² = 0. Devolve 0, 1 (tangente) ou 2 pontos.
pub fn (k Conica) intersecao_reta(r Reta) []Ponto {
	// Dois pontos distintos sobre r: anulamos a coordenada maior.
	mut p0 := Ponto{}
	mut p1 := Ponto{}
	if math.abs(r.a) >= math.abs(r.b) && math.abs(r.a) >= math.abs(r.c) {
		p0 = Ponto{-r.c / r.a, 0.0, 1.0}
		p1 = Ponto{-r.b / r.a, 1.0, 0.0}
	} else if math.abs(r.b) >= math.abs(r.c) {
		p0 = Ponto{0.0, -r.c / r.b, 1.0}
		p1 = Ponto{1.0, -r.a / r.b, 0.0}
	} else {
		p0 = Ponto{1.0, 0.0, -r.a / r.c}
		p1 = Ponto{0.0, 1.0, -r.b / r.c}
	}
	qa := k.valor(p1)
	qc := k.valor(p0)
	cp1 := k.c.aplicar(p1)
	qb := 2.0 * (p0.x * cp1.x + p0.y * cp1.y + p0.z * cp1.z)
	combina := fn [p0, p1] (alfa f64, beta f64) Ponto {
		return Ponto{alfa * p0.x + beta * p1.x, alfa * p0.y + beta * p1.y, alfa * p0.z + beta * p1.z}
	}
	mut pontos := []Ponto{}
	if math.abs(qa) < 1e-12 {
		// p1 está sobre a cônica; o outro ponto vem de qc + qb·t = 0
		// (se qb também é 0, a reta é tangente em p1).
		if math.abs(qb) > 1e-12 {
			pontos << combina(1.0, -qc / qb)
		}
		pontos << p1
		return pontos
	}
	disc := qb * qb - 4.0 * qa * qc
	if disc < -1e-9 {
		return pontos
	}
	if disc < 1e-9 {
		pontos << combina(1.0, -qb / (2.0 * qa))
		return pontos
	}
	raiz := math.sqrt(disc)
	for sinal in [1.0, -1.0] {
		pontos << combina(1.0, (-qb + sinal * raiz) / (2.0 * qa))
	}
	return pontos
}
