;; puzzle.lisp - Solitário 2 (Versão 2 Jogadores)
;; Projeto 2 - Inteligência Artificial 2025/2026

;;; ============================================================================
;;; FUNÇÕES AUXILIARES BÁSICAS
;;; ============================================================================

(defun obter-elemento (state row col)
  "Retorna o valor na posição (row, col) do tabuleiro.
   Retorna NIL se fora dos limites."
  (when (and (>= row 1) (<= row 7) (>= col 1) (<= col 7))
    (let ((linha (nth (1- row) state)))
      (when linha
        (nth (1- col) linha)))))

(defun substituir-elemento (n new-value lst)
  "Substitui o elemento na posição n da lista lst por new-value.
   Retorna nova lista (não destrutivo)."
  (cond
    ((null lst) nil)
    ((zerop n) (cons new-value (cdr lst)))
    (t (cons (car lst) (substituir-elemento (1- n) new-value (cdr lst))))))

(defun atualizar-valor (state row col value)
  "Atualiza o valor na posição (row, col) do tabuleiro.
   Retorna novo estado (não destrutivo)."
  (let ((linha-index (1- row))
        (col-index (1- col)))
    (if (and (>= linha-index 0) (< linha-index (length state))
             (>= col-index 0) (< col-index (length (nth linha-index state))))
        (substituir-elemento 
         linha-index
         (substituir-elemento col-index value (nth linha-index state))
         state)
        state)))

(defun range (start end)
  "Gera lista de números de start até end (inclusive)."
  (if (> start end)
      nil
      (cons start (range (1+ start) end))))

;;; ============================================================================
;;; VALIDAÇÕES DE MOVIMENTOS
;;; ============================================================================

(defun movimento-simples-valido (state row col drow dcol jogador)
  "Verifica se um movimento simples (1 casa) é válido.
   Condições:
   - Casa origem tem peça do jogador atual
   - Casa destino está vazia (0)
   - Casa destino não é NIL (dentro do tabuleiro)"
  (let* ((r-origem row)
         (c-origem col)
         (r-destino (+ row drow))
         (c-destino (+ col dcol))
         (valor-origem (obter-elemento state r-origem c-origem))
         (valor-destino (obter-elemento state r-destino c-destino)))
    (and
     (numberp valor-origem)              ; origem existe e não é NIL
     (= valor-origem jogador)            ; origem tem peça do jogador
     (numberp valor-destino)             ; destino existe e não é NIL
     (= valor-destino 0))))       ; destino é válido (não NIL)

(defun captura-valida (state row col drow dcol jogador)
  "Verifica se uma captura (2 casas) é válida.
   Condições:
   - Casa origem tem peça do jogador atual
   - Casa intermediária tem peça do adversário
   - Casa destino está vazia (0)
   - Casa destino não é NIL"
  (let* ((adversario (if (= jogador 1) 2 1))
         (r-origem row)
         (c-origem col)
         (r-meio (+ row drow))
         (c-meio (+ col dcol))
         (r-destino (+ row (* 2 drow)))
         (c-destino (+ col (* 2 dcol)))
         (valor-origem (obter-elemento state r-origem c-origem))
         (valor-meio (obter-elemento state r-meio c-meio))
         (valor-destino (obter-elemento state r-destino c-destino)))
    (and
     (numberp valor-origem)              ; origem existe
     (= valor-origem jogador)            ; origem tem peça do jogador
     (numberp valor-meio)                ; meio existe
     (= valor-meio adversario)           ; meio tem peça do adversário
     (numberp valor-destino)             ; destino existe
     (= valor-destino 0))))       ; destino é válido (não NIL)

;;; ============================================================================
;;; OPERADORES SIMPLES (MOVIMENTO DE 1 CASA)
;;; ============================================================================

(defun operador-d (state row col jogador)
  "Move peça 1 casa para DIREITA (col + 1)."
  (when (movimento-simples-valido state row col 0 1 jogador)
    (let* ((r-origem row)
           (c-origem col)
           (r-destino row)
           (c-destino (+ col 1)))
      (atualizar-valor 
       (atualizar-valor state r-origem c-origem 0)
       r-destino c-destino jogador))))

(defun operador-e (state row col jogador)
  "Move peça 1 casa para ESQUERDA (col - 1)."
  (when (movimento-simples-valido state row col 0 -1 jogador)
    (let* ((r-origem row)
           (c-origem col)
           (r-destino row)
           (c-destino (- col 1)))
      (atualizar-valor 
       (atualizar-valor state r-origem c-origem 0)
       r-destino c-destino jogador))))

(defun operador-c (state row col jogador)
  "Move peça 1 casa para CIMA (row - 1)."
  (when (movimento-simples-valido state row col -1 0 jogador)
    (let* ((r-origem row)
           (c-origem col)
           (r-destino (- row 1))
           (c-destino col))
      (atualizar-valor 
       (atualizar-valor state r-origem c-origem 0)
       r-destino c-destino jogador))))

