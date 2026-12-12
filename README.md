<p align="center">
  <img src="assets/logo.svg" alt="Logo do ARA 347" width="180">
</p>

<h1 align="center">ARA 347 — Geometria Projetiva em V</h1>

<p align="center"><em>"O infinito fica logo ali."</em></p>

<p align="center">
  <img src="assets/print.png" alt="Terminal executando o demo do ARA 347" width="820">
</p>

<p align="center">
  <img src="assets/demo.gif" alt="Animação do demo do ARA 347" width="820">
</p>

Agente de **geometria projetiva** da família ARA, de **allyxzs**,
escrito em **V** (0.5.3) com **zero dependências externas** — só a
linguagem e sua biblioteca padrão, com harness de testes próprio.

Na geometria projetiva, paralelas se encontram: cada direção ganha um
**ponto ideal** sobre a **reta do infinito**, e o plano vira uma
superfície onde pontos e retas são perfeitamente duais. Distâncias e
ângulos desaparecem — o que sobra é incidência, colinearidade e um
único invariante numérico: a **razão cruzada**.

## O que ele calcula

- **Coordenadas homogêneas**: pontos `(x:y:z)` e retas `[a:b:c]`,
  incidência por produto escalar nulo, reta por dois pontos e
  interseção de duas retas pelo mesmo produto vetorial — a
  **dualidade ponto ↔ reta** em ação.
- **O infinito**: pontos ideais `(dx:dy:0)`, a reta do infinito
  `z = 0` e o encontro das paralelas `y=0` e `y=1` em `(1:0:0)`.
- **Razão cruzada**: de quatro pontos colineares e de quatro retas
  concorrentes; `(0,1;2,3) = 4/3`, o caso **harmônico** vale `-1`, e o
  valor não muda sob homografias nem perspectividades.
- **Homografias**: matrizes 3×3 levando pontos por `H` e retas por
  `(H⁻¹)ᵀ`, composição, inversa e a **projetividade que leva 4 pontos
  em 4 pontos** (nenhum trio colinear).
- **Pappus e Desargues**: os dois teoremas clássicos verificados com
  coordenadas concretas — em Pappus, `P=(2/3,1/3)`, `Q=(12/7,3/7)`,
  `R=(5/2,1/2)` colineares; em Desargues, o eixo é a reta `x=4` e um
  dos encontros é o ponto ideal `(0:1:0)`.
- **Cônicas projetivas**: forma quadrática simétrica 3×3 — círculo
  `x²+y²=z²`, hipérbole `xy=z²` e parábola `x²=yz` são a mesma cônica
  vista com retas do infinito diferentes. **Polar**, tangente, polo e
  interseção reta-cônica com 0, 1 (tangente) ou 2 pontos.
- **Perspectividade**: projeção central de uma reta em outra a partir
  de um centro, preservando a razão cruzada.

Tudo é **determinístico**: os valores do demo são conferidos nos
testes contra os valores conhecidos, com tolerância de `1e-9`.

<p align="center">
  <img src="assets/grafico.svg" alt="Configuração de Pappus" width="760">
</p>

## Demonstração

```
$ ./bin/ara347 demo
ARA 347 — Geometria Projetiva em V
"O infinito fica logo ali."

== Pontos homogêneos e o infinito ==
  paralelas y=0 e y=1 se encontram em (1.000000 : 0.000000 : 0.000000) (ponto ideal)
  reta por (1,0) e (0,1): [-1.000000 : -1.000000 : 1.000000] (x + y = 1)
  dualidade: o ponto (2:3:1) vira a reta [2.000000 : 3.000000 : 1.000000]

== Razão cruzada ==
  (A,B;C,D) com A=0 B=1 C=2 D=3 no eixo x: 1.333333 = 4/3
  harmônica (-1, 1; 0, infinito): -1.000000
  sob a homografia H: 1.333333 (invariante)
  perspectividade de (0,2) sobre y=1: 1.333333 (preservada)

== Pappus e Desargues ==
  Pappus: P=(0.666667 : 0.333333 : 1.000000) Q=(1.714286 : 0.428571 : 1.000000) R=(2.500000 : 0.500000 : 1.000000)
  determinante (colinearidade) = 0.000000
  Desargues: P=(4.000000 : 1.000000 : 1.000000) Q=(0.000000 : 1.000000 : 0.000000) R=(4.000000 : -3.000000 : 1.000000)
  eixo de Desargues: [-0.250000 : 0.000000 : 1.000000] (a reta x = 4)

== Cônica projetiva ==
  círculo x²+y²=z² contém (3:4:5): sim
  tangente em (1:0:1): [-1.000000 : 0.000000 : 1.000000] (a reta x = z)
  polar de (2:0:1): [-2.000000 : 0.000000 : 1.000000] (a reta 2x = z)
  reta y=0 corta o círculo em 2 pontos: (1.000000 : 0.000000 : 1.000000) e (-1.000000 : 0.000000 : 1.000000)
```

