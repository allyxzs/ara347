// web.v — servidor HTTP próprio via net (TcpListener), só 127.0.0.1.
module ara347

import net
import strconv

pub fn servir(porta int) {
	mut listener := net.listen_tcp(.ip, '127.0.0.1:${porta}') or {
		eprintln('Erro ao ouvir em 127.0.0.1:${porta}: ${err}')
		return
	}
	println('ARA 347 ouvindo em http://127.0.0.1:${porta}/ (Ctrl+C para parar)')
	for {
		mut conn := listener.accept() or { continue }
		mut buf := []u8{len: 8192}
		n := conn.read(mut buf) or { 0 }
		if n > 0 {
			conn.write_string(responder(buf[..n].bytestr())) or {}
		}
		conn.close() or {}
	}
}

fn responder(requisicao string) string {
	linhas := requisicao.split('\n')
	if linhas.len == 0 {
		return erro(400, 'Bad Request', 'requisição vazia')
	}
	partes := linhas[0].trim_space().split(' ')
	if partes.len < 2 {
		return erro(400, 'Bad Request', 'requisição malformada')
	}
	if partes[0] != 'GET' {
		return erro(405, 'Method Not Allowed', 'método não permitido')
	}
	return rotear(partes[1])
}

fn rotear(caminho string) string {
	mut rota := caminho
	mut params := map[string]string{}
	if idx := caminho.index('?') {
		rota = caminho[..idx]
		for par in caminho[idx + 1..].split('&') {
			if eq := par.index('=') {
				params[par[..eq]] = par[eq + 1..]
			} else if par.len > 0 {
				params[par] = ''
			}
		}
	}
	match rota {
		'/' {
			return resposta(200, 'OK', 'text/html; charset=utf-8', pagina_inicial())
		}
		'/api/razao' {
			return api_razao(params)
		}
		'/api/pappus' {
			return api_pappus()
		}
		'/api/conica' {
			return api_conica(params)
		}
		'/api/grafico.svg' {
			return resposta(200, 'OK', 'image/svg+xml; charset=utf-8', gerar_grafico_svg())
		}
		else {
			return erro(404, 'Not Found', 'rota não encontrada: ${rota}')
		}
	}
}

// /api/razao?a=0&b=1&c=2&d=3 — razão cruzada no eixo x.
fn api_razao(params map[string]string) string {
	mut t := []f64{}
	for chave in ['a', 'b', 'c', 'd'] {
		texto := params[chave] or {
			return erro(400, 'Bad Request', 'parâmetro ${chave} ausente (use a, b, c, d)')
		}
		v := strconv.atof64(texto) or {
			return erro(400, 'Bad Request', 'parâmetro ${chave} inválido: ${texto}')
		}
		t << v
	}
	if t[2] == t[1] || t[3] == t[1] || t[3] == t[0] {
		return erro(400, 'Bad Request', 'pontos repetidos não têm razão cruzada')
	}
	valor := razao_cruzada(afim(t[0], 0), afim(t[1], 0), afim(t[2], 0), afim(t[3], 0))
	return json_resposta(json_objeto([
		['a', json_numero(t[0])],
		['b', json_numero(t[1])],
		['c', json_numero(t[2])],
		['d', json_numero(t[3])],
		['razao_cruzada', json_numero(valor)],
	]))
}

fn api_pappus() string {
	pap := pappus()
	return json_resposta(json_objeto([
		['p', json_ponto(pap.p)],
		['q', json_ponto(pap.q)],
		['r', json_ponto(pap.r)],
		['determinante', json_numero(pap.determinante)],
		['colineares', json_logico(colineares(pap.p, pap.q, pap.r))],
	]))
}

// /api/conica?nome=circulo|hiperbole|parabola (padrão: circulo)
fn api_conica(params map[string]string) string {
	nome := params['nome'] or { 'circulo' }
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
			return erro(400, 'Bad Request',
				'cônica desconhecida: ${nome} (use circulo, hiperbole, parabola)')
		}
	}
	cortes := k.intersecao_reta(reta(0, 1, 0))
	mut itens := []string{}
	for corte in cortes {
		itens << json_ponto(corte)
	}
	return json_resposta(json_objeto([
		['nome', json_texto(nome)],
		['equacao', json_texto(descricao)],
		['intersecao_y_0', json_lista(itens)],
	]))
}

fn pagina_inicial() string {
	linhas := [
		'<!DOCTYPE html>',
		'<html lang="pt-BR">',
		'<head><meta charset="utf-8"><title>ARA 347 — Geometria Projetiva</title></head>',
		'<body style="background:#0d1117;color:#e6edf3;font-family:monospace;text-align:center">',
		'<h1>ARA 347 — Geometria Projetiva em V</h1>',
		'<p><em>"O infinito fica logo ali."</em></p>',
		'<img src="/api/grafico.svg" alt="Configuração de Pappus" width="760">',
		'<p>API: /api/razao?a=0&amp;b=1&amp;c=2&amp;d=3 · /api/pappus · /api/conica?nome=circulo</p>',
		'</body></html>',
	]
	return linhas.join('\n') + '\n'
}

fn json_resposta(corpo string) string {
	return resposta(200, 'OK', 'application/json; charset=utf-8', corpo + '\n')
}

fn erro(codigo int, motivo string, mensagem string) string {
	return resposta(codigo, motivo, 'application/json; charset=utf-8', json_objeto([
		['erro', json_texto(mensagem)],
	]) + '\n')
}

fn resposta(codigo int, motivo string, tipo string, corpo string) string {
	return 'HTTP/1.1 ${codigo} ${motivo}\r\nContent-Type: ${tipo}\r\nContent-Length: ${corpo.len}\r\nConnection: close\r\n\r\n${corpo}'
}
