;; puzzle.lisp - Versão funcional com 2 heurísticas

(defun obter-elemento (state row col)
  "Retornar o valor na posição (row, col) do tabuleiro."
  (when (and (>= row 1) (<= row 7) (>= col 1) (<= col 7))
    (let ((linha (nth (1- row) state)))
      (when linha
        (nth (1- col) linha)))))

(defun get-nth (n lst)
  (if (or (null lst) (< n 0))
      nil
      (if (zerop n)
          (car lst)
          (get-nth (1- n) (cdr lst)))))

(defun substituir-elemento (n new-value lst)
  (cond
    ((null lst) nil)
    ((zerop n) (cons new-value (cdr lst)))
    (t (cons (car lst) (substituir-elemento (1- n) new-value (cdr lst))))))

(defun atualizar-valor (state row col value)
  "Alterar valor, retornando um novo estado."
  (let ((linha-index (1- row))
        (col-index (1- col)))
    (if (and (>= linha-index 0) (< linha-index (length state))
             (>= col-index 0) (< col-index (length (nth linha-index state))))
        (substituir-elemento 
         linha-index
         (substituir-elemento col-index value (nth linha-index state))
         state)
        state)))

;; Operadores
(defun operador-cd (state row col)
  (aplicar-movimento state row col 0 1))

(defun operador-ce (state row col)
  (aplicar-movimento state row col 0 -1))

(defun operador-cc (state row col)
  (aplicar-movimento state row col -1 0))

(defun operador-cb (state row col)
  (aplicar-movimento state row col 1 0))

(defun aplicar-movimento (state row col drow dcol)
  "Aplicar um movimento"
  (when (movimento-valido state row col drow dcol)
    (let* ((r1 row)
           (c1 col)
           (r2 (+ row drow))
           (c2 (+ col dcol))
           (r3 (+ row (* 2 drow)))
           (c3 (+ col (* 2 dcol))))
      (atualizar-valor 
       (atualizar-valor 
        (atualizar-valor state r1 c1 0)
        r2 c2 0)
       r3 c3 1))))

(defun movimento-valido (state row col drow dcol)
  "Verificar se um movimento é válido."
  (let* ((r1 row)
         (c1 col)
         (r2 (+ r1 drow))
         (c2 (+ c1 dcol))
         (r3 (+ r1 (* 2 drow)))
         (c3 (+ c1 (* 2 dcol))))
    (and
     (equal (obter-elemento state r1 c1) 1)
     (equal (obter-elemento state r2 c2) 1)
     (equal (obter-elemento state r3 c3) 0))))

(defun tentar-movimentos (state row col)
  "Tentar todos os movimentos a partir de uma posição"
  (let ((result nil))
    (let ((novo (operador-cd state row col)))
      (when novo (push (list 'cd row col novo) result)))
    (let ((novo (operador-ce state row col)))
      (when novo (push (list 'ce row col novo) result)))
    (let ((novo (operador-cc state row col)))
      (when novo (push (list 'cc row col novo) result)))
    (let ((novo (operador-cb state row col)))
      (when novo (push (list 'cb row col novo) result)))
    result))

(defun range (start end)
  "Gera lista de números de start até end (inclusive)."
  (if (> start end)
      nil
      (cons start (range (1+ start) end))))

(defun gerar-sucessores-linha (state row cols)
  "Gera sucessores para todas as colunas de uma linha."
  (if (null cols)
      nil
      (append
       (when (equal (obter-elemento state row (car cols)) 1)
         (tentar-movimentos state row (car cols)))
       (gerar-sucessores-linha state row (cdr cols)))))

(defun gerar-sucessores-tabuleiro (state rows cols)
  "Gera sucessores para todas as linhas do tabuleiro."
  (if (null rows)
      nil
      (append (gerar-sucessores-linha state (car rows) cols)
              (gerar-sucessores-tabuleiro state (cdr rows) cols))))

(defun sucessores (state)
  "Retornar lista de todos os sucessores possíveis de um estado"
  (gerar-sucessores-tabuleiro state (range 1 7) (range 1 7)))

(defun objetivo-p (state)
  "Verifica se o estado é solução (apenas 1 pino restante)"
  (= (contar-uns state) 1))
