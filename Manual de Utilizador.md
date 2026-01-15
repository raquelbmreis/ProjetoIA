# Manual de Utilizador - Projeto Solitário 2
**Inteligência Artificial 2025/2026**    
**Autores:** Rúben Barbeiro [202100668], Raquel Beatriz [202100665], Benildo Pedro [202300053]  
**Grupo:** 37  
**Docentes:** Prof. Joaquim Filipe, Eng. Filipe Mariano  

---

## 1. Introdução

### 1.1 Objetivos do Programa

O **Solitário 2** é um jogo de tabuleiro para dois jogadores implementado em Common Lisp que utiliza técnicas de Inteligência Artificial (Negamax com cortes Alfa-Beta) para permitir que o computador jogue de forma inteligente contra um humano ou contra outro computador.

**Objetivos principais:**
- Implementar um jogo de tabuleiro funcional com regras completas
- Demonstrar técnicas de IA para jogos adversariais
- Permitir interação humano-computador em tempo real
- Gerar estatísticas detalhadas sobre o desempenho do algoritmo

### 1.2 Descrição Geral

O programa oferece dois modos de jogo:
1. **Humano vs Computador** - Um jogador humano compete contra a IA
2. **Computador vs Computador** - Dois algoritmos de IA competem entre si

O tabuleiro é uma cruz de 7×7 com 33 posições válidas, onde cada jogador começa com 6 peças e tenta chegar primeiro às posições iniciais do adversário.

---

## 2. Instalação e Requisitos

### 2.1 Requisitos de Sistema

- **Common Lisp**: CLISP, SBCL, LispWorks ou outro interpretador compatível
- **Sistema Operativo**: Windows, macOS ou Linux
- **Memória RAM**: Mínimo 512MB (recomendado 1GB+)

### 2.2 Ficheiros Necessários

O programa é composto por 3 ficheiros principais:

```
projeto/
├── puzzle.lisp      # Operadores e regras do jogo
├── algoritmo.lisp   # Motor de IA (Negamax/Alfa-Beta)
└── jogo.lisp        # Interface e controlo do jogo
```

### 2.3 Carregar o Programa

1. Abra o interpretador Common Lisp
2. Navegue até à pasta do projeto
3. Carregue os ficheiros na ordem correta:

```lisp
(load "C:/caminho/qualquer/projeto/puzzle.lisp)
(load "C:/caminho/qualquer/projeto/algoritmo.lisp)
(load "C:/caminho/qualquer/projeto/jogo.lisp")
```

4. Inicie o jogo:

```lisp
(main)
```

---

## 3. Como Jogar

### 3.1 Menu Principal

Ao executar `(main)`, verá o menu principal:

```
+========================================+
|                                        |
|      SOLITARIO 2 (2 Jogadores)         |
|   Projeto 2 - Inteligencia Artificial  |
|            2025/2026                   |
|                                        |
+========================================+

Log sera guardado em: C:\Users\...\Desktop\log.dat

+========================================+
|   SOLITARIO 2 - IA 2025/2026           |
+========================================+
|  1 - Humano vs Computador              |
|  2 - Computador vs Computador          |
|  3 - Sair                              |
+========================================+

Escolha uma opcao:
```

**Opções disponíveis:**
- `1` - Jogar contra o computador
- `2` - Ver dois computadores a jogar
- `3` - Sair do programa

---

### 3.2 Modo 1: Humano vs Computador

#### 3.2.1 Configuração Inicial

Após selecionar a opção 1, o programa pergunta:

**1. Quem começa?**
```
1 - Humano (Jogador 1 - J1)
2 - Computador (Jogador 1 - J1)
Escolha:
```

**2. Tempo limite para o computador:**
```
Tempo limite para o computador (1-20 segundos):
```
- Digite um número entre **1** e **20**
- Este é o tempo máximo que o computador tem para pensar em cada jogada

#### 3.2.2 Tabuleiro

O tabuleiro é exibido com a seguinte notação:

```
   1 2 3 4 5 6 7
1     1 1 1     
2     1 1 1     
3 o o o o o o o 
4 o o o o o o o 
5 o o o o o o o 
6     2 2 2     
7     2 2 2     
```

**Legenda:**
- `1` - Peça do Jogador 1 (topo)
- `2` - Peça do Jogador 2 (fundo)
- `o` - Casa vazia
- ` ` (espaço) - Posição inválida

#### 3.2.3 Fazer uma Jogada

Quando for sua vez, insira a jogada no formato:

```
(operador linha coluna)
```

