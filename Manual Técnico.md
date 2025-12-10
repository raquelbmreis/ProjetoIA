# Manual Técnico 

**Unidade Curricular:** Inteligência Artificial    
**Aluno(s):** Rúben Barbeiro [202100668], Raquel Beatriz [202100665], Benildo Pedro [202300053]   
**Ano letivo:** 2025/2026    
**Docentes:** Joaquim Filipe, Filipe Mariano 

## 1. Introdução

- Objetivo geral do projeto.  
- Enquadramento na Unidade Curricular de Inteligência Artificial.  
- Descrição muito breve do jogo Solitário (tabuleiro, objetivo, tipo de movimentos).  

## 2. Formulação do problema em IA

### 2.1 Representação do tabuleiro

- Descrição do tabuleiro 7x7 em forma de cruz.  
- Representação em Lisp como lista de listas.  
- Significado dos valores usados (nil = posição inválida, 0 = casa vazia, 1 = casa com peça).  
- Exemplo do estado inicial usado no projeto.  

### 2.2 Estado inicial e estados finais

- Definição do estado inicial (posição da casa vazia e peças).  
- Condição de estado final (apenas um pino no tabuleiro, eventual posição desejada).  

### 2.3 Operadores (movimentos)

- Estrutura geral de um movimento: `(tipo-movimento linha coluna)`.  
- Descrição dos tipos de movimento:  
  - `cd` – Captura Direita.  
  - `ce` – Captura Esquerda.  
  - `cc` – Captura Cima.  
  - `cb` – Captura Baixo.  
- Condições de aplicabilidade de um operador (origem, intermediário, destino).  
- Efeito de cada operador sobre o tabuleiro (estado sucessor).  

### 2.4 Sucessores, custo e teste de objetivo

- Definição da função que gera todos os movimentos válidos a partir de um estado.  
- Definição da função de teste de objetivo (verificação de “resta um”).  
- Indicação do custo de cada movimento (por exemplo, custo uniforme = 1).  

## 3. Arquitetura do programa em Lisp

### 3.1 Organização dos ficheiros

- `procura.lisp`  
  - Implementação dos algoritmos de procura (BFS, DFS, A*, e eventuais algoritmos extra).  
- `puzzle.lisp`  
  - Representação do tabuleiro.  
  - Implementação dos operadores.  
  - Funções de geração de sucessores e teste de objetivo.  
  - Implementação das heurísticas.  
- `projeto.lisp`  
  - Interface com o utilizador.  
  - Leitura do ficheiro `problemas.dat`.  
  - Escrita de ficheiros com resultados e estatísticas.  

### 3.2 Principais estruturas de dados

- Estrutura escolhida para representar estados (listas, arrays, etc.).  
- Estrutura dos nós de procura (estado, pai, ação, custo, profundidade, valor heurístico, etc.).  
- Estruturas usadas para fronteira/abertos/fechados em cada algoritmo.  

### 3.3 Fluxo geral de execução

- Descrição textual (ou diagrama simples) do fluxo:  
  - Escolha do problema.  
  - Escolha do algoritmo e parâmetros.  
  - Execução da procura.  
  - Apresentação da solução e estatísticas.  

## 4. Métodos de procura implementados

### 4.1 Procura em Largura Primeiro (BFS)

- Descrição do algoritmo.  
- Estrutura de dados usada para a fronteira (fila).  
- Propriedades relevantes (completude, optimalidade, custo em tempo e memória).  

### 4.2 Procura em Profundidade Primeiro (DFS)

- Descrição do algoritmo.  
- Estrutura de dados usada para a fronteira (pilha).  
- Vantagens e desvantagens no contexto do Solitário.  

### 4.3 Algoritmo A*

- Descrição geral do A* (g, h, f = g + h).  
- Estrutura de dados usada para a fronteira (prioridade ordenada por f).  
- Condições para garantir solução ótima (heurística admissível, etc.).  

### 4.4 Outros algoritmos (se implementados)

- SMA*, IDA*, RBFS (um subsubtítulo por algoritmo).  
- Breve descrição de cada um e diferenças face ao A* “normal”.  

## 5. Heurísticas

### 5.1 Heurística fornecida

- Definição formal da heurística base.  
- Interpretação intuitiva (o que a heurística está a tentar medir).  
- Comentário sobre admissibilidade ou não, se relevante.  

### 5.2 Heurística desenvolvida pelo grupo

- Definição formal da nova heurística.  
- Justificação do desenho da heurística (conhecimento específico do puzzle).  
- Expectativas quanto ao seu impacto no desempenho (melhorar tempo, nós gerados, etc.).  

## 6. Experiências e resultados

### 6.1 Configuração dos problemas

- Descrição do ficheiro `problemas.dat`.  
- Lista dos problemas usados (A–F e G, se aplicável) e breve descrição de cada um.  

### 6.2 Métricas recolhidas

- Definição das métricas:  
  - Fator de ramificação médio.  
  - Número de nós gerados.  
  - Número de nós expandidos.  
  - Penetrância.  
  - Tempo de execução.  

### 6.3 Resultados experimentais

- Tabelas com resultados por problema, por algoritmo e por heurística, por exemplo:

  - Uma tabela por problema **ou** uma tabela agregada, como:

    | Problema | Algoritmo | Heurística | Nós gerados | Nós expandidos | Fator ramificação | Penetrância | Tempo (s) |
    |----------|-----------|-----------|------------|----------------|-------------------|-------------|-----------|
    | A        | BFS       | –         | ...        | ...            | ...               | ...         | ...       |
    | A        | DFS       | –         | ...        | ...            | ...               | ...         | ...       |
    | A        | A*        | h1        | ...        | ...            | ...               | ...         | ...       |
    | A        | A*        | h2        | ...        | ...            | ...               | ...         | ...       |

- Indicação de como os dados foram gerados automaticamente pelo programa.  

## 7. Análise comparativa e crítica

### 7.1 Comparação entre algoritmos

- Comparação do comportamento de BFS, DFS, A* (e outros, se houver) com base nas métricas.  
- Situações em que cada algoritmo se destacou (melhor tempo, menor memória, melhor profundidade, etc.).  

### 7.2 Impacto das heurísticas

- Comparação entre heurística base e heurística desenvolvida.  
- Indicação de em que problemas a nova heurística melhorou o desempenho.  
- Discussão de eventuais limitações da heurística.  

### 7.3 Limitações do projeto

- Limitações técnicas (tempo de execução, memória, profundidade máxima, etc.).  
- Limitações na implementação (escolhas de representação, otimizações não realizadas, etc.).  

## 8. Requisitos não implementados

- Lista dos pontos do enunciado que não foram cumpridos, por exemplo:  
  - Algoritmos de procura não implementados (se algum ficou em falta).  
  - Métricas que não foram calculadas.  
  - Problemas do ficheiro `problemas.dat` que não foram resolvidos.  
  - Outras funcionalidades pedidas mas não incluídas.  

## 9. Conclusões

- Síntese das principais aprendizagens sobre o uso de algoritmos de procura no Solitário.  
- Comentários sobre possíveis melhorias futuras (novas heurísticas, otimizações, interface, etc.).  

