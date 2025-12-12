;;;; projeto.lisp - Interface principal

;; Ajusta limites de memória e stack para evitar overflow
#+lispworks
(progn
  ;; Desativa comportamento padrão de overflow (permite mais controle)
  (setf sys::*stack-overflow-behaviour* nil)
  ;; Define tamanho máximo da stack LISP (10MB)
  (setf sys::*max-lisp-stack-size* 10000000)
  ;; Reserva espaço no heap (500MB) para alocação dinâmica
  (setf system::*heap-reserve* 500000000))

;; ============================================================================
;; DEFINIÇÃO DOS PROBLEMAS
;; ============================================================================
(defparameter *problemas*
  '(
    ;; Problema A 
    ((nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil)
     (0 0 0 0 0 0 0)
     (0 0 0 0 0 0 0)
     (0 0 0 0 1 1 0)
     (nil nil 0 1 0 nil nil)
     (nil nil 0 0 0 nil nil))

    ;; Problema B 
    ((nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil)
     (0 0 0 0 0 0 0)
     (0 0 0 1 0 0 0)
     (0 0 0 1 1 1 0)
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil))

    ;; Problema C 
    ((nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil)
     (0 0 0 0 1 0 0)
     (0 0 0 0 1 1 0)
     (0 0 0 1 1 1 0)
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil))

    ;; Problema D 
    ((nil nil 0 0 0 nil nil)
     (nil nil 0 0 1 nil nil)
     (0 0 0 0 1 1 0)
     (0 0 0 0 1 1 1)
     (0 0 0 1 1 1 1)
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil))

    ;; Problema E 
    ((nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil)
     (0 0 0 1 1 1 1)
     (0 0 0 0 1 1 1)
     (0 0 0 1 1 1 1)
     (nil nil 0 0 0 nil nil)
     (nil nil 0 0 0 nil nil))

    ;; Problema F
    ((nil nil 1 1 1 nil nil)
     (nil nil 1 1 1 nil nil)
     (1 1 1 1 1 1 1)
     (1 1 1 0 1 1 1)
     (1 1 1 1 1 1 1)
     (nil nil 1 1 1 nil nil)
     (nil nil 1 1 1 nil nil))
  ))

;;; Cálcula métricas de desempenho dos algoritmos

;; Calcula penetrância do algoritmo
(defun calcular-penetrancia (profundidade gerados)
  "Penetrância = profundidade / nós gerados"
  (cond
    ((zerop gerados) 0.0)      ; Se não gerou nós, retorna 0
    ((zerop profundidade) 0.0)  ; Se profundidade é 0, retorna 0
    (t (/ profundidade gerados 1.0))))

;; Calcula fator de ramificação médio
(defun calcular-fator-ramificacao (gerados expandidos)
  "Fator de ramificação médio: (gerados - 1) / expandidos"
  (if (zerop expandidos)
      0.0
      (/ (- gerados 1) expandidos 1.0)))

;; Calcula comprimento do caminho 
(defun comprimento-caminho (caminho)
  "Retorna o comprimento do caminho (número de ações, excluindo estado inicial)."
  (if (or (null caminho) (not (listp caminho)))
      0
      (max 0 (1- (length caminho)))))

