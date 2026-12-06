/* Um teste básico das funções que foram portadas do Python aqui. Não será 
 * condicionada a testes unitários específicos, ao menos não agora.
 */
#include <Python.h>
#include <stdlib.h>
#include "repodownloads.h"


int main(int total, char* argumentos[]) 
{
   const char* AMOSTRAS[] = {
      "Pacotes", "Lampada Simples", "Rust Utilitarios",
      "Utilitarios em C"
      };
   char* atual = NULL;
   int count = 0x00000000;

   Py_Initialize();

   listagem_do_repositorio();
   atual = (char*)*AMOSTRAS;

   while (*atual) {
      baixa_repositorio(atual);
      atual++;
   }

   Py_Finalize();
   return EXIT_SUCCESS;
}
