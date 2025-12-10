# Manual de Utilizador 

**Unidade Curricular:** Inteligência Artificial    
**Aluno(s):** Rúben Barbeiro [202100668], Raquel Beatriz [202100665], Benildo Pedro [202300053]   
**Ano letivo:** 2025/2026    
**Docentes:** Joaquim Filipe, Filipe Mariano 

## 1. Introdução

Este manual descreve como utilizar o programa desenvolvido para resolver o puzzle Solitário (Resta Um) recorrendo a algoritmos de procura.  
Aqui são apresentados os objetivos do programa, o seu funcionamento geral e instruções passo a passo para o utilizador.

## 2. Objetivos do programa

- Permitir ao utilizador escolher um tabuleiro de Solitário pré-definido e resolver automaticamente o puzzle.  
- Disponibilizar vários algoritmos de procura (por exemplo, BFS, DFS, A*) para comparação de resultados.  
- Apresentar a solução do puzzle e estatísticas básicas sobre a execução.

## 3. Requisitos para executar o programa

- Interpretador/ambiente Lisp instalado (indicar o que foi usado: por exemplo, SBCL, CLISP, etc.).  
- Ficheiros do projeto na mesma pasta:
  - `projeto.lisp`
  - `puzzle.lisp`
  - `procura.lisp`
  - `problemas.dat`  
- Sistema operativo suportado (por exemplo: Windows / Linux / macOS).

## 4. Instalação e preparação

1. Coloque todos os ficheiros do projeto na mesma diretoria.  
2. Abra o interpretador Lisp ou o ambiente de desenvolvimento que utiliza.  
3. Carregue o ficheiro principal:
   - Exemplo (ajustar ao ambiente):  
     - No terminal: executar o interpretador Lisp na pasta do projeto e carregar `(load "projeto.lisp")`.  
4. Verifique se não ocorre nenhuma mensagem de erro ao carregar os ficheiros.

## 5. Funcionamento geral do programa

De forma geral, o programa segue estes passos:  
- Pergunta ao utilizador qual o problema (tabuleiro) pretende resolver.  
- Pergunta qual o algoritmo de procura e, se aplicável, qual a heurística a usar.  
- Executa a procura e encontra uma solução (se existir).  
- Mostra a solução ao utilizador e guarda resultados/estatísticas num ficheiro.

## 6. Como utilizar o programa

### 6.1 Iniciar o programa

1. Inicie o interpretador Lisp.  
2. Carregue o ficheiro principal do projeto (`projeto.lisp`).  
3. Chame a função de arranque do programa (por exemplo, `main` ou o nome definido pelo grupo).

### 6.2 Escolher um problema (tabuleiro)

1. O programa apresentará uma lista de problemas numerados (correspondentes às entradas do ficheiro `problemas.dat`).  
2. Introduza o número do problema que pretende resolver (por exemplo, `1` para o Problema A).  
3. Confirme a seleção se o programa solicitar.

### 6.3 Escolher o algoritmo de procura

1. O programa deverá mostrar as opções de algoritmos disponíveis, por exemplo:
   - 1 – Procura em Largura Primeiro (BFS)  
   - 2 – Procura em Profundidade Primeiro (DFS)  
   - 3 – A*  
   - (outros, se existirem)  
2. Introduza o número correspondente ao algoritmo desejado.  

### 6.4 Escolher a heurística (se aplicável)

1. Se o algoritmo selecionado for informado (como A*), o programa deverá perguntar qual heurística usar, por exemplo:
   - 1 – Heurística base  
   - 2 – Heurística desenvolvida pelo grupo  
2. Introduza o número da heurística pretendida.  

### 6.5 Visualizar a solução

Após a execução:  
- O programa deve apresentar a sequência de jogadas ou de estados que resolvem o puzzle.  
- Poderá ser mostrada:
  - A lista de movimentos (por exemplo, `(cd 4 2)`, `(cc 6 4)`, etc.).  
  - O tabuleiro antes e depois de cada jogada, ou apenas o tabuleiro inicial e final.  
- Serão também apresentadas estatísticas de desempenho (por exemplo, número de nós gerados, tempo de execução).

## 7. Ficheiros usados pelo programa

### 7.1 problemas.dat

- Contém os tabuleiros (problemas) disponíveis para o utilizador.  
- Cada problema é representado por uma lista, de acordo com a codificação usada no projeto.  
- O utilizador apenas interage com este ficheiro indiretamente, através da seleção do número do problema.  

### 7.2 Ficheiro(s) de resultados

- O programa pode gerar um ficheiro com os resultados das execuções (por exemplo, `resultados.dat` ou outro nome definido).  
- Este ficheiro inclui:
  - Problema resolvido.  
  - Algoritmo e heurística usados.  
  - Estatísticas de desempenho.  
  - Informação que poderá ser usada para o Manual Técnico.

## 8. Exemplos de utilização

### 8.1 Exemplo 1 – Resolver o Problema A com BFS

1. Carregar `projeto.lisp`.  
2. Executar a função principal.  
3. Escolher o problema “1” (Problema A).  
4. Escolher o algoritmo “1” (BFS).  
5. Aguardar pela execução e observar:
   - Mensagens de progresso (se existirem).  
   - Solução apresentada.  
   - Estatísticas mostradas no ecrã ou guardadas em ficheiro.

### 8.2 Exemplo 2 – Resolver o Problema B com A* e heurística 2

1. Carregar `projeto.lisp`.  
2. Executar a função principal.  
3. Escolher o problema “2” (Problema B).  
4. Escolher o algoritmo “3” (A*).  
5. Quando questionado, escolher a heurística “2”.  
6. Ver a solução, bem como o tempo de execução e as estatísticas associadas.

## 9. Mensagens de erro e problemas frequentes

- **Erro ao carregar ficheiros Lisp**  
  - Verifique se todos os ficheiros estão na mesma pasta e se os nomes estão corretos.  

- **Problema não encontrado**  
  - Certifique-se de que o número introduzido corresponde a um problema existente em `problemas.dat`.  

- **Programa não encontra solução**  
  - Pode indicar limitações do algoritmo ou profundidade máxima atingida.  
  - Tente outro algoritmo ou verifique se o tabuleiro tem solução conhecida.

## 10. Limitações do programa (do ponto de vista do utilizador)

- O tempo de execução pode ser longo para alguns problemas ou algoritmos.  
- O consumo de memória pode ser elevado para certos métodos de procura.  
- O programa pode não apresentar animações gráficas, funcionando apenas em modo texto.  
- Apenas os problemas presentes em `problemas.dat` podem ser selecionados diretamente (a menos que o utilizador edite o ficheiro manualmente).