;; Escrita de resultados no ficheiro resultados.txt no Desktop
(defun escrever-resultado-ficheiro (nome-problema algoritmo resultado caminho tempo)
  (let* ((filepath (obter-desktop-path))
         ;; Extrai valores do resultado
         (gerados (or (getf resultado :gerados) (getf resultado :generated) 0))
         (expandidos (or (getf resultado :expandidos) (getf resultado :expanded) 0))
         (profundidade (comprimento-caminho caminho))
         ;; Calcula métricas
         (penetrancia (if (and profundidade (> gerados 0))
                         (calcular-penetrancia profundidade gerados)
                         0.0))
         (fator-ram (calcular-fator-ramificacao gerados expandidos)))
    
    ;; Abre ficheiro
    (with-open-file (stream filepath :direction :output :if-exists :append :if-does-not-exist :create)
      (format stream "~%========================================~%")
      (format stream "Problema: ~a~%" nome-problema)
      (format stream "Algoritmo: ~a~%" algoritmo)
      (format stream "========================================~%")
      ;; Se encontrou solução, mostra métricas completas
      (if caminho
          (progn
            (format stream "Solucao encontrada: SIM~%")
            (format stream "Profundidade da solucao: ~a~%" profundidade)
            (format stream "Nos gerados: ~a~%" gerados)
            (format stream "Nos expandidos: ~a~%" expandidos)
            (format stream "Penetrancia: ~,6f~%" penetrancia)
            (format stream "Fator de ramificacao medio: ~,6f~%" fator-ram)
            (format stream "Tempo de execucao: ~,6f segundos~%" tempo)
            (format stream "~%Caminho da solucao:~%")
            (dolist (passo caminho)
              (format stream "  Acao: ~a~%" (car passo))))
          ;; Se não encontrou solução, mostra apenas básico
          (progn
            (format stream "Solucao encontrada: NAO~%")
            (format stream "Nos gerados: ~a~%" gerados)
            (format stream "Nos expandidos: ~a~%" expandidos)
            (format stream "Tempo de execucao: ~,6f segundos~%" tempo)))
      (format stream "========================================~%~%"))))


