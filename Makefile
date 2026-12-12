V ?= v
CAMINHO := -path "src|@vlib|@vmodules"
FONTES := $(wildcard src/*.v src/ara347/*.v)

.PHONY: build test demo grafico clean

build: build/ara347

build/ara347: $(FONTES)
	mkdir -p build
	$(V) $(CAMINHO) -o build/ara347 src/main.v

test: build
	$(V) $(CAMINHO) -o build/testes tests/testes.v
	./build/testes

demo: build
	./bin/ara347 demo

grafico:
	mkdir -p build
	$(V) $(CAMINHO) -o build/gerar_svg tools/gerar_svg.v
	./build/gerar_svg

clean:
	rm -rf build
