;;;; projeto.lisp
;;;; Exemplo de interação com o utilizador sem lógica de puzzle ainda

(defun mostrar-menu ()
  "Mostra o menu principal para o utilizador."
  (format t "~%===== Menu do Solitário =====~%")
  (format t "1 - Ver tabuleiro inicial~%")
  (format t "2 - Escolher algoritmo de busca~%")
  (format t "3 - Sair~%")
  (format t "Escolha uma opção: "))

(defun mostrar-tabuleiro-exemplo ()
  "Mostra um tabuleiro de exemplo."
  (format t "~%Tabuleiro inicial de exemplo:~%")
  (format t "1 1 1~%")
  (format t "1 0 1~%")
  (format t "1 1 1~%"))

(defun escolher-algoritmo-simples ()
  "Menu de escolha de algoritmo sem chamar funções reais."
  (format t "~%Escolha o algoritmo de busca:~%")
  (format t "1 - BFS (Largura Primeiro)~%")
  (format t "2 - DFS (Profundidade Primeiro)~%")
  (format t "3 - A*~%")
  (format t "Digite a opção: ")
  (let ((opcao (read)))
    (cond
      ((= opcao 1) (format t "Você escolheu BFS.~%"))
      ((= opcao 2) (format t "Você escolheu DFS.~%"))
      ((= opcao 3) (format t "Você escolheu A*.~%"))
      (t (format t "Opção inválida.~%")))))

(defun main-simples ()
  "Loop de interação com o utilizador."
  (loop
     (mostrar-menu)
     (let ((opcao (read)))
       (cond
         ((= opcao 1) (mostrar-tabuleiro-exemplo))
         ((= opcao 2) (escolher-algoritmo-simples))
         ((= opcao 3) (format t "Saindo...~%") (return))
         (t (format t "Opção inválida. Tente novamente.~%"))))))