**Exemplo:**
```
> (b 2 3)
```

**Operadores disponíveis:**

| Código | Significado | Descrição |
|--------|-------------|-----------|
| `b` | Baixo | Move 1 casa para baixo |
| `c` | Cima | Move 1 casa para cima |
| `d` | Direita | Move 1 casa para direita |
| `e` | Esquerda | Move 1 casa para esquerda |
| `cb` | Captura Baixo | Salta peça adversária e move 2 casas para baixo |
| `cc` | Captura Cima | Salta peça adversária e move 2 casas para cima |
| `cd` | Captura Direita | Salta peça adversária e move 2 casas para direita |
| `ce` | Captura Esquerda | Salta peça adversária e move 2 casas para esquerda |

#### 3.2.4 Primeira Jogada (Restrições)

⚠️ **IMPORTANTE:** A primeira jogada tem restrições especiais:

- **Jogador 1**: Só pode usar `b` da linha 2, colunas 3-5
  - Jogadas válidas: `(b 2 3)`, `(b 2 4)`, `(b 2 5)`

- **Jogador 2**: Só pode usar `c` da linha 6, colunas 3-5
  - Jogadas válidas: `(c 6 3)`, `(c 6 4)`, `(c 6 5)`

O programa mostra dicas automáticas para a primeira jogada.

#### 3.2.5 Exemplo de Jogo

```
+----------------------------------------+
|  Jogada #1 - Jogador 1 (J1)            |
+----------------------------------------+

   1 2 3 4 5 6 7
1     1 1 1     
2     1 1 1     
3 o o o o o o o 
4 o o o o o o o 
5 o o o o o o o 
6     2 2 2     
7     2 2 2     

Insira a sua jogada (tipo linha coluna): 
[Primeira jogada] Use apenas: (b 2 3), (b 2 4) ou (b 2 5)
> (b 2 3)

[OK] Jogada aplicada: (B 2 3)
```

---

### 3.3 Modo 2: Computador vs Computador

#### 3.3.1 Configuração

Após selecionar a opção 2:

```
Tempo limite para cada jogada (1-20 segundos):
```

Digite o tempo limite (1-20 segundos) e pressione Enter.

#### 3.3.2 Visualização

O jogo desenrola-se automaticamente com pausas entre jogadas:

```
+========================================+
|  JOGADA #1                             |
+========================================+
|  Computador 1 (Jogador 1 - J1)         |
+========================================+

Estado do tabuleiro:
[tabuleiro antes da jogada]

[*] Computador 1 (J1) a pensar...

Resultado apos jogada:
[tabuleiro depois da jogada]

+------------------ ESTATISTICAS ------------------+
|  Jogada #1 | Jogador 1 (J1)                     |
|  Movimento: (B 2 3)                              |
|  ---------------------------------------------- |
|  Nos analisados:  1523                           |
|  Cortes Alfa:     45                             |
|  Cortes Beta:     78                             |
|  Profundidade:    6                              |
|  Tempo gasto:     0.234 segundos                 |
+--------------------------------------------------+

==========================================
Pressione ENTER para proxima jogada...
==========================================
```

Pressione **Enter** para continuar para a próxima jogada.

---

### 3.4 Condições de Vitória

O jogo termina quando um jogador coloca uma peça nas posições iniciais do adversário:

**Jogador 1 vence:** Ao colocar peça em `(6,3)`, `(6,4)`, `(6,5)`, `(7,3)`, `(7,4)` ou `(7,5)`

**Jogador 2 vence:** Ao colocar peça em `(1,3)`, `(1,4)`, `(1,5)`, `(2,3)`, `(2,4)` ou `(2,5)`

```
+========================================+
|         *** JOGO TERMINADO! ***        |
+========================================+
|    Vencedor: Jogador 1 (J1)            |
+========================================+
```

---

## 4. Ficheiro de Log

### 4.1 Localização

O programa gera automaticamente um ficheiro `log.dat` no **Desktop do utilizador**:

- **Windows**: `C:\Users\[seu_nome]\OneDrive\Desktop\log.dat`
- **macOS/Linux**: `~/OneDrive/Desktop/log.dat`

### 4.2 Conteúdo

O ficheiro contém estatísticas detalhadas de cada jogada:

```
========================================
JOGADA #1 | Jogador 1
========================================
Movimento: (B 2 3)
Nós analisados: 1523
Cortes Alfa: 45
Cortes Beta: 78
Profundidade máxima: 6
Tempo: 0.234567 segundos
========================================
```