(defun operador-b (state row col jogador)
  "Move peça 1 casa para BAIXO (row + 1)."
  (when (movimento-simples-valido state row col 1 0 jogador)
    (let* ((r-origem row)
           (c-origem col)
           (r-destino (+ row 1))
           (c-destino col))
      (atualizar-valor 
       (atualizar-valor state r-origem c-origem 0)
       r-destino c-destino jogador))))

;;; ============================================================================
;;; OPERADORES DE CAPTURA (MOVIMENTO DE 2 CASAS)
;;; ============================================================================

(defun operador-cd (state row col jogador)
  "Captura para DIREITA: salta peça adversária e move 2 casas (col + 2)."
  (when (captura-valida state row col 0 1 jogador)
    (let* ((r-origem row)
           (c-origem col)
           (r-meio row)
           (c-meio (+ col 1))
           (r-destino row)
           (c-destino (+ col 2)))
      (atualizar-valor 
       (atualizar-valor 
        (atualizar-valor state r-origem c-origem 0)
        r-meio c-meio 0)
       r-destino c-destino jogador))))

(defun operador-ce (state row col jogador)
  "Captura para ESQUERDA: salta peça adversária e move 2 casas (col - 2)."
  (when (captura-valida state row col 0 -1 jogador)
    (let* ((r-origem row)
           (c-origem col)
           (r-meio row)
           (c-meio (- col 1))
           (r-destino row)
           (c-destino (- col 2)))
      (atualizar-valor 
       (atualizar-valor 
        (atualizar-valor state r-origem c-origem 0)
        r-meio c-meio 0)
       r-destino c-destino jogador))))

(defun operador-cc (state row col jogador)
  "Captura para CIMA: salta peça adversária e move 2 casas (row - 2)."
  (when (captura-valida state row col -1 0 jogador)
    (let* ((r-origem row)
           (c-origem col)
           (r-meio (- row 1))
           (c-meio col)
           (r-destino (- row 2))
           (c-destino col))
      (atualizar-valor 
       (atualizar-valor 
        (atualizar-valor state r-origem c-origem 0)
        r-meio c-meio 0)
       r-destino c-destino jogador))))

(defun operador-cb (state row col jogador)
  "Captura para BAIXO: salta peça adversária e move 2 casas (row + 2)."
  (when (captura-valida state row col 1 0 jogador)
    (let* ((r-origem row)
           (c-origem col)
           (r-meio (+ row 1))
           (c-meio col)
           (r-destino (+ row 2))
           (c-destino col))
      (atualizar-valor 
       (atualizar-valor 
        (atualizar-valor state r-origem c-origem 0)
        r-meio c-meio 0)
       r-destino c-destino jogador))))

;;; ============================================================================
;;; PRIMEIRA JOGADA (RESTRIÇÕES ESPECIAIS)
;;; ============================================================================

