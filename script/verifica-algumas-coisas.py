"""
   Puxando tal projeto por um computador sem nenhuma condição inicial de
 execução. Então realiza várias verificações para ver se é possível compilar
 tal programa.
   O script faz uma verificação, e só confirma tudo se não houve nenhum erro
 durante o processo.
"""

from pathlib import (Path)
from os import (getenv)

def verifica_variaveis_de_ambientes() -> None:
   VARIAVEIS_DE_AMBIENTE = ["LINQUES", "CODES", "CONFIG"]
   output = []

   def caminho_existe(item) -> bool:
      if getenv(item) is not None:
         if Path(getenv(item)).exists():
            return True
      return False

   for var in VARIAVEIS_DE_AMBIENTE:
      output.append((var, caminho_existe(var)))
   lista_checagem(output)

def verifica_compiladores_necessarios() -> None:
   COMPLEMENTO = ".rustup/toolchains/stable-x86_64-unknown-linux-gnu/bin"
   BASE = getenv("HOME")
   RUST_CAMINHO = Path(BASE).joinpath(COMPLEMENTO).joinpath("rustc")
   CAMINHOS_DOS_COMPILADORES = [
      "/usr/bin/gcc",
      "/usr/bin/clang++",
      RUST_CAMINHO,
      "/usr/bin/git",
      "/usr/bin/g++",
      "/usr/bin/curl",
      "/usr/bin/clang",
   ]
   EXISTENCIA = lambda path: path.exists()
   output = []

   for compilador in CAMINHOS_DOS_COMPILADORES:
      caminho = Path(compilador)
      nome = caminho.name

      output.append((str(nome), EXISTENCIA(caminho)))

   lista_checagem(output)

def verifica_alguns_arquivos() -> None:
   BASE = Path(getenv("HOME"))
   DIR_PROJETO = Path(getenv("CODES")).joinpath("c-language/codigo-info")
   CAMINHOS_DOS_COMPILADORES = [
      BASE.joinpath(".bashrc"),
      BASE.joinpath(".bash_history"),
      BASE.joinpath(".bash_profile"),
      DIR_PROJETO.joinpath("data/git-repositories.html"),
      DIR_PROJETO.joinpath("data/ordem-de.dat"),
      DIR_PROJETO.joinpath("data/banco.dat"),
   ]
   output = []

   for caminho in CAMINHOS_DOS_COMPILADORES:
      nome = caminho.name
      existencia = caminho.exists()

      output.append((str(nome),existencia))

   lista_checagem(output)

def lista_checagem(Input: list[tuple[str, bool]]) -> None:
   assert isinstance(Input, list)
   assert all(map(lambda item: isinstance(item, tuple), Input))

   CERTO = "\033[92m\u2714\033[0m"
   ERRADO = "\033[91m\u2718\033[0m"
   SIMBOLO = lambda logico: CERTO if logico else ERRADO

   for (nome, resultado) in Input:
      print("\t\b\b\b- {:.<41} {}".format(nome, SIMBOLO(resultado)))

if __name__ == "__main__":
   print(
      "\nA seguinte validação de variáveis de ambientes, arquivos" +
      " e executaveis:\n"
      )

   verifica_variaveis_de_ambientes()
   verifica_compiladores_necessarios()
   verifica_alguns_arquivos()

   print("")
