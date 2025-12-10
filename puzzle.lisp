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
    (let ((linha (get-nth (1- row) state))) 
      (when linha
        (get-nth (1- col) linha)))))

(defun get-nth (n lst)
  (if (or (null lst) (< n 0))
      nil
      ;; Se n for 0, retorna o primeiro elemento da lista
      (if (zerop n)
          (car lst)
           ;; Caso contrário, faz uma chamada recursiva para o próximo elemento da lista
          (get-nth (1- n) (cdr lst)))))

(defun atualizar-valor (state row col value)
  "Alterar valor, retornando um novo estado"
  (substituir-elemento 
   (1- row)
   (substituir-elemento (1- col) value (get-nth (1- row) state))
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
    (let* ((r1 row)  ;;Origem
           (c1 col)
           (r2 (+ row drow))
           (r2 (+ row drow)) ;;Casa intermedia
           (c2 (+ col dcol))
           (r3 (+ row (* 2 drow)))
           (r3 (+ row (* 2 drow))) ;;Casa final
           (c3 (+ col (* 2 dcol))))
      (atualizar-valor 
       (atualizar-valor 
        (atualizar-valor state r1 c1 0)
        r2 c2 0)
       r3 c3 1))))
        (atualizar-valor state r1 c1 0) ;;Alterar casa inicial para 0
        r2 c2 0) ;;Alterar casa intermédia para 0
       r3 c3 1)))) ;;Alterar casa final para 1

(defun movimento-valido-p (state row col drow dcol)
  "Verificar se um movimento é válido."
     (when novo (list (list 'cb row col novo))))))

(defun gerar-sucessores-linha (state row cols)
  "Gera sucessores para todas as colunas de uma linha."
  "Gerar sucessores para todas as colunas de uma linha."
  (if (null cols)
      nil
      (append
       (gerar-sucessores-linha state row (cdr cols)))))

(defun gerar-sucessores-tabuleiro (state rows cols)
  "Gera sucessores para todas as linhas do tabuleiro."
  "Gerar sucessores para todas as linhas do tabuleiro."
  (if (null rows)
      nil
      (append (gerar-sucessores-linha state (car rows) cols)
              (gerar-sucessores-tabuleiro state (cdr rows) cols))))

(defun sucessores (state)
  "Retornar lista de todos os sucessores possíveis de um estado"
  "Retornar todos os sucessores possíveis de um estado"
  (gerar-sucessores-tabuleiro state (range 1 7) (range 1 7)))

(defun range (start end)
  "Gera lista de números de start até end (inclusive)."
"Gerar indices 
  (if (> start end)
      nil
      (cons start (range (1+ start) end))))

(defun objetivo-p (state)
  "Verifica se o estado é solução (apenas 1 pino restante)"
(defun final (state)
  "Verifica se o estado só um pino restante
  (= (count-ones state) 1))

(defun count-ones (state)
         (contar-pecas-moviveis-tabuleiro state (cdr rows) cols))))

(defun print-board (state)
"Imprimir tabuleiro formatado"
  (format t "~%")
  (dolist (row state)
    (dolist (cell row)
      (format t "~a " (if (null cell) " " cell)))
    (format t "~%"))
  (format t "~%")
  (values) )
