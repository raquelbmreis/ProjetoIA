;;; puzzle.lisp - Código relacionado com o problema do Solitário

(defparameter *problema-A*
 '((nil nil 0 0 0 nil nil)
   (nil nil 0 0 0 nil nil)
   (0 0 0 0 0 0 0)
   (0 0 0 0 0 0 0)
   (0 0 0 0 1 1 0)
   (nil nil 0 1 0 nil nil)
   (nil nil 0 0 0 nil nil)))

;;; ----------------------------------------------------------------------------------------------------
;;; Funções Auxiliares
;;; ----------------------------------------------------------------------------------------------------

(defun get-nth (n lst)
  "Retorna o n-ésimo elemento da lista (indexado a partir de 0)."
  (if (or (null lst) (< n 0))
      nil
      (if (zerop n)
          (car lst)
          (get-nth (1- n) (cdr lst)))))

(defun substituir-elemento (n new-value lst)
  "Substitui o elemento na posição n da lista por new-value."
  (cond
    ((null lst) nil)
    ((zerop n) (cons new-value (cdr lst)))
    (t (cons (car lst) (substituir-elemento (1- n) new-value (cdr lst))))))

(defun range (start end)
  "Gera lista de números de start até end (inclusive)."
  (if (> start end)
      nil
      (cons start (range (1+ start) end))))

;;; ----------------------------------------------------------------------------------------------------
;;; Funções de Acesso ao Tabuleiro
;;; ----------------------------------------------------------------------------------------------------

(defun obter-elemento (state row col)
  "Retornar o valor na posição (row, col) do tabuleiro."
  (when (and (>= row 1) (<= row 7) (>= col 1) (<= col 7))
    (let ((linha (get-nth (1- row) state))) 
      (when linha
        (get-nth (1- col) linha)))))

(defun atualizar-valor (state row col value)
  "Alterar valor, retornando um novo estado."
  (substituir-elemento 
   (1- row)
   (substituir-elemento (1- col) value (get-nth (1- row) state))
   state))

;;; ----------------------------------------------------------------------------------------------------
;;; Validação de Movimentos
;;; ----------------------------------------------------------------------------------------------------

(defun movimento-valido-p (state row col drow dcol)
  "Verificar se um movimento é válido."
  (let* ((r1 row)
         (c1 col)
         (r2 (+ row drow))
         (c2 (+ col dcol))
         (r3 (+ row (* 2 drow)))
         (c3 (+ col (* 2 dcol)))
         (v1 (obter-elemento state r1 c1))
         (v2 (obter-elemento state r2 c2))
         (v3 (obter-elemento state r3 c3)))
    (and (not (null v1)) (= v1 1)     ; Origem tem pino
         (not (null v2)) (= v2 1)     ; Casa intermédia tem pino
         (not (null v3)) (= v3 0))))  ; Destino está vazio

;;; ----------------------------------------------------------------------------------------------------
;;; Operadores de Movimento
;;; ----------------------------------------------------------------------------------------------------

(defun aplicar-movimento (state row col drow dcol)
  "Aplicar um movimento se válido."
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

(defun operador-cd (state row col)
  "Captura à Direita."
  (aplicar-movimento state row col 0 1))

(defun operador-ce (state row col)
  "Captura à Esquerda."
  (aplicar-movimento state row col 0 -1))

(defun operador-cc (state row col)
  "Captura para Cima."
  (aplicar-movimento state row col -1 0))

(defun operador-cb (state row col)
  "Captura para Baixo."
  (aplicar-movimento state row col 1 0))

;;; ----------------------------------------------------------------------------------------------------
;;; Geração de Sucessores
;;; ----------------------------------------------------------------------------------------------------

(defun gerar-sucessores-celula (state row col)
  "Gera sucessores para uma célula específica."
  (let ((sucessores nil)
        (novo nil))
    ;; Tentar cada operador
    (setq novo (operador-cd state row col))
    (when novo (push (list 'cd row col novo) sucessores))
    
    (setq novo (operador-ce state row col))
    (when novo (push (list 'ce row col novo) sucessores))
    
    (setq novo (operador-cc state row col))
    (when novo (push (list 'cc row col novo) sucessores))
    
    (setq novo (operador-cb state row col))
    (when novo (push (list 'cb row col novo) sucessores))
    
    (nreverse sucessores)))

(defun gerar-sucessores-linha (state row cols)
  "Gera sucessores para todas as colunas de uma linha."
  (if (null cols)
      nil
      (append (gerar-sucessores-celula state row (car cols))
              (gerar-sucessores-linha state row (cdr cols)))))

(defun gerar-sucessores-tabuleiro (state rows cols)
  "Gera sucessores para todas as linhas do tabuleiro."
  (if (null rows)
      nil
      (append (gerar-sucessores-linha state (car rows) cols)
              (gerar-sucessores-tabuleiro state (cdr rows) cols))))

(defun sucessores (state)
  "Retornar todos os sucessores possíveis de um estado.
   Formato: (operador linha coluna novo-estado)"
  (gerar-sucessores-tabuleiro state (range 1 7) (range 1 7)))

;;; ----------------------------------------------------------------------------------------------------
;;; Funções de Objetivo e Contagem
;;; ----------------------------------------------------------------------------------------------------

(defun count-ones (state)
  "Conta o número de pinos (1s) no tabuleiro."
  (cond
    ((null state) 0)
    ((atom state) (if (eql state 1) 1 0))
    (t (+ (count-ones (car state))
          (count-ones (cdr state))))))

(defun objetivo-p (state)
  "Verifica se o estado é solução (apenas 1 pino restante)."
  (= (count-ones state) 1))

;;; ----------------------------------------------------------------------------------------------------
;;; Funções de Visualização
;;; ----------------------------------------------------------------------------------------------------

(defun print-board (state)
  "Imprimir tabuleiro formatado."
  (format t "~%")
  (dolist (row state)
    (dolist (cell row)
      (format t "~a " (cond
                        ((null cell) " ")
                        ((= cell 0) "○")
                        ((= cell 1) "●")
                        (t "?"))))
    (format t "~%"))
  (format t "~%")
  (values))