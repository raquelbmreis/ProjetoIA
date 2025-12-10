(defparameter *problema-A*
 '((nil nil 0 0 0 nil nil)
   (nil nil 0 0 0 nil nil)
       (0 0 0 0 0 0 0)
       (0 0 0 0 0 0 0)
       (0 0 0 0 1 1 0)
   (nil nil 0 1 0 nil nil)
   (nil nil 0 0 0 nil nil)))

(defun obter-elemento (state row col)
"Retornar o valor na posição (row, col) do tabuleiro."
  ;;Verificar se as coordenadas estão no limite do tabuleiro
  (when (and (>= row 1) (<= row 7) (>= col 1) (<= col 7))
    (let ((linha (nth (1- row) state)))
      (when linha
        (nth (1- col) linha)))))

(defun atualizar-valor (state row col value)
  "Alterar valor, retornando um novo estado"
  (substituir-elemento
   (1- row)
   (substituir-elemento (1- col) value (nth (1- row) state))
   state))

(defun substituir-elemento (n new-value lst)
  (cond
    ((null lst) nil)
    ((zerop n) (cons new-value (cdr lst)))
    (t (cons (car lst) (substituir-elemento (1- n) new-value (cdr lst))))))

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
  (when (movimento-valido-p state row col drow dcol)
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

(defun movimento-valido-p (state row col drow dcol)
  "Verificar se um movimento é válido."
  (let* ((r1 row) ;;Origem
         (c1 col)
         (r2 (+ r1 drow)) ;;Casa intermedia
         (c2 (+ c1 dcol))
         (r3 (+ r1 (* 2 drow))) ;;Casa final
         (c3 (+ c1 (* 2 dcol))))
    (and
     (equal (obter-elemento state r1 c1) 1)
     (equal (obter-elemento state r2 c2) 1)
     (equal (obter-elemento state r3 c3) 0))))

(defun tentar-movimentos (state row col)
  "Tentar os 4 movimentos possíveis a partir de (row, col)."
  (append
   (let ((novo (operador-cd state row col)))
     (when novo (list (list 'cd row col novo))))
   (let ((novo (operador-ce state row col)))
     (when novo (list (list 'ce row col novo))))
   (let ((novo (operador-cc state row col)))
     (when novo (list (list 'cc row col novo))))
   (let ((novo (operador-cb state row col)))
     (when novo (list (list 'cb row col novo))))))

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

(defun range (start end)
  "Gera lista de números de start até end (inclusive)."
  (if (> start end)
      nil
      (cons start (range (1+ start) end))))

(defun objetivo-p (state)
  "Verifica se o estado é solução (apenas 1 pino restante)"
  (= (count-ones state) 1))

(defun count-ones (state)
  (if (null state) 0
      (+ (count 1 (car state)) (count-ones (cdr state)))))

(defun heuristica-base (state)
  "Heurística fornecida no enunciado: h(x) = 1 / (o(x) + 1)
   o(x) - nº de peças possíveis de serem movidas."
  (let ((pecas-moviveis (contar-pecas-moviveis-tabuleiro state (range 1 7) (range 1 7))))
    (/ 1.0 (+ pecas-moviveis 1))))

(defun contar-pecas-moviveis-linha (state row cols)
  "Conta quantas peças podem ser movidas numa linha."
  (if (null cols)
      0
      (let ((col (car cols)))
        (+ (if (and (equal (obter-elemento state row col) 1)
                    (or (movimento-valido-p state row col 0 1)
                        (movimento-valido-p state row col 0 -1)
                        (movimento-valido-p state row col -1 0)
                        (movimento-valido-p state row col 1 0)))
               1
               0)
           (contar-pecas-moviveis-linha state row (cdr cols))))))

(defun contar-pecas-moviveis-tabuleiro (state rows cols)
  "Conta quantas peças podem ser movidas no tabuleiro todo."
  (if (null rows)
      0
      (+ (contar-pecas-moviveis-linha state (car rows) cols)
         (contar-pecas-moviveis-tabuleiro state (cdr rows) cols))))

(defun print-board (state)
  (format t "~%")
  (dolist (row state)
    (dolist (cell row)
      (format t "~a " (if (null cell) " " cell)))
    (format t "~%"))
  (format t "~%")
  (values) )