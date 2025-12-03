;;;; projeto.lisp
;;;; Versão sem leitura de ficheiros — os problemas estão definidos no próprio código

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
;;; Impressão do tabuleiro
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
;;; Placeholders dos algoritmos
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun executar-bfs (tab)
  (format t "~% BFS ainda não implementado.~%")
  (imprimir-tabuleiro tab)
  nil)

(defun executar-dfs (tab &optional (prof-max 25))
  (format t "~% DFS ainda não implementado.~%Profundidade máxima: ~a~%" prof-max)
  (imprimir-tabuleiro tab)
  nil)

(defun executar-astar (tab)
  (format t "~% A* ainda não implementado.~%Heurística usada: ~a~%" (heuristica tab))
  (imprimir-tabuleiro tab)
  nil)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Mostrar resultado
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun mostrar-resultado (result)
  (format t "~%===== RESULTADO =====~%")
  (if (null result)
      (format t "Nenhum resultado (algoritmo ainda não implementado).~%")
      (format t "Resultado recebido: ~a~%" result)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Menu principal
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun mostrar-menu ()
  (format t "~%===== Menu do Solitário =====~%")
  (format t "1 - Ver tabuleiro de um problema~%")
  (format t "2 - Resolver com BFS (placeholder)~%")
  (format t "3 - Resolver com DFS (placeholder)~%")
  (format t "4 - Resolver com A*  (placeholder)~%")
  (format t "5 - Sair~%")
  (format t "Escolha uma opção: "))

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
         (format t "~%Opção inválida.~%"))))))

