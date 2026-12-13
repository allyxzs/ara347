// json.v — JSON montado à mão (sem dependências).
module ara347

import strings

pub fn json_escapar(s string) string {
	mut sb := strings.new_builder(s.len + 8)
	for c in s {
		if c == `"` {
			sb.write_string('\\"')
		} else if c == `\\` {
			sb.write_string('\\\\')
		} else if c == `\n` {
			sb.write_string('\\n')
		} else {
			sb.write_u8(c)
		}
	}
	return sb.str()
}

pub fn json_texto(s string) string {
	return '"' + json_escapar(s) + '"'
}

pub fn json_numero(v f64) string {
	return fmt(v)
}

pub fn json_logico(b bool) string {
	return if b { 'true' } else { 'false' }
}

pub fn json_lista(itens []string) string {
	return '[' + itens.join(', ') + ']'
}

pub fn json_objeto(pares [][]string) string {
	mut partes := []string{}
	for par in pares {
		partes << json_texto(par[0]) + ': ' + par[1]
	}
	return '{' + partes.join(', ') + '}'
}

pub fn json_ponto(p Ponto) string {
	n := p.normalizado()
	return json_objeto([
		['x', json_numero(n.x)],
		['y', json_numero(n.y)],
		['z', json_numero(n.z)],
		['ideal', json_logico(n.eh_ideal())],
	])
}
