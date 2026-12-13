// gerar_svg.v — regenera assets/grafico.svg a partir do código.
// Rode com `make grafico`; o CI regenera e confere com git diff.
module main

import os
import ara347

fn main() {
	os.write_file('assets/grafico.svg', ara347.gerar_grafico_svg()) or {
		eprintln('Erro ao escrever assets/grafico.svg: ${err}')
		exit(1)
	}
	println('assets/grafico.svg regenerado.')
}
