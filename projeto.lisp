;;;; projeto.lisp
;;;; Versăo sem leitura de ficheiros — os problemas estăo definidos no próprio código

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Lista fixa de problemas 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defparameter *problemas*
  '(
    ;; Problema A
    (
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil)
     (0 0 0 0 0 0 0)
     (0 0 0 0 0 0 0)
     (0 0 0 0 1 1 0)
     (nil nil 0 1 0 nil nil)
     (nil nil 0 0 0 nil nil)
    )

    ;; Problema B
    (
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil)
     (0 0 0 0 0 0 0)
     (0 0 0 1 0 0 0)
     (0 0 0 1 1 1 0)
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil)
    )

    ;; Problema C
    (
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil)
     (0 0 0 0 1 0 0)
     (0 0 0 0 1 1 0)
     (0 0 0 1 1 1 0)
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil)
    )

    ;; Problema D
    (
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 1 nil nil)
     (0 0 0 0 1 1 0)
     (0 0 0 0 1 1 1)
     (0 0 0 1 1 1 1)
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil)
    )

    ;; Problema E
    (
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil)
     (0 0 0 1 1 1 1)
     (0 0 0 0 1 1 1)
     (0 0 0 1 1 1 1)
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil)
    )

    ;; Problema F
    (
     (nil nil 1 1 1 nil nil)
     (nil nil 1 1 1 nil nil)
     (1 1 1 1 1 1 1)
     (1 1 1 0 1 1 1)
     (1 1 1 1 1 1 1)
     (nil nil 1 1 1 nil nil)
     (nil nil 1 1 1 nil nil)
    )
  )
  "Lista de todos os problemas disponíveis no sistema.")


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Escolher problema
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun escolher-problema ()
  (format t "~%Escolha um problema (1 - ~a): " (length *problemas*))
  (let ((idx (1- (read))))
    (if (and (>= idx 0) (< idx (length *problemas*)))
        (nth idx *problemas*)
        (progn
          (format t "Índice inválido, escolhendo problema 1.~%")
          (first *problemas*)))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Impressăo do tabuleiro
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun imprimir-tabuleiro (tab)
  "Imprime o tabuleiro (lista de listas). Usa '.' para nil."
  (format t "~%")
  (dotimes (i (length tab))
    (dotimes (j (length (nth i tab)))
      (let ((c (nth j (nth i tab))))
        (format t "~a "
                (cond
                  ((null c) " ")
                  ((= c 0) "0")
                  ((= c 1) "1")
                  (t "?")))))
    (format t "~%"))
  (format t "~%"))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Funções adaptadoras para os algoritmos de procura
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun solucao-no-p (no)
  (objetivo-p (no-estado no)))

(defun sucessores-para-no (no operadores algoritmo &optional profundidade-max)
  (declare (ignore operadores))
  (if (and (eq algoritmo 'dfs) 
           (>= (no-g no) profundidade-max))
      nil
      (let ((sucessores (sucessores (no-estado no)))
            (nos-sucessores nil))
        (dolist (s sucessores (nreverse nos-sucessores))
          (let* ((operador (first s))
                 (linha (second s))
                 (coluna (third s))
                 (novo-estado (fourth s))
                 (novo-no (criar-no novo-estado 
                                    no 
                                    (list operador linha coluna) 
                                    (1+ (no-g no)))))
            (push novo-no nos-sucessores))))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Execução dos algoritmos
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun executar-bfs (tab)
  (let* ((no-inicial (criar-no tab))
         (resultado (bfs no-inicial 
                         #'solucao-no-p 
                         #'sucessores-para-no 
                         nil)))  ; operadores não são usados
    (if resultado
        (progn
          (format t "~%Soluçăo encontrada com BFS!~%")
          (reconstruir-caminho resultado))
        (format t "~%Nenhuma soluçăo encontrada com BFS.~%"))))

(defun executar-dfs (tab &optional (prof-max 25))
  (let* ((no-inicial (criar-no tab))
         (resultado (dfs no-inicial 
                         #'solucao-no-p 
                         #'sucessores-para-no 
                         nil   ; operadores
                         prof-max)))
    (if resultado
        (progn
          (format t "~%Soluçăo encontrada com DFS!~%")
          (reconstruir-caminho resultado))
        (format t "~%Nenhuma soluçăo encontrada com DFS.~%"))))

(defun executar-astar (tab)
  (let ((resultado (astar-search tab)))
    (if (getf resultado :found-p)
        (progn
          (format t "~%Soluçăo encontrada com A*!~%")
          (getf resultado :path))
        (format t "~%Nenhuma soluçăo encontrada com A*.~%"))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Mostrar resultado
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun mostrar-resultado (result)
  (format t "~%===== RESULTADO =====~%")
  (if (null result)
      (format t "Nenhum resultado (algoritmo ainda năo implementado).~%")
      (progn
        (format t "Soluçăo encontrada com ~a passos:~%" (1- (length result)))
        (dolist (passo result)
          (let ((acao (car passo))
                (estado (cdr passo)))
            (format t "Açăo: ~a~%" acao)
            (imprimir-tabuleiro estado))))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Menu principal
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun mostrar-menu ()
  (format t "~%===== Menu do Solitário =====~%")
  (format t "1 - Ver tabuleiro de um problema~%")
  (format t "2 - Resolver com BFS~%")
  (format t "3 - Resolver com DFS~%")
  (format t "4 - Resolver com A*~%")
  (format t "5 - Sair~%")
  (format t "Escolha uma opçăo: "))

(defun main ()
  (loop
    (mostrar-menu)
    (let ((op (read)))
      (cond
        ((= op 1)
         (let ((tab (escolher-problema)))
           (format t "~%Tabuleiro escolhido:~%")
           (imprimir-tabuleiro tab)))

        ((= op 2)
         (let ((tab (escolher-problema)))
           (mostrar-resultado (executar-bfs tab))))

        ((= op 3)
         (let ((tab (escolher-problema)))
           (mostrar-resultado (executar-dfs tab))))

        ((= op 4)
         (let ((tab (escolher-problema)))
           (mostrar-resultado (executar-astar tab))))

        ((= op 5)
         (format t "~%Saindo...~%")
         (return))

        (t
         (format t "~%Opçăo inválida.~%"))))))