**Informação registada:**
- Número da jogada
- Jogador que realizou a jogada
- Movimento executado
- Número de nós explorados pelo algoritmo
- Número de cortes alfa e beta realizados
- Profundidade máxima atingida na árvore de busca
- Tempo gasto em segundos

---

## 5. Dicas e Estratégias

### 5.1 Para Jogadores Humanos

**Estratégias básicas:**
1. **Avance rapidamente** - Mova suas peças para frente o mais rápido possível
2. **Bloqueie o adversário** - Posicione peças para dificultar o avanço do oponente
3. **Capture quando possível** - Remova peças adversárias para ganhar vantagem
4. **Proteja suas peças** - Evite deixar peças isoladas vulneráveis a capturas

**Primeira jogada:**
- Geralmente `(b 2 4)` (coluna central) é a melhor escolha
- Mantém mais opções abertas para jogadas futuras

### 5.2 Ajustando Dificuldade

A dificuldade do computador é controlada pelo **tempo limite**:

- **1-3 segundos**: Fácil (profundidade ~3-4)
- **5-10 segundos**: Médio (profundidade ~5-6)
- **15-20 segundos**: Difícil (profundidade ~7-8)

---

## 6. Resolução de Problemas

### 6.1 Problemas Comuns

**Problema:** Caracteres estranhos no ecrã
```
Solution: O CLISP pode ter problemas com UTF-8. Os caracteres são apenas decorativos e não afetam o funcionamento.
```

**Problema:** Jogada inválida
```
[ERRO] Jogada inválida! Tente novamente.
```
- Verifique se a casa destino está vazia
- Verifique se a casa destino está dentro do tabuleiro
- Para capturas, verifique se há uma peça adversária no meio

**Problema:** Programa demora muito tempo
```
Solution: Reduza o tempo limite para 1-5 segundos. O algoritmo explora milhares de nós a cada jogada.
```

### 6.2 Mensagens de Erro

| Mensagem | Causa | Solução |
|----------|-------|---------|
| `Jogada invalida! Use o formato: (tipo linha coluna)` | Formato incorreto | Use parênteses: `(b 2 3)` |
| `ERRO: Primeira jogada invalida!` | Violação das regras da 1ª jogada | Use apenas movimentos permitidos |
| `ERRO: Operador desconhecido` | Operador não existe | Use: b, c, d, e, cb, cc, cd, ce |
| `[X] Movimento invalido! Tente outro.` | Casa destino ocupada/inválida | Escolha outra posição |

---

## 7. Limitações do Programa

### 7.1 Limitações Funcionais

1. **Sem desfazer jogadas** - Não é possível voltar atrás após fazer uma jogada
2. **Sem guardar jogo** - O jogo não pode ser pausado e continuado depois
3. **Sem replay** - Não é possível rever o jogo após terminar
4. **Tempo fixo** - O tempo limite não pode ser alterado durante o jogo

### 7.2 Limitações de Performance

1. **Memória**: Com tempo limite alto (>15s), o programa pode usar muita memória RAM
2. **Velocidade**: Em computadores mais lentos, pode demorar a processar jogadas
3. **Profundidade**: Limitado a profundidades ~8-10 devido ao fator de ramificação

### 7.3 Limitações de Interface

1. **Apenas texto**: Interface em modo texto (sem gráficos)
2. **Sem histórico visual**: Não mostra jogadas anteriores no ecrã
3. **Um jogo de cada vez**: Não suporta múltiplas partidas simultâneas


---

## Apêndice A: Referência Rápida

### Comandos Principais

```lisp
(load "puzzle.lisp")      ; Carregar operadores
(load "algoritmo.lisp")   ; Carregar IA
(load "jogo.lisp")        ; Carregar interface
(main)                    ; Iniciar jogo
```

### Operadores

```lisp
(b linha coluna)   ; Baixo
(c linha coluna)   ; Cima
(d linha coluna)   ; Direita
(e linha coluna)   ; Esquerda
(cb linha coluna)  ; Captura Baixo
(cc linha coluna)  ; Captura Cima
(cd linha coluna)  ; Captura Direita
(ce linha coluna)  ; Captura Esquerda
```

### Exemplo de Jogo Completo

```lisp
CL-USER> (load "puzzle.lisp")
CL-USER> (load "algoritmo.lisp")
CL-USER> (load "jogo.lisp")
CL-USER> (main)
; Escolher opção 1
; Escolher jogador 1 para humano
; Definir tempo 5 segundos
; Jogar (b 2 4)
; ... continuar até vitória
```

---

**Fim do Manual do Utilizador**