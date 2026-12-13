// teoremas.v — Pappus, Desargues e perspectividade, com coordenadas
// concretas verificáveis à mão. Os teoremas clássicos da geometria
// projetiva viram contas de produto vetorial.
module ara347

pub struct ResultadoPappus {
pub:
	p            Ponto
	q            Ponto
	r            Ponto
	linha        Reta // a reta de Pappus por P, Q, R
	determinante f64  // ~0: os três são colineares
}

// Pappus: A, B, C sobre uma reta; A', B', C' sobre outra. Então
// P = AB' ∩ A'B, Q = AC' ∩ A'C, R = BC' ∩ B'C são colineares.
// Exemplo: y=0 com A(0,0) B(1,0) C(3,0); y=1 com A'(0,1) B'(2,1) C'(4,1).
// Sai P=(2/3,1/3), Q=(12/7,3/7), R=(5/2,1/2).
pub fn pappus() ResultadoPappus {
	a := afim(0, 0)
	b := afim(1, 0)
	c := afim(3, 0)
	a2 := afim(0, 1)
	b2 := afim(2, 1)
	c2 := afim(4, 1)
	p := intersecao(reta_por(a, b2), reta_por(a2, b))
	q := intersecao(reta_por(a, c2), reta_por(a2, c))
	r := intersecao(reta_por(b, c2), reta_por(b2, c))
	return ResultadoPappus{p, q, r, reta_por(p, q), determinante(p, q, r)}
}

pub struct ResultadoDesargues {
pub:
	p            Ponto
	q            Ponto
	r            Ponto
	eixo         Reta // o eixo de Desargues por P, Q, R
	determinante f64
}

// Desargues: dois triângulos em perspectiva a partir de um ponto
// têm os lados correspondentes se cortando sobre uma reta (o eixo).
// Exemplo: centro na origem; ABC = (1,0),(0,1),(1,1) e
// A'B'C' = (2,0),(0,3),(2,2). Sai P=(4,1), Q=(0:1:0) ideal,
// R=(4,-3): o eixo é a reta vertical x=4.
pub fn desargues() ResultadoDesargues {
	a := afim(1, 0)
	b := afim(0, 1)
	c := afim(1, 1)
	a2 := afim(2, 0)
	b2 := afim(0, 3)
	c2 := afim(2, 2)
	p := intersecao(reta_por(b, c), reta_por(b2, c2))
	q := intersecao(reta_por(a, c), reta_por(a2, c2))
	r := intersecao(reta_por(a, b), reta_por(a2, b2))
	return ResultadoDesargues{p, q, r, reta_por(p, r), determinante(p, q, r)}
}

// Perspectividade (projeção central): projeta um ponto p sobre a
// reta destino a partir do centro o: q = reta(o,p) ∩ destino.
pub fn projetar(centro Ponto, p Ponto, destino Reta) Ponto {
	return intersecao(reta_por(centro, p), destino)
}
