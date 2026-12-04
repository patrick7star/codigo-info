/* Ao invés de executar o script via shell commands, iremos criar uma itnerface
 * FFI do Python ao C. Aqui, vamos trazer todas as funções relevantes do script
 * que realiza todo o trabalho.
 */
#include "repodownloads.h"
#include <Python.h>
// Biblioteca do C:
#include <string.h>

typedef struct { char* nome; char* url; } Tupla;
typedef struct { Tupla* itens; int total; } MapaNomeEUrl;

static char*        proprietario_do_repositorio               (void);
static MapaNomeEUrl mapea_nome_e_url_nos_repositorios         (void);
static void         free_mapa_nome_e_url                      (MapaNomeEUrl);
static char*        realiza_download_do_html_com_repositorios (void);
static char*        copia_string                              (const char*);
static char*        realiza_download_no_atual_diretorio      (char*);


void baixa_repositorio(char* repo)
{
   MapaNomeEUrl dict = mapea_nome_e_url_nos_repositorios();
   char* chave = NULL, *valor = NULL;
   int m = 0xabcdef;

   // Verifica se o nome cedido existe no atual repositório.
   for (m = 0; m < dict.total; m++)
   {
      chave = dict.itens[m].nome;
      valor = dict.itens[m].url;

      if (strcmp(repo, chave) == 0)
         break;
   }

   printf("Você escolheu: '%s'\n", chave);
   realiza_download_no_atual_diretorio(valor);
   free_mapa_nome_e_url(dict);
}

void listagem_do_repositorio(void)
{
   char* owner = proprietario_do_repositorio();
   const char* ESPACO = "\t\b\b\b\b";
   int n = 0xabcdef;
   MapaNomeEUrl dict = mapea_nome_e_url_nos_repositorios();

   printf("\nTodos repositórios disponíveis em %s:\n\n", owner);

   for (n = 0; n < dict.total; n++)
      printf("%s- %s\n", ESPACO, dict.itens[n].nome);

   putchar('\n');
   free_mapa_nome_e_url(dict);
}


static char* realiza_download_no_atual_diretorio(char* url)
{
   PyObject* funcao, *result, *modulo, *args, *stringcast;
   const char* FUNCAO_NOME = "realiza_download_no_atual_diretorio";
   char* output = NULL;

   PyRun_SimpleString(
      "import sys\n"
      "sys.path.append('./repo-downloads')\n"
         );

   modulo = PyImport_ImportModule("main");
   funcao = PyObject_GetAttrString(modulo, FUNCAO_NOME);
   args   = Py_BuildValue("(s)", url);
   result = PyObject_CallObject(funcao, args);

   if (!result) PyErr_Print();

   stringcast = PyObject_Str(result);
   output = copia_string(PyUnicode_AsUTF8(stringcast));
   Py_DECREF(result);
   Py_DECREF(args);
   Py_DECREF(funcao);
   Py_DECREF(modulo);
   return output;
}

static char* realiza_download_do_html_com_repositorios(void)
{
   PyObject* funcao, *result, *modulo, *args, *stringcast;
   const char* FUNCAO_NOME = "realiza_download_do_html_com_repositorios";
   char* output = NULL;

   PyRun_SimpleString(
      "import sys\n"
      "sys.path.append('./repo-downloads')\n"
         );

   modulo = PyImport_ImportModule("main");
   funcao = PyObject_GetAttrString(modulo, FUNCAO_NOME);
   args   = Py_BuildValue("()");
   result = PyObject_CallObject(funcao, args);

   if (!result) PyErr_Print();

   stringcast = PyObject_Str(result);
   output = copia_string(PyUnicode_AsUTF8(stringcast));
   Py_DECREF(result);
   Py_DECREF(args);
   Py_DECREF(funcao);
   Py_DECREF(modulo);
   return output;
}

static void free_mapa_nome_e_url(MapaNomeEUrl input)
{
   int n = 0xabc;

   for (n = 0; n < input.total; n++)
   {
      free(input.itens[n].nome);
      free(input.itens[n].url);
   }
}


static char* copia_string(const char* input)
{
   int comprimento = strlen(input);
   int size = (comprimento + 3) * sizeof(char);
   char* output = malloc(size);   

   strcpy(output, input);
   return output;
}

static MapaNomeEUrl mapea_nome_e_url_nos_repositorios(void)
{
   PyObject* funcao, *result, *modulo, *args, *chave, *valor;
   const char* FUNCAO_NOME = "mapea_nome_e_url_nos_repositorios";
   const int size = sizeof(Tupla);
   MapaNomeEUrl output;
   Py_ssize_t quantia, pos = 0, i = 0;

   PyRun_SimpleString("import sys\n""sys.path.append('./repo-downloads')\n");

   modulo = PyImport_ImportModule("main");
   funcao = PyObject_GetAttrString(modulo, FUNCAO_NOME);
   args   = Py_BuildValue("()");
   result = PyObject_CallObject(funcao, args);

   if (!result) PyErr_Print();

   quantia = PyDict_Size(result);
   output.itens = malloc(quantia * size);
   output.total = quantia;

   while (PyDict_Next(result, &pos, &chave, &valor))
   {
      output.itens[i].nome = copia_string(PyUnicode_AsUTF8(chave));
      output.itens[i].url = copia_string(PyUnicode_AsUTF8(valor));
      i++;
   }

   Py_DECREF(valor);
   Py_DECREF(result);
   Py_DECREF(args);
   Py_DECREF(funcao);
   Py_DECREF(modulo);
   return output;
   
}

static char* proprietario_do_repositorio(void)
{
   const char* REPO = realiza_download_do_html_com_repositorios();
   PyObject* funcao, *result, *modulo, *args;
   const char* FUNCAO = "proprietario_do_repositorio";
   char* output = NULL;

   PyRun_SimpleString(
      "import sys\n"
      "sys.path.append('./repo-downloads')\n"
         );

   modulo = PyImport_ImportModule("main");
   funcao = PyObject_GetAttrString(modulo, FUNCAO);
   args   = Py_BuildValue("(s)", REPO);
   result = PyObject_CallObject(funcao, args);

   if (!result) PyErr_Print();

   // Obtendo Path retoranda pela função, então converte ela para string.
   output = copia_string(PyUnicode_AsUTF8(result));
   Py_DECREF(result);
   Py_DECREF(args);
   Py_DECREF(funcao);
   Py_DECREF(modulo);
   return output;
}


