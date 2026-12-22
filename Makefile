
all: debug otimizado

#=== === === === === === === === === === === === === === === ==== == === ==
VERSOES_DIR = $(CCODES)/versions
VERSAO = v0.3.0
CONTEUDO = lib/ src/ makefile
NOME = codigo-info
CAMINHO = $(VERSOES_DIR)/$(NOME).$(VERSAO)

# Tal biblioteca apenas funciona na máquina do desenvolvedor do projeto.
#BASE = $(UNIX_CODES)			No WSL do Windows.
BASE					 = ./lib
LIB_UTILS_HEADERS  = $(BASE)/utilitarios-em-c/include
LIB_UTILS_DYN_BINS = $(BASE)/utilitarios-em-c/bin/shared
LIB_UTILS_ST_BINS  = $(BASE)/utilitarios-em-c/bin/static
# Bibliotecas que já vem no pacote baixado.
LOCAL_UTILS_HEADERS	= ./lib/include
LOCAL_UTILS_BINS		= ./lib/
# Compiladores utilizados:
CLANGCPP = g++
CARGO		= cargo
CLANG		= gcc

salva:
	tar -cvf $(CAMINHO).tar $(CONTEUDO)

clean:
	@echo "removendo 'build'(construturos) e 'bin'(executaveis)..."
	rm -frv bin/ build/ lib/*.a lib/*.rlib lib/*.so lib/include/

backups:
	@echo -e "\nvisualizar todos backups deste projeto:"
	@ls --sort=time -1 ../versions/codigo-info*.tar

extrai-lib:
	tar -xf lib/utils-linux-x86_64.tar
	@echo "Biblioteca local para máquina x86_64 foi extraida com sucesso."


# Apenas funciona na máquina do desenvolvedor do projeto. Você obviamente
# não precisa fazer isso, pois os binários necessários já vem junto.
importa-biblioteca-externas:
	@mkdir -p lib/include
	@echo "Criado diretórios 'lib' e subdiretórios 'include'."
	@cp -fuv	$(LIB_UTILS_ST_BINS)/libteste.a				\
				$(LIB_UTILS_ST_BINS)/libterminal.a			\
				$(LIB_UTILS_ST_BINS)/libvisualiza.a			\
				$(LIB_UTILS_ST_BINS)/libcomputa.a			\
				$(LIB_UTILS_ST_BINS)/libcolecoes.a			\
				$(LIB_UTILS_ST_BINS)/libbasico.a				\
				./lib/
	@cp -fuv	$(LIB_UTILS_HEADERS)/legivel.h						\
				$(LIB_UTILS_HEADERS)/hashtable_ref.h				\
				$(LIB_UTILS_HEADERS)/memoria.h						\
				$(LIB_UTILS_HEADERS)/listaarray_ref.h				\
				$(LIB_UTILS_HEADERS)/estringue.h						\
				$(LIB_UTILS_HEADERS)/teste.h							\
				$(LIB_UTILS_HEADERS)/tempo.h							\
				$(LIB_UTILS_HEADERS)/terminal.h						\
				$(LIB_UTILS_HEADERS)/impressao.h						\
				$(LIB_UTILS_HEADERS)/macros.h							\
				$(LIB_UTILS_HEADERS)/definicoes.h					\
				$(LIB_UTILS_HEADERS)/primitivos.h					\
				$(LIB_UTILS_HEADERS)/conjunto_ref.h					\
				./lib/include
	@echo "As bibliotecas estáticas liblegivel, libhtref, libmemoria, liblaref e libestringue foram copiadas com sucesso."
	@tar -xf lib/utils-linux-x86_64.tar ./lib/include/caminho-base.h

#=== === === === === === === === === === === === === === === ==== == === ==
DEBUG_FLAGS = -D_MODO_DEBUG \
				  -D_FILTRA_TODOS_ARQUIVOS \
				  -D_REDIMENSIONA \
				  -U_REDIMENSIONA
DEPS = build/arraylist.o build/legivel.o build/tempo.o
SRCS = src/main.c src/hashtable.c

cria-diretorios:
	@mkdir --mode=0770 -p bin/tests/ lib/include build/
	@echo "Todos diretórios estão estruturados."

unit-tests: cria-diretorios
	gcc -I $(UNIX_CODES)/utilitarios-em-c/include -D__unit_tests__ \
		 -Ofast -Wall \
		 -o bin/unit-tests src/main.c \
		 -Llib -lvisualiza -llegivel


#=== === === === === === === === === === === === === === === ==== == === ==
#						Testes Unitários de Cada Módulo
#=== === === === === === === === === === === === === === === ==== == === ==
variaveis_de_ambiente:
	gcc -g3 -O0 -I$(LOCAL_UTILS_HEADERS) -Wall \
		-D__unit_tests__ -D__debug__ \
		-o ./bin//tests/ut-$@ ./src/$@.c \
		-L$(LOCAL_UTILS_BINS) -lteste -lcomputa -lvisualiza -lcolecoes \
			 -lm

test-exibidorvar:
	gcc -g3 -O0 -I$(LOCAL_UTILS_HEADERS) -Wall \
		-D__unit_tests__ -D__debug__ \
		-o ./bin//tests/ut-exibidorvar ./src/variaveis_de_ambiente.c \
		-L$(LOCAL_UTILS_BINS) -lteste -lcomputa -lvisualiza -lcolecoes \
			 -lm

test-linquers:
	rustc --out-dir=bin/tests/pacotes-externos/ --test pacotes-externos/src/linque.rs

test-linque: caminho-base
	@gcc -g3 -O0 -I$(LIB_UTILS_HEADERS) -Ilib/include -Wall -pedantic \
					-D__unit_tests__ -D__debug__ \
			-c -o ./build/linque-test.o ./src/linque.c
	@echo "Objeto 'linque-test.o' criado em 'build'."
	@gcc -I./lib/include -I$(LIB_UTILS_HEADERS) \
		 -o ./bin/tests/ut-linque build/linque-test.o \
		 -L$(LIB_UTILS_ST_BINS) -lcolecoes -lvisualiza -lteste -lm \
		 -L./lib/ -lcaminhobase
	@echo "Teste 'ut-linque' compilado."

test-menu:
	@gcc -I$(LIB_UTILS_HEADERS) -D__unit_tests__ -D__debug__ \
		 -c -o build/menu-test.o src/menu.c
	@echo "Objeto menu-test.o gerado em 'build'."
	gcc -I$(LIB_UTILS_HEADERS) -o bin/tests/ut-menu build/linque.o \
			build/menu-test.o build/variaveis_de_ambiente-debug.o \
			build/filtro-debug.o build/classificacao-debug.o \
			build/funcionalidades-debug.o \
		-L$(LIB_UTILS_ST_BINS) -lcolecoes -lbasico -lestringue -lvisualiza \
									  -lterminal -lm -lcomputa -lteste

test-funcionalidades:
	@$(CLANG) -c -I$(LOCAL_UTILS_HEADERS) -std=c11 \
				 -D__unit_tests__ -D__debug__ \
				 -o build/funcionalidades-test.obj src/funcionalidades.c
	@echo "O objeto dos testes unitários 'funcionalidades-test' foi gerado."
	@$(CLANG) -I$(LOCAL_UTILS_HEADERS) -o \
		bin/tests/ut-fucionalidades build/funcionalidades-test.obj \
		-L$(LIB_UTILS_ST_BINS) -lteste -lm \
		-L$(LOCAL_UTILS_BINS) -lcaminhobase
	@echo "O testes unitário 'ut-funcionalidades' foi compilado em 'bin/tests'."

#=== === === === === === === === === === === === === === === ==== == === ==
obj-linque:
	@gcc -I$(LOCAL_UTILS_HEADERS) -O3 -Oz -Wall -pedantic -Wextra -Werror \
		-c -o build/linque.o src/linque.c
	@echo "Compilado objeto do 'linque'."

obj-menu:
	@gcc -I$(LOCAL_UTILS_HEADERS) -O3 -Oz -Wall -pedantic -Wextra -Werror \
		-c -o build/menu.o src/menu.c
	@echo "Compilado objeto do 'menu'."

#=== === === === === === === === === === === === === === === ==== == === ==

cria-raiz-programas:
	@mkdir -p build/cmd-frequencia build/ build/pacotes-externos/
	@mkdir -p bin/programs
	@echo "Diretório dos programas criados com sucesso."

cmd-frequencia-debug:
	@$(CLANGCPP) -O0 -g3 -c -o \
		build/cmd-frequencia/main-debug.o src/cmd-frequencia/src/main.cpp
	@echo "Objeto 'main-debug.o' de 'cmd-frequencia' compilado."
	@$(CLANGCPP) -std=c++17 -O0 -g3 -I$(LIB_UTILS_HEADERS) \
					-c -o build/cmd-frequencia/lincagem-debug.o \
							src/cmd-frequencia/src/lincagem.cpp
	@echo "Objeto 'lincagem-debug.o' de 'cmd-frequencia' compilado."
	@$(CLANGCPP) -std=c++17 -O0 -g3 -I$(LIB_UTILS_HEADERS) \
		-c -o build/cmd-frequencia/extracao_comando-debug.o \
				src/cmd-frequencia/src/extracao_comando.cpp
	@echo "Objeto lincagem-debug compilado com sucesso."
	@$(CLANGCPP) -I$(LIB_UTILS_HEADERS) \
		-o bin/programs/cmd-frequencia-debug \
			build/cmd-frequencia/main-debug.o \
			build/cmd-frequencia/lincagem-debug.o \
			build/cmd-frequencia/extracao_comando-debug.o \
		-L$(LIB_UTILS_ST_BINS) -lbasico
	@echo "Executável 'debug' do 'cmd-frequencia' compilado em 'bin/programs'."

pacotes-externos-debug:
	@cd src/pacotes-externos && \
		$(CARGO) build --target-dir=../../build/pacotes-externos/target-pe/
	@echo "Projeto Rust compilado com sucesso."
	@ln -f -T build/pacotes-externos/target-pe/debug/cargo-listagem \
			bin/programs/pacotes-externos-debug
	@echo "Hard linque ligando binário criado."

pacotes-externos-release: cria-raiz-programas
	@cargo build -q --manifest-path src/pacotes-externos/Cargo.toml \
			 --release --target-dir build/pacotes-externos/
	@echo "Projeto Rust compilado com sucesso."
	@ln -f -T build/pacotes-externos/release/cargo-listagem \
			bin/programs/pacotes-externos
	@echo "Hard linque ligando binário criado."

cmd-frequencia-release: cria-raiz-programas
	@$(CLANGCPP) -I$(LIB_UTILS_HEADERS) -O3 -c -o \
		build/cmd-frequencia/main.o src/cmd-frequencia/src/main.cpp
	@echo "Objeto 'main' compilado com sucesso."
	@$(CLANGCPP) -std=c++17 -O3 -I$(LIB_UTILS_HEADERS) -c -o \
					 build/cmd-frequencia/lincagem.o \
					 src/cmd-frequencia/src/lincagem.cpp
	@echo "Objeto 'lincagem' compilado com sucesso."
	@$(CLANGCPP) -std=c++17 -O3 -I$(LIB_UTILS_HEADERS) \
		-c -o build/cmd-frequencia/extracao-comando.o \
				src/cmd-frequencia/src/extracao_comando.cpp
	@echo "Objeto 'extração-comando' compilado com sucesso."
	@$(CLANGCPP) -Ilib/include \
		-o bin/programs/cmd-frequencia \
			build/cmd-frequencia/main.o \
			build/cmd-frequencia/lincagem.o \
			build/cmd-frequencia/extracao-comando.o \
		-Llib/ -lteste -lvisualiza
	@echo "Lincados num binário chamado 'cmd-frequencia'."

# Este caso é necessário o compilador de C/C++ no linux para progressir a
# compilação.
tempo-execucao-release:
	@clang-cl.exe /O2 /Ot \
		/c /Fobuild/tempo-execucao-main-release.o \
			./tempo-execucao/main.c
	@echo "Objeto 'tempo-execucao-main-release' gerado."
	@clang-cl.exe /O2 /Ot \
		/c /Fobuild/legivel-release.o \
			./tempo-execucao/legivel.c
	@echo "Objeto 'legivel-release' gerado."
	@clang-cl.exe /O2 /Ot /c /Fobuild/motor-release.o ./tempo-execucao/motor.c
	@echo "Objeto 'motor-release' gerado."
	@clang-cl.exe /Fe:./bin/programs/tempo-execucao.exe \
		build/legivel-release.o						\
		build/motor-release.o						\
		build/tempo-execucao-main-release.o
	@echo "Executavel 'tempo-execucao-release' compilado em 'bin/programs'."

caminho-base:
	@rustc --out-dir=lib/ --crate-type=staticlib --crate-name=caminhobase \
			 src/pacotes-externos/src/linque.rs \
			 -C strip=debuginfo -C opt-level=3
	@echo "Biblioteca estática 'libcaminhobase' gerada em 'lib'."

caminho-base-debug:
	@rustc -g --crate-type=staticlib --crate-name=caminhobase \
			 --out-dir=./build  src/pacotes-externos/src/linque.rs
	@echo "Biblioteca estática[debug] 'libcaminhobase.a' gerada em 'build'."

dylib-repo-downloads:
	@$(CLANG) $(shell python3-config --includes --cflags --ldflags) \
				-ggdb -O0 -Wall -fPIC -shared \
				-I./lib/include \
		-o lib/librepodown.so src/repo-downloads/repodownloads.c
	@echo "A biblioteca dinâmica 'repodownload' compilada em 'lib'."

test-repo-downloads:
	$(CLANG) -I./repo-downloads/ -I./lib/include \
			$(shell python-config --includes) \
			src/repo-downloads/unitarios.c \
			-o bin/tests/ut-repodownloads \
			-L./lib -lrepodown -lcaminhobase \
			-L $(shell python-config --ldflags) -lpython3.13
#=== === === === === === === === === === === === === === === ==== == === ===
# Depedendo da plataforma, é preciso alterar tal caminho. Nas quatro máquinas
# que uso para testar e usar tal programa, o meio do caminho muda quase
# que completamente. Portanto, mude antes de compilar:
LD_LIBRARY = "$$PWD/lib"

debug: caminho-base-debug dylib-repo-downloads
	@$(CLANG) -I$(LOCAL_UTILS_HEADERS) -g3 -O0 -Wall -pedantic \
		-c -o build/variaveis_de_ambiente-debug.o src/variaveis_de_ambiente.c
	@echo "Compilado objeto 'variaveis_de_ambiente-debug'."
	@$(CLANG) -I$(LOCAL_UTILS_HEADERS) -g3 -O0 -Wall -pedantic -D__debug__ \
		-c -o build/filtro-debug.o src/filtro.c
	@echo "Compilado objeto 'filtro-debug'."
	@$(CLANG) -I$(LOCAL_UTILS_HEADERS) -g3 -O0 -Wall -pedantic -D__debug__ \
		-c -o build/menu-debug.o src/menu.c
	@echo "Compilado objeto 'menu-debug'."
	@$(CLANG) -I$(LOCAL_UTILS_HEADERS) -g3 -O0 -Wall -pedantic -D__debug__ \
		-c -o build/classificacao-debug.o src/classificacao.c -Wno-pedantic
	@echo "Compilado objeto 'classificação-debug'."
	@$(CLANG) -I$(LOCAL_UTILS_HEADERS) -D__debug__ -g3 -O0 -Wall -pedantic \
		-c -o build/linque-debug.o src/linque.c
	@echo "Compilado objeto 'linque-debug'."
	@$(CLANG) -I$(LOCAL_UTILS_HEADERS) -g3 -O0 -D__unit_tests__ -D__debug__ \
				 $(shell python-config --includes) \
		-Wall -pedantic -Wno-unused-function -Wno-main \
		-c -o ./build/main-debug.o ./src/main.c
	@echo "Compilado objeto do 'main-debug'."
	@ln -fs $(PWD)/src/repo-downloads/repodownloads.h ./lib/include
	@echo "Copia cabecaçalho 'repodownloads.h' para o 'include' em 'lib'."
	@$(CLANG) -I$(LOCAL_UTILS_HEADERS) \
				$(shell python-config --includes) \
				 -O0 -g3 -D__debug__ -Wall \
		-c -o build/funcionalidades-debug.o src/funcionalidades.c
	@echo "Compilado objeto do 'funcionalidades-debug'."
	@$(CLANG) -I$(LOCAL_UTILS_HEADERS) $(shell python-config --includes) \
				 -D__debug__ \
		-o ./bin/$(NOME)-debug \
			build/main-debug.o build/classificacao-debug.o \
			build/variaveis_de_ambiente-debug.o build/filtro-debug.o \
			build/menu-debug.o build/linque-debug.o \
			build/funcionalidades-debug.o \
		-L$(LOCAL_UTILS_BINS) \
			-lcolecoes -lcomputa -lvisualiza -lteste -lm \
		-L./build -lcaminhobase \
		$(shell python-config --includes --ldflags --embed) \
		-L./lib -lrepodown -Wl,-rpath,$(LD_LIBRARY)
	@echo "Lincando ambos objetos, também verifica algum 'bad coding'."

obj-funcionalidades:
	@$(CLANG) -I$(LOCAL_UTILS_HEADERS) -O3 -Oz -Wall -pedantic -Wextra \
		$(shell python-config --includes --cflags --embed) \
		-c -o build/funcionalidades.o src/funcionalidades.c
	@echo "Objeto de 'funcionalidades' gerado."

release: pacotes-externos-release cmd-frequencia-release caminho-base \
			obj-linque obj-menu obj-funcionalidades
	@$(CC) -I$(LOCAL_UTILS_HEADERS) -O3 -Wall -pedantic -Wextra \
		-c -o build/variaveis_de_ambiente.o src/variaveis_de_ambiente.c
	@echo "Compilado objeto 'variaveis_de_ambiente'."
	@$(CC) -I$(LOCAL_UTILS_HEADERS) -O3 -Wall -Wextra -pedantic -D__release__ \
		-Wno-unused-function -Wno-main \
		-c -o ./build/main.o ./src/main.c
	@echo "Compilado objeto do 'main'."
	@$(CC) -I./lib/include -O3 -Oz -Wall -pedantic -Wextra \
		-c -o build/classificacao.o src/classificacao.c
	@echo "Compilado objeto do 'classificacao'."
	@$(CC) -I$(LOCAL_UTILS_HEADERS) -O3 -Oz -Wall -pedantic -Wextra \
		-c -o build/filtro.o src/filtro.c
	@echo "Compilado objeto do 'filtro'."
	@$(CC) -I$(LOCAL_UTILS_HEADERS) -O3 -Oz -Wall -pedantic -Wextra \
		-c -o build/linque.o src/linque.c
	@echo "Compilado objeto do 'linque'."
	@$(CC) -I$(LOCAL_UTILS_HEADERS) -D__release__ \
			$(shell python-config --includes --cflags --ldflags --embed) \
		-o./bin/$(NOME)-release \
			build/main.o build/variaveis_de_ambiente.o \
			build/menu.o build/classificacao.o build/filtro.o \
			build/linque.o build/funcionalidades.o \
		-L$(LOCAL_UTILS_BINS) -lcolecoes -lvisualiza -lcomputa -lbasico \
									 -lcaminhobase -lm -lrepodown \
		-Wl,-rpath,$(LD_LIBRARY)
	@echo "Lincando ambos objetos, então, compilando binário."
	@echo "Todo o programa foi compilado com sucesso."