;; Retorna o caminho completo para resultados.txt no Desktop do utilizador
(defun obter-desktop-path ()
  (let ((home (or #+lispworks (lispworks:environment-variable "HOME")  
                  #+windows (getenv "USERPROFILE")                     
                  (namestring (user-homedir-pathname)))))              
    (if home
        (concatenate 'string (string-right-trim '(#\/ #\\) home)
                     #+windows "\\Desktop\\resultados.txt"    
                     #-windows "/Desktop/resultados.txt")     
        "resultados.txt"))) 

;; Interface para escolher problema
(defun escolher-problema ()
  (format t "~%Escolha um problema (1 - ~a): " (length *problemas*))
  (let ((idx (1- (read)))) ; Ajusta para índice 0-based
    (if (and (>= idx 0) (< idx (length *problemas*)))
        (values (nth idx *problemas*) 
                (format nil "Problema ~a" (code-char (+ 65 idx)))) ;
        (progn
          (format t "Indice invalido, escolhendo problema 1.~%")
          (values (first *problemas*) "Problema A")))))

;; Imprime o tabuleiro na consola formatado
(defun imprimir-tabuleiro (tab)
  (format t "~%")
  (dotimes (i (length tab)) ; Linha
    (dotimes (j (length (nth i tab))) ; Coluna
      (let ((c (nth j (nth i tab))))
        (format t "~a " (cond ((null c) " ")  
                             ((= c 0) "0")     
                             ((= c 1) "1")    
                             (t "?")))))       
    (format t "~%"))
  (format t "~%"))

;; Verifica se um nó é solução (objetivo do jogo)
(defun solucao-no-p (no)
  (objetivo-p (no-estado no)))

;; Gera sucessores de um nó (estados seguintes possíveis)
(defun sucessores-para-no (no operadores algoritmo &optional profundidade-max)
  (declare (ignore operadores)) 
  (if (and (eq algoritmo 'dfs) profundidade-max (>= (no-g no) profundidade-max))
      nil ; 
      (let ((sucessores (sucessores (no-estado no)))) ; Chama função do puzzle.lisp
        ;; Mapeia cada movimento para um novo nó
        (mapcar #'(lambda (s)
                    (criar-no (fourth s)              ; novo estado
                             no                        ; nó pai
                             (list (first s) (second s) (third s)) ; ação
                             (1+ (no-g no))))          ; custo g+1
                sucessores))))

;; Executa BFS (Breadth-First Search) num problema
(defun executar-bfs (tab nome-problema)
  (format t "~%Executando BFS...~%")
  (let* ((no-inicial (criar-no tab)) ; Cria nó inicial a partir do tabuleiro
         (resultado (bfs no-inicial #'solucao-no-p #'sucessores-para-no nil))
         (solucao (getf resultado :solucao))     
         (tempo (getf resultado :tempo))         
         (caminho (if solucao (reconstruir-caminho solucao) nil)))
    ;; Mostra resultado 
    (if solucao
        (format t "Solucao encontrada com BFS! (~a passos)~%" (comprimento-caminho caminho))
        (format t "Nenhuma solucao encontrada com BFS.~%"))
    ;; Grava resultados no ficheiro
    (escrever-resultado-ficheiro nome-problema "BFS" resultado caminho tempo)
    caminho)) 

;; Executa DFS (Depth-First Search) num problema
(defun executar-dfs (tab nome-problema &optional (prof-max 32)); limite de profundidade para evitar caminhos infinitos
  (format t "~%Executando DFS (profundidade maxima: ~a)...~%" prof-max)
  (let* ((no-inicial (criar-no tab))
         (resultado (dfs no-inicial #'solucao-no-p #'sucessores-para-no nil prof-max))
         (solucao (getf resultado :solucao))
         (tempo (getf resultado :tempo))
         (caminho (if solucao (reconstruir-caminho solucao) nil)))
    (if solucao
        (format t "Solucao encontrada com DFS! (~a passos)~%" (comprimento-caminho caminho))
        (format t "Nenhuma solucao encontrada com DFS.~%"))
    (escrever-resultado-ficheiro nome-problema (format nil "DFS (prof-max=~a)" prof-max) resultado caminho tempo)
    caminho))

;; Executa A* (A-Star) 
(defun executar-astar (tab nome-problema)
  ;; Menu de escolha de heurística
  (format t "~%Escolha a heuristica:~%")
  (format t "1 - Heuristica base (1/(o(x)+1)) - fornecida no enunciado~%")
  (format t "2 - Heuristica pinos isolados - desenvolvida (melhor para problemas complexos)~%")
  (format t "3 - Heuristica pinos-menos-1 (admissivel)~%")
  (format t "Escolha: ")
  (let ((tipo-heuristica (read)))
    (if (or (= tipo-heuristica 1) (= tipo-heuristica 2) (= tipo-heuristica 3))
        (let* ((resultado (astar-search tab tipo-heuristica)) 
               (caminho (getf resultado :path))
               (tempo (getf resultado :tempo)))
          (if (getf resultado :found-p)
              (format t "~%Solucao encontrada com A* (heuristica ~a)! (~a passos)~%" 
                      tipo-heuristica (comprimento-caminho caminho))
              (format t "~%Nenhuma solucao encontrada com A*.~%"))
          (escrever-resultado-ficheiro nome-problema (format nil "A* (heuristica ~a)" tipo-heuristica)
                                      resultado caminho tempo)
          caminho)
        ;; Escolha inválida: usa heurística 1 por default
        (progn
          (format t "~%Tipo de heuristica invalido. Usando heuristica base.~%")
          (let* ((resultado (astar-search tab 1))
                 (caminho (getf resultado :path))
                 (tempo (getf resultado :tempo)))
            (if (getf resultado :found-p)
                (format t "~%Solucao encontrada com A*! (~a passos)~%" (comprimento-caminho caminho))
                (format t "~%Nenhuma solucao encontrada com A*.~%"))
            (escrever-resultado-ficheiro nome-problema "A* (heuristica 1)" resultado caminho tempo)
            caminho)))))

;; Executa IDA* 
(defun executar-ida* (tab nome-problema)
  (format t "~%=== AVISO: IDA* pode demorar muito para problemas complexos ===~%")
  (format t "Escolha a heuristica:~%")
  (format t "1 - Heuristica base (1/(o(x)+1)) - fornecida no enunciado~%")
  (format t "2 - Heuristica pinos isolados - desenvolvida (melhor para problemas complexos)~%")
  (format t "Escolha: ")
  (let ((tipo-heuristica (read)))
    (format t "~%Ativar logging? (s/n): ")
    (let* ((resposta (read-line))
           (logging (or (string-equal resposta "s") (string-equal resposta "sim")
                        (string-equal resposta "y") (string-equal resposta "yes"))))
      (if (or (= tipo-heuristica 1) (= tipo-heuristica 2))
          (let* ((resultado (ida-star-search-optimized tab tipo-heuristica most-positive-fixnum logging))
                 (caminho (getf resultado :path))
                 (tempo (getf resultado :tempo)))
            (if (getf resultado :found-p)
                (format t "~%Solucao encontrada com IDA* (heuristica ~a)! (~a passos)~%" 
                        tipo-heuristica (comprimento-caminho caminho))
                (format t "~%Nenhuma solucao encontrada com IDA*.~%"))
            (escrever-resultado-ficheiro nome-problema (format nil "IDA* (heuristica ~a)" tipo-heuristica)
                                        resultado caminho tempo)
            caminho)
          ;; Heurística inválida: usa 1 por padrão
          (progn
            (format t "~%Tipo de heuristica invalido. Usando heuristica base.~%")
            (let* ((resultado (ida-star-search-optimized tab 1 most-positive-fixnum logging))
                   (caminho (getf resultado :path))
                   (tempo (getf resultado :tempo)))
              (if (getf resultado :found-p)
                  (format t "~%Solucao encontrada com IDA*! (~a passos)~%" (comprimento-caminho caminho))
                  (format t "~%Nenhuma solucao encontrada com IDA*.~%"))
              (escrever-resultado-ficheiro nome-problema "IDA* (heuristica 1)" resultado caminho tempo)
              caminho))))))

;; Mostra o resultado de uma execução na consola
(defun mostrar-resultado (result)
  (format t "~%===== RESULTADO =====~%")
  (if (null result)
      (format t "Nenhum resultado encontrado.~%")
      (progn
        (format t "Solucao encontrada com ~a passos:~%" (comprimento-caminho result))
        (dolist (passo result)
          (let ((acao (car passo))     ; Ação executada
                (estado (cdr passo)))  ; Estado resultante
            (format t "~%Acao: ~a~%" acao)
            (imprimir-tabuleiro estado))))))

;; Mostra menu de opções ao utilizador
(defun mostrar-menu ()
  (format t "~%===== Menu do Solitario =====~%")
  (format t "1 - Ver tabuleiro de um problema~%")
  (format t "2 - Resolver com BFS~%")
  (format t "3 - Resolver com DFS~%")
  (format t "4 - Resolver com A*~%")
  (format t "5 - Resolver com IDA*~%")
  (format t "6 - Sair~%")
  (format t "Escolha uma opcao: "))

(defun main ()
  (format t "~%=== Solitario - IA 2025/2026 ===~%")
  (format t "Resultados serao guardados em: ~a~%~%" (obter-desktop-path))
  (loop
    (mostrar-menu)
    (let ((op (read))) ; Lê opção do utilizador
      (cond
        ;; Opção 1: Ver tabuleiro
        ((= op 1)
         (multiple-value-bind (tab nome) (escolher-problema)
           (format t "~%~a:~%" nome)
           (imprimir-tabuleiro tab)))
        
        ;; Opção 2: Resolver com BFS
        ((= op 2)
         (multiple-value-bind (tab nome) (escolher-problema)
           (mostrar-resultado (executar-bfs tab nome))))
        
        ;; Opção 3: Resolver com DFS (pede profundidade)
        ((= op 3)
         (multiple-value-bind (tab nome) (escolher-problema)
           (format t "Profundidade maxima (default 32): ")
           (let ((prof (read)))
             (mostrar-resultado (executar-dfs tab nome prof)))))
        
        ;; Opção 4: Resolver com A*
        ((= op 4)
         (multiple-value-bind (tab nome) (escolher-problema)
           (mostrar-resultado (executar-astar tab nome))))
        
        ;; Opção 5: Resolver com IDA*
        ((= op 5)
         (multiple-value-bind (tab nome) (escolher-problema)
           (mostrar-resultado (executar-ida* tab nome))))
        
        ;; Opção 6: Sair do programa
        ((= op 6)
         (format t "~%Saindo...~%")
         (format t "Resultados guardados em: ~a~%" (obter-desktop-path))
         (return)) ; Sai do loop
        
        ;; Opção inválida
        (t (format t "~%Opcao invalida.~%"))))))
