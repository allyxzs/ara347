// homografia.v — projetividades do plano: matrizes 3×3 invertíveis.
//
// Uma homografia (projetividade) leva pontos por p ↦ Hp e retas por
// r ↦ (H⁻¹)ᵀr, de modo que a incidência se preserva: r·p = 0 implica
// ((H⁻¹)ᵀr)·(Hp) = 0. Homografias preservam colinearidade,
// concorrência e a razão cruzada — mas não distâncias nem ângulos.
module ara347

import math

pub struct Matriz {
pub:
	m [3][3]f64
}

pub fn matriz(linhas [3][3]f64) Matriz {
	return Matriz{linhas}
}

pub fn identidade() Matriz {
	return Matriz{[[1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0.0, 0.0, 1.0]]}
}

pub fn (h Matriz) aplicar(p Ponto) Ponto {
	return Ponto{h.m[0][0] * p.x + h.m[0][1] * p.y + h.m[0][2] * p.z, h.m[1][0] * p.x + h.m[1][1] * p.y + h.m[1][2] * p.z, h.m[2][0] * p.x + h.m[2][1] * p.y + h.m[2][2] * p.z}
}

// Reta imagem: (H⁻¹)ᵀ r.
pub fn (h Matriz) aplicar_reta(r Reta) Reta {
	inv_t := h.inversa().transposta()
	q := inv_t.aplicar(Ponto{r.a, r.b, r.c})
	return Reta{q.x, q.y, q.z}
}

// Composição: (h ∘ g)(p) = h(g(p)).
pub fn (h Matriz) compor(g Matriz) Matriz {
	mut r := [3][3]f64{}
	for i in 0 .. 3 {
		for j in 0 .. 3 {
			mut s := 0.0
			for k in 0 .. 3 {
				s += h.m[i][k] * g.m[k][j]
			}
			r[i][j] = s
		}
	}
	return Matriz{r}
}

pub fn (h Matriz) transposta() Matriz {
	mut r := [3][3]f64{}
	for i in 0 .. 3 {
		for j in 0 .. 3 {
			r[i][j] = h.m[j][i]
		}
	}
	return Matriz{r}
}

pub fn (h Matriz) determinante() f64 {
	m := h.m
	return m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) -
		m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0]) +
		m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0])
}

// Inversa pela adjunta (cofatores transpostos) / determinante.
pub fn (h Matriz) inversa() Matriz {
	m := h.m
	cof := [
		[m[1][1] * m[2][2] - m[1][2] * m[2][1], -(m[1][0] * m[2][2] - m[1][2] * m[2][0]),
			m[1][0] * m[2][1] - m[1][1] * m[2][0]],
		[-(m[0][1] * m[2][2] - m[0][2] * m[2][1]), m[0][0] * m[2][2] - m[0][2] * m[2][0],
			-(m[0][0] * m[2][1] - m[0][1] * m[2][0])],
		[m[0][1] * m[1][2] - m[0][2] * m[1][1], -(m[0][0] * m[1][2] - m[0][2] * m[1][0]),
			m[0][0] * m[1][1] - m[0][1] * m[1][0]],
	]
	det := h.determinante()
	mut r := [3][3]f64{}
	for i in 0 .. 3 {
		for j in 0 .. 3 {
			r[i][j] = cof[j][i] / det
		}
	}
	return Matriz{r}
}

pub fn (h Matriz) texto() string {
	mut linhas := []string{}
	for i in 0 .. 3 {
		linhas << '[${fmt(h.m[i][0])} ${fmt(h.m[i][1])} ${fmt(h.m[i][2])}]'
	}
	return linhas.join(' ')
}

// Homografia de exemplo do demo/testes (determinante 3).
pub fn homografia_exemplo() Matriz {
	return matriz([[2.0, 1.0, 0.0], [0.0, 1.0, 1.0], [1.0, 0.0, 1.0]])
}

// Projetividade que leva os 4 pontos dados (nenhum trio colinear)
// nos 4 pontos-alvo, via o referencial projetivo padrão:
// primeiro construímos A que leva (1:0:0),(0:1:0),(0:0:1),(1:1:1)
// nos pontos dados; a resposta é B⁻¹... na verdade alvo = B∘A⁻¹.
fn referencial(p1 Ponto, p2 Ponto, p3 Ponto, p4 Ponto) Matriz {
	// Colunas λ1p1, λ2p2, λ3p3 com λ1p1+λ2p2+λ3p3 = p4.
	base := matriz([[p1.x, p2.x, p3.x], [p1.y, p2.y, p3.y], [p1.z, p2.z, p3.z]])
	lambda := base.inversa().aplicar(p4)
	return matriz([
		[lambda.x * p1.x, lambda.y * p2.x, lambda.z * p3.x],
		[lambda.x * p1.y, lambda.y * p2.y, lambda.z * p3.y],
		[lambda.x * p1.z, lambda.y * p2.z, lambda.z * p3.z],
	])
}

pub fn projetividade_4_pontos(origem []Ponto, destino []Ponto) Matriz {
	a := referencial(origem[0], origem[1], origem[2], origem[3])
	b := referencial(destino[0], destino[1], destino[2], destino[3])
	return b.compor(a.inversa())
}

pub fn perto(a f64, b f64) bool {
	return math.abs(a - b) < 1e-9
}