## Comandos

| Comando | O que faz |
| --- | --- |
| `./bin/ara347 --version` | mostra a versão (`ARA 347 1.0.0`) |
| `./bin/ara347 demo` | demonstração determinística |
| `./bin/ara347 razao <a> <b> <c> <d>` | razão cruzada de 4 pontos do eixo x |
| `./bin/ara347 pappus` | teorema de Pappus com coordenadas |
| `./bin/ara347 desargues` | teorema de Desargues com coordenadas |
| `./bin/ara347 conica [nome]` | cônica projetiva (`circulo`, `hiperbole`, `parabola`) |
| `./bin/ara347 dualidade` | dualidade ponto ↔ reta e o infinito |
| `./bin/ara347 serve [--port 3470]` | interface web em `127.0.0.1:3470` |

Comando inválido mostra a ajuda em português no stderr e sai com 1.

## Interface web

`./bin/ara347 serve` sobe um servidor HTTP próprio (só `127.0.0.1`,
via `net` da stdlib):

- `/` — página inicial com o gráfico de Pappus;
- `/api/razao?a=0&b=1&c=2&d=3` — razão cruzada em JSON;
- `/api/pappus` — os pontos P, Q, R e a colinearidade;
- `/api/conica?nome=circulo` — equação e interseção com `y=0`
  (`hiperbole` e `parabola` também);
- `/api/grafico.svg` — o gráfico gerado pelo código.

JSON montado à mão; parâmetros inválidos → 400, rota desconhecida →
404, método diferente de GET → 405.

## Como rodar

Requer o compilador **V 0.5.3** (https://github.com/vlang/v/releases,
asset `v_linux.zip`). O lançador usa a variável `V` ou o `v` do PATH e
compila na primeira execução:

```sh
./bin/ara347 demo
make test        # harness próprio: 66/66 testes
make build       # compila build/ara347
make grafico     # regenera assets/grafico.svg
make clean
```

Se o `v` não estiver no PATH, aponte a variável: `make test V=~/vlang/v/v`.

## Estrutura

```
ara347/
├── bin/ara347              lançador (sh): compila na 1ª execução
├── src/
│   ├── main.v              ponto de entrada
│   └── ara347/
│       ├── ponto.v         pontos/retas homogêneas, dualidade, razão cruzada
│       ├── homografia.v    matrizes 3×3, projetividades
│       ├── conica.v        cônicas, polar, interseção reta-cônica
│       ├── teoremas.v      Pappus, Desargues, perspectividade
│       ├── json.v          JSON montado à mão
│       ├── svg.v           grafico.svg determinístico
│       ├── demo.v          demonstração
│       ├── cli.v           comandos
│       └── web.v           servidor HTTP (só 127.0.0.1)
├── tests/testes.v          harness próprio (66 verificações)
├── tools/
│   ├── gerar_svg.v         regenera assets/grafico.svg
│   └── make_gifs.py        gera demo.gif/print.png (PIL, 820×460)
├── assets/                 logo.svg, grafico.svg, demo.gif, print.png
├── v.mod                   manifesto do módulo V
├── Makefile
└── .github/workflows/ci.yml
```

## Licença

MIT — veja [LICENSE](LICENSE). De **allyxzs**, família ARA.