(defun primeira-jogada-jogador1 (state row col)
  "Primeira jogada do Jogador 1: apenas movimento 'b' da linha 2."
  (when (and (= row 2)
             (>= col 3) (<= col 5)
             (equal (obter-elemento state row col) 1))
    (let ((novo-estado (operador-b state row col 1)))
      (when novo-estado
        (list (list 'b row col novo-estado))))))

(defun primeira-jogada-jogador2 (state row col)
  "Primeira jogada do Jogador 2: apenas movimento 'c' da linha 6."
  (when (and (= row 6)
             (>= col 3) (<= col 5)
             (equal (obter-elemento state row col) 2))
    (let ((novo-estado (operador-c state row col 2)))
      (when novo-estado
        (list (list 'c row col novo-estado))))))

(defun gerar-primeira-jogada (state jogador)
  "Gera todos os movimentos válidos para a primeira jogada."
  (if (= jogador 1)
      (append (primeira-jogada-jogador1 state 2 3)
              (primeira-jogada-jogador1 state 2 4)
              (primeira-jogada-jogador1 state 2 5))
      (append (primeira-jogada-jogador2 state 6 3)
              (primeira-jogada-jogador2 state 6 4)
              (primeira-jogada-jogador2 state 6 5))))

;;; ============================================================================
;;; GERAÇÃO DE SUCESSORES
;;; ============================================================================

(defun tentar-movimentos (state row col jogador)
  "Tenta todos os 8 movimentos possíveis a partir de uma posição.
   Retorna lista de (operador row col novo-estado)."
  (let ((result nil))
    ;; Movimentos simples (1 casa)
    (let ((novo (operador-d state row col jogador)))
      (when novo (push (list 'd row col novo) result)))
    (let ((novo (operador-e state row col jogador)))
      (when novo (push (list 'e row col novo) result)))
    (let ((novo (operador-c state row col jogador)))
      (when novo (push (list 'c row col novo) result)))
    (let ((novo (operador-b state row col jogador)))
      (when novo (push (list 'b row col novo) result)))
    
    ;; Capturas (2 casas)
    (let ((novo (operador-cd state row col jogador)))
      (when novo (push (list 'cd row col novo) result)))
    (let ((novo (operador-ce state row col jogador)))
      (when novo (push (list 'ce row col novo) result)))
    (let ((novo (operador-cc state row col jogador)))
      (when novo (push (list 'cc row col novo) result)))
    (let ((novo (operador-cb state row col jogador)))
      (when novo (push (list 'cb row col novo) result)))
    
    result))

(defun gerar-sucessores-linha (state row cols jogador)
  "Gera sucessores para todas as colunas de uma linha."
  (if (null cols)
      nil
      (append
       (when (equal (obter-elemento state row (car cols)) jogador)
         (tentar-movimentos state row (car cols) jogador))
       (gerar-sucessores-linha state row (cdr cols) jogador))))

(defun gerar-sucessores-tabuleiro (state rows cols jogador)
  "Gera sucessores para todas as linhas do tabuleiro."
  (if (null rows)
      nil
      (append (gerar-sucessores-linha state (car rows) cols jogador)
              (gerar-sucessores-tabuleiro state (cdr rows) cols jogador))))

(defun sucessores (state jogador &optional primeira-jogada)
  "Retorna lista de todos os sucessores possíveis de um estado.
   Se primeira-jogada = T, aplica restrições da primeira jogada.
   Cada sucessor é: (operador row col novo-estado)"
  (if primeira-jogada
      (gerar-primeira-jogada state jogador)
      (gerar-sucessores-tabuleiro state (range 1 7) (range 1 7) jogador)))

;;; ============================================================================
;;; VERIFICAÇÃO DE OBJETIVO
;;; ============================================================================

(defun posicao-objetivo-jogador1 (row col)
  "Verifica se (row, col) é posição objetivo do Jogador 1.
   Objetivo: linhas 6-7, colunas 3-5 (posições iniciais do Jogador 2)."
  (and (or (= row 6) (= row 7))
       (>= col 3) (<= col 5)))

(defun posicao-objetivo-jogador2 (row col)
  "Verifica se (row, col) é posição objetivo do Jogador 2.
   Objetivo: linhas 1-2, colunas 3-5 (posições iniciais do Jogador 1)."
  (and (or (= row 1) (= row 2))
       (>= col 3) (<= col 5)))

(defun verificar-objetivos-linha (state row cols jogador)
  "Verifica se há peça do jogador em posição objetivo nesta linha."
  (cond
    ((null cols) nil)
    (t (let ((valor (obter-elemento state row (car cols))))
         (or (and (equal valor jogador)
                  (if (= jogador 1)
                      (posicao-objetivo-jogador1 row (car cols))
                      (posicao-objetivo-jogador2 row (car cols))))
             (verificar-objetivos-linha state row (cdr cols) jogador))))))

(defun verificar-objetivos-tabuleiro (state rows cols jogador)
  "Verifica se há peça do jogador em posição objetivo no tabuleiro."
  (cond
    ((null rows) nil)
    (t (or (verificar-objetivos-linha state (car rows) cols jogador)
           (verificar-objetivos-tabuleiro state (cdr rows) cols jogador)))))

(defun objetivo-p (state jogador)
  "Verifica se o jogador atingiu o objetivo.
   Jogador 1: tem peça nas posições iniciais do Jogador 2 (linhas 6-7, cols 3-5)
   Jogador 2: tem peça nas posições iniciais do Jogador 1 (linhas 1-2, cols 3-5)"
  (verificar-objetivos-tabuleiro state (range 1 7) (range 1 7) jogador))

;;; ============================================================================
;;; ESTADO INICIAL
;;; ============================================================================

(defun estado-inicial ()
  "Retorna o tabuleiro na configuração inicial do jogo."
  '(
    (nil nil 1 1 1 nil nil)
    (nil nil 1 1 1 nil nil)
    ( 0  0  0 0 0  0   0)
    ( 0  0  0 0 0  0   0)
    ( 0  0  0 0 0  0   0)
    (nil nil 2 2 2 nil nil)
    (nil nil 2 2 2 nil nil)
   ))

;;; ============================================================================
;;; FUNÇÕES DE UTILIDADE PARA TESTES
;;; ============================================================================

(defun imprimir-tabuleiro (state)
  "Imprime o tabuleiro de forma legível."
  (format t "~%  1 2 3 4 5 6 7~%")
  (let ((linha-num 1))
    (dolist (linha state)
      (format t "~A " linha-num)
      (dolist (cel linha)
        (format t "~A " 
                (cond
                  ((null cel) " ")
                  ((= cel 0) "o")
                  ((= cel 1) "1")
                  ((= cel 2) "2")
                  (t "?"))))
      (format t "~%")
      (setf linha-num (1+ linha-num))))
  (format t "~%"))

(defun contar-pecas (state jogador)
  "Conta quantas peças o jogador tem no tabuleiro."
  (apply #'+ 
         (mapcar (lambda (linha)
                   (count jogador linha :test #'equal))
                 state)))