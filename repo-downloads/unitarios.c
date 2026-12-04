/* Um teste básico das funções que foram portadas do Python aqui. Não será 
 * condicionada a testes unitários específicos, ao menos não agora.
 */
#include <Python.h>
#include <stdlib.h>
#include "repodownloads.h"


int main(int total, char* argumentos[]) 
{
   char* AMOSTRA = "Pacotes";

   Py_Initialize();

   listagem_do_repositorio();
   baixa_repositorio(AMOSTRA);

   Py_Finalize();
   return EXIT_SUCCESS;
}
