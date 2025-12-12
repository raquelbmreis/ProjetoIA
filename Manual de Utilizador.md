# Manual de Utilizador - Projeto Solitário  
**Inteligência Artificial 2025/2026**    
**Autores:** Rúben Barbeiro [202100668], Raquel Beatriz [202100665], Benildo Pedro [202300053]  
**Grupo:** 37  
**Docentes:** Prof. Joaquim Filipe, Eng. Filipe Mariano  

---

## Índice
- [Introdução](#introdução)
- [Requisitos do Sistema](#requisitos-do-sistema)
- [Instalação](#instalação)
- [Como Usar o Programa](#como-usar-o-programa)
- [Descrição das Funcionalidades](#descrição-das-funcionalidades)
- [Exemplos de Utilização](#exemplos-de-utilização)
- [Interpretação dos Resultados](#interpretação-dos-resultados)
- [Resolução de Problemas](#resolução-de-problemas)
- [Limitações](#limitações)
- [Dicas e Truques](#dicas-e-truques)
- [Glossário](#glossário)
- [Contacto e Suporte](#contacto-e-suporte)

---

## Introdução

Bem-vindo ao **Solitário Solver**, um programa desenvolvido em **Common Lisp** para resolver automaticamente o puzzle do Solitário utilizando algoritmos de Inteligência Artificial.

### O que é o Solitário?
O Solitário é um puzzle de tabuleiro jogado individualmente. O tabuleiro tem forma de cruz com **33 posições**, inicialmente preenchidas com pinos, exceto a posição central que começa vazia.

**Objetivo:** Eliminar todos os pinos até restar apenas um no tabuleiro.

**Como jogar:**
1. Um pino pode saltar sobre outro pino adjacente (horizontal ou verticalmente).  
2. O pino saltado é removido do tabuleiro.  
3. O pino que saltou move-se para a casa vazia imediatamente após.  

### O que faz este programa?
Este programa resolve automaticamente o puzzle utilizando três algoritmos:
- **BFS** — Breadth-First Search (Procura em Largura)  
- **DFS** — Depth-First Search (Procura em Profundidade)  
- **A\*** — Procura informada com heurística  
- **IDA** — Procura informada com memória eficiente

Para cada solução o programa fornece:
- Sequência de movimentos  
- Estatísticas de desempenho  
- Visualização do tabuleiro em cada passo  

---

## Requisitos do Sistema

### Software Necessário

**Sistema Operativo Compatível:**  
- Windows 10/11  
- macOS 10.15+  
- Linux (qualquer distribuição moderna)

**Interpretador Common Lisp:**  

✅ **LispWorks**: Testado e **garantidamente compatível** com o programa
ℹ️ Outros: Funcionalmente compatíveis, mas **não testados** neste projeto


### Hardware Mínimo
- **Processador:** 1 GHz ou superior  
- **RAM:** 512 MB (recomendado: 2 GB)  
- **Espaço em Disco:** 50 MB para Lisp + 5 MB para o programa  
- **Resolução:** 800x600 ou superior  

---

## Instalação

### Passo 1: Instalar Common Lisp

#### Windows (SBCL)
1. Aceda a [http://www.sbcl.org/platform-table.html](http://www.sbcl.org/platform-table.html)
2. Descarregue o instalador (.msi)
3. Siga as instruções



---

### Passo 2: Descarregar o Programa
1. Descarregue o arquivo ZIP do projeto.  
2. Extraia os ficheiros numa pasta (ex: `C:\SolitarioSolver` ou `~/SolitarioSolver`).  
3. Certifique-se de que os seguintes ficheiros estão presentes:     
projeto.lisp    
puzzle.lisp 
procura.lisp    
Manual de Utilizador.md



---

## Como Usar o Programa

### Método 1: Linha de Comandos

cd C:\SolitarioSolver # Windows     
cd ~/SolitarioSolver # macOS/Linux  
sbcl

Para correr o jogo no seu computador, é necessário fazer load dos ficheiros na mesma diretoria onde estão guardados.    

Dentro do interpretador:

(load "projeto.lisp")       
(load "puzzle.lisp")    
(load "procura.lisp")

(main)

### Método 2: Ficheiro de Inicialização

Caso os ficheiros estejam noutro diretório, deve indicar o caminho completo, por exemplo:

(load "c:/home/utilizador/solitario/projeto.lisp")    
(load "c:/home/utilizador/solitario/puzzle.lisp")     
(load "c:/home/utilizador/solitario/procura.lisp")

(main)




---

### Menu Principal

===== Menu do Solitário =====   
1 - Ver tabuleiro de um problema    
2 - Resolver com BFS    
3 - Resolver com DFS    
4 - Resolver com A*     
5 - Resolver com IDA    
6 - Sair  
Escolha uma opção:



---

## Descrição das Funcionalidades

### 1. Ver Tabuleiro
Permite visualizar o estado inicial de qualquer problema.

### 2. Resolver com BFS
Exploração em largura, garante solução ótima, mas alta utilização de memória.

### 3. Resolver com DFS
Explora profundamente cada ramo, rápido e leve mas não garante solução ótima.

### 4. Resolver com A\*
Combina eficiência e qualidade da solução com heurísticas informadas.  

| Heurística | Velocidade | Qualidade | Recomendação |
|-------------|-------------|------------|---------------|
| Base (mobilidade) | Média | Boa | Problemas médios |
| Nova (nº de pinos) | **Alta** | **Ótima** | **Todos os problemas** |

### 5. Resolver com IDA 
combina as vantagens do A* com a eficiência da busca em profundidade limitada.


### 6. Sair
Encerra o programa e guarda resultados em `resultados.txt`.

---

## Exemplos de Utilização

### Exemplo 1: Visualizar Problema
Escolha uma opção: 1    
Escolha um problema (1 - 6): 1


### Exemplo 2: Resolver com BFS
Escolha uma opção: 2    
Escolha um problema (1 - 6): 1  
Executando BFS...


### Exemplo 3: Resolver com A*
Escolha uma opção: 4    
Escolha heurística: 2   
Executando A* (heurística nova)...

---

## Interpretação dos Resultados

Resultados guardados em:
- Windows: `C:\Users\[User]\Desktop\resultados.txt`
- macOS/Linux: `~/Desktop/resultados.txt`

### Estrutura do Resultado
========================================    
Problema: Problema B    
Algoritmo: A* (heurística 2)    
Solução encontrada: SIM     
Profundidade: 3     
Nós gerados: 85     
Nós expandidos: 34  
Tempo: 0.012s



**Métricas:**  
- **Profundidade:** nº de movimentos  
- **Nós gerados:** total de estados criados  
- **Penetrância:** profundidade / nós_gerados  
- **Tempo:** duração total da execução  

---

## Resolução de Problemas

| Problema | Causa | Solução |
|-----------|--------|----------|
| Nenhuma solução | Profundidade insuficiente (DFS) | Aumentar limite ou usar A* |
| Programa lento | BFS em problema grande | Usar A* com heurística nova |
| Erro de ficheiro | Ficheiros não na mesma pasta | Verificar caminhos |
| Resultados ausentes | Permissões de escrita | Verificar pasta Desktop |
| Memória insuficiente | BFS com muitos nós | Usar A* ou DFS |
| Caracteres estranhos | Falta de UTF-8 | `chcp 65001` no Windows |

---

## Limitações

### Técnicas
- Interface apenas em texto.  
- Sem animação de movimentos.  
- BFS e DFS lentos em problemas grandes.  
- Não há editor gráfico de tabuleiros.  
- Não guarda progresso entre execuções.

### Usabilidade
- Sem opção de *undo*.  
- Sem ajuda interativa.  
- Sem histórico de execuções.  
- Entradas inválidas podem gerar erro.

---

## Dicas e Truques

- **Use sempre A\*** com **heurística nova**.  
- **Comece pelo Problema A** para testar.  
- **Compare algoritmos** resolvendo o mesmo problema.  
- Verifique as métricas em `resultados.txt`.

---

## Glossário

| Termo | Definição |
|-------|------------|
| **BFS** | Procura em largura, garante solução mínima. |
| **DFS** | Procura em profundidade, menos memória. |
| **A\*** | Procura informada com heurísticas. |
| **IDA\*** | Procura informada com memória eficiente.|
| **Heurística** | Estimativa da proximidade à solução. |
| **Estado** | Configuração atual do tabuleiro. |
| **Nó** | Representação de um estado na árvore de procura. |
| **Movimento** | Transição entre dois estados válidos. |
| **Penetrância** | Eficiência da procura (profundidade/nós). |

---

## Contacto e Suporte

1. Consulte este manual.  
2. Reveja erros comuns.  
3. Contacte os autores da disciplina.  


---