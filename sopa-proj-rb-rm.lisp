;;;; puzzle.lisp
;;;; Implementação específica do problema do Solitário

;;; Representação do tabuleiro
(defun tabuleiro-inicial ()
  "Retorna o tabuleiro inicial padrão do Solitário"
  '((nil nil 1 1 1 nil nil)
    (nil nil 1 1 1 nil nil)
    (1 1 1 1 1 1 1)
    (1 1 1 0 1 1 1)
    (1 1 1 1 1 1 1)
    (nil nil 1 1 1 nil nil)
    (nil nil 1 1 1 nil nil)))

(defun tabuleiro-teste (problema)
  "Retorna tabuleiros de teste A-F"
  (cond
    ((eq problema 'A)
     '((nil nil 0 0 0 nil nil)
       (nil nil 0 0 0 nil nil)
       (0 0 0 0 0 0 0)
       (0 0 0 0 0 0 0)
       (0 0 0 0 1 1 0)
       (nil nil 0 1 0 nil nil)
       (nil nil 0 0 0 nil nil)))
    ((eq problema 'B)
     '((nil nil 0 0 0 nil nil)
       (nil nil 0 0 0 nil nil)
       (0 0 0 0 0 0 0)
       (0 0 0 1 0 0 0)
       (0 0 0 1 1 1 0)
       (nil nil 0 0 0 nil nil)
       (nil nil 0 0 0 nil nil)))
    ((eq problema 'C)
     '((nil nil 0 0 0 nil nil)
       (nil nil 0 0 0 nil nil)
       (0 0 0 0 1 0 0)
       (0 0 0 0 1 1 0)
       (0 0 0 1 1 1 0)
       (nil nil 0 0 0 nil nil)
       (nil nil 0 0 0 nil nil)))
    ((eq problema 'D)
     '((nil nil 0 0 0 nil nil)
       (nil nil 0 0 1 nil nil)
       (0 0 0 0 1 1 0)
       (0 0 0 0 1 1 1)
       (0 0 0 1 1 1 1)
       (nil nil 0 0 0 nil nil)
       (nil nil 0 0 0 nil nil)))
    ((eq problema 'E)
     '((nil nil 0 0 0 nil nil)
       (nil nil 0 0 0 nil nil)
       (0 0 0 1 1 1 1)
       (0 0 0 0 1 1 1)
       (0 0 0 1 1 1 1)
       (nil nil 0 0 0 nil nil)
       (nil nil 0 0 0 nil nil)))
    ((eq problema 'F)
     '((nil nil 1 1 1 nil nil)
       (nil nil 1 1 1 nil nil)
       (1 1 1 1 1 1 1)
       (1 1 1 0 1 1 1)
       (1 1 1 1 1 1 1)
       (nil nil 1 1 1 nil nil)
       (nil nil 1 1 1 nil nil)))
    (t (tabuleiro-inicial))))

;;; Acesso ao tabuleiro
(defun linha (i tabuleiro)
  (nth i tabuleiro))

(defun celula (linha coluna tabuleiro)
  (nth coluna (linha linha tabuleiro)))

(defun substituir-posicao (i lista valor)
  (cond
    ((null lista) nil)
    ((= i 0) (cons valor (cdr lista)))
    (t (cons (car lista) (substituir-posicao (1- i) (cdr lista) valor)))))

(defun substituir-celula (linha coluna tabuleiro valor)
  (let ((nova-linha (substituir-posicao coluna (linha linha tabuleiro) valor)))
    (substituir-posicao linha tabuleiro nova-linha)))

;;; Validação
(defun posicao-valida-p (linha coluna)
  (and (>= linha 0) (< linha 7)
       (>= coluna 0) (< coluna 7)
       (not (or (and (< linha 2) (or (< coluna 2) (> coluna 4)))
                (and (>= linha 5) (or (< coluna 2) (> coluna 4)))))))

(defun movimento-valido-p (linha coluna dir tabuleiro)
  (let* ((origem (celula linha coluna tabuleiro))
         (coords (cond
                   ((eq dir 'cd) (list linha (+ coluna 1) linha (+ coluna 2)))
                   ((eq dir 'ce) (list linha (- coluna 1) linha (- coluna 2)))
                   ((eq dir 'cb) (list (+ linha 1) coluna (+ linha 2) coluna))
                   ((eq dir 'cc) (list (- linha 1) coluna (- linha 2) coluna))
                   (t nil))))
    (when coords
      (let ((meio-linha (first coords))
            (meio-coluna (second coords))
            (dest-linha (third coords))
            (dest-coluna (fourth coords)))
        (and (equal origem 1)
             (posicao-valida-p meio-linha meio-coluna)
             (posicao-valida-p dest-linha dest-coluna)
             (equal (celula meio-linha meio-coluna tabuleiro) 1)
             (equal (celula dest-linha dest-coluna tabuleiro) 0))))))

;;; Operadores
(defun aplicar-movimento (linha coluna dir tabuleiro)
  (when (movimento-valido-p linha coluna dir tabuleiro)
    (let* ((coords (cond
                     ((eq dir 'cd) (list linha (+ coluna 1) linha (+ coluna 2)))
                     ((eq dir 'ce) (list linha (- coluna 1) linha (- coluna 2)))
                     ((eq dir 'cb) (list (+ linha 1) coluna (+ linha 2) coluna))
                     ((eq dir 'cc) (list (- linha 1) coluna (- linha 2) coluna))))
           (meio-linha (first coords))
           (meio-coluna (second coords))
           (dest-linha (third coords))
           (dest-coluna (fourth coords))
           (tab1 (substituir-celula linha coluna tabuleiro 0))
           (tab2 (substituir-celula meio-linha meio-coluna tab1 0))
           (tab3 (substituir-celula dest-linha dest-coluna tab2 1)))
      tab3)))

(defun operadores-aplicaveis (tabuleiro)
  (let ((resultado nil))
    (dotimes (linha 7)
      (dotimes (coluna 7)
        (dolist (dir '(cd ce cc cb))
          (when (movimento-valido-p linha coluna dir tabuleiro)
            (push (list dir linha coluna) resultado)))))
    (reverse resultado)))

(defun aplicar-operador (operador tabuleiro)
  (let ((dir (first operador))
        (linha (second operador))
        (coluna (third operador)))
    (aplicar-movimento linha coluna dir tabuleiro)))

;;; Objetivo
(defun contar-pecas (tabuleiro)
  (apply #'+ (mapcar (lambda (linha)
                       (count 1 linha))
                     tabuleiro)))

(defun solucao-p (tabuleiro)
  (= (contar-pecas tabuleiro) 1))

(defun pecas-moveis (tabuleiro)
  (let ((count 0))
    (dotimes (linha 7)
      (dotimes (coluna 7)
        (when (equal (celula linha coluna tabuleiro) 1)
          (when (or (movimento-valido-p linha coluna 'cd tabuleiro)
                    (movimento-valido-p linha coluna 'ce tabuleiro)
                    (movimento-valido-p linha coluna 'cc tabuleiro)
                    (movimento-valido-p linha coluna 'cb tabuleiro))
            (incf count)))))
    count))

;;; Heurísticas
(defun heuristica-base (tabuleiro)
  (let ((moveis (pecas-moveis tabuleiro)))
    (/ 1.0 (+ moveis 1))))

(defun heuristica-melhorada (tabuleiro)
  (let* ((num-pecas (contar-pecas tabuleiro))
         (moveis (pecas-moveis tabuleiro))
         (pecas-centrais (+ (if (equal (celula 3 3 tabuleiro) 1) 1 0)
                           (if (equal (celula 3 4 tabuleiro) 1) 1 0)
                           (if (equal (celula 4 3 tabuleiro) 1) 1 0)
                           (if (equal (celula 4 4 tabuleiro) 1) 1 0))))
    (+ (* 0.5 (- 32 num-pecas))
       (* 0.3 (/ 1.0 (+ moveis 1)))
       (* 0.2 pecas-centrais))))

;;; Visualização
(defun mostrar-tabuleiro (tabuleiro)
  (format t "~%  1 2 3 4 5 6 7~%")
  (dotimes (i 7)
    (format t "~a " (+ i 1))
    (dolist (celula (linha i tabuleiro))
      (format t "~a " (cond
                        ((null celula) " ")
                        ((= celula 0) "○")
                        ((= celula 1) "●"))))
    (format t "~%")))

(defun operador-para-string (operador)
  (let ((dir (first operador))
        (linha (+ (second operador) 1))
        (coluna (+ (third operador) 1)))
    (format nil "(~a ~a ~a)" dir linha coluna)))



;;;; procura.lisp
;;;; Algoritmos de procura (BFS, DFS, A*)

;;; Estrutura de nó
(defstruct no
  estado
  pai
  operador
  profundidade
  custo
  heuristica)

(defun criar-no (estado &key (pai nil) (operador nil) (profundidade 0) (custo 0) (heuristica 0))
  (make-no :estado estado
           :pai pai
           :operador operador
           :profundidade profundidade
           :custo custo
           :heuristica heuristica))

;;; Auxiliares
(defun no-f (no)
  (+ (no-custo no) (no-heuristica no)))

(defun estado-igual-p (estado1 estado2)
  (equal estado1 estado2))

(defun estado-visitado-p (estado lista-fechados)
  (member estado lista-fechados :test #'estado-igual-p))

(defun recuperar-caminho (no)
  (labels ((rec (n acc)
             (if (null n)
                 acc
                 (rec (no-pai n) (cons n acc)))))
    (rec no nil)))

(defun caminho-operadores (caminho)
  (mapcar #'no-operador (cdr caminho)))

;;; Sucessores
(defun gerar-sucessores (no operadores-fn aplicar-fn)
  (let ((operadores (funcall operadores-fn (no-estado no)))
        (sucessores nil))
    (dolist (op operadores)
      (let ((novo-estado (funcall aplicar-fn op (no-estado no))))
        (when novo-estado
          (push (criar-no novo-estado
                         :pai no
                         :operador op
                         :profundidade (1+ (no-profundidade no))
                         :custo (1+ (no-custo no)))
                sucessores))))
    (reverse sucessores)))

;;; BFS
(defun bfs (estado-inicial objetivo-fn operadores-fn aplicar-fn &optional (max-nos 10000))
  (let ((inicio (get-internal-real-time))
        (nos-gerados 1)
        (nos-expandidos 0)
        (abertos (list (criar-no estado-inicial)))
        (fechados nil))
    
    (loop while (and abertos (< nos-expandidos max-nos)) do
      (let ((no-atual (pop abertos)))
        (incf nos-expandidos)
        
        (when (funcall objetivo-fn (no-estado no-atual))
          (let ((tempo (/ (- (get-internal-real-time) inicio) 
                         internal-time-units-per-second)))
            (return-from bfs 
              (list :solucao (recuperar-caminho no-atual)
                    :nos-gerados nos-gerados
                    :nos-expandidos nos-expandidos
                    :tempo tempo))))
        
        (push (no-estado no-atual) fechados)
        
        (let ((sucessores (gerar-sucessores no-atual operadores-fn aplicar-fn)))
          (dolist (suc sucessores)
            (unless (or (estado-visitado-p (no-estado suc) fechados)
                       (member (no-estado suc) abertos 
                              :key #'no-estado 
                              :test #'estado-igual-p))
              (incf nos-gerados)
              (setf abertos (append abertos (list suc))))))))
    
    (let ((tempo (/ (- (get-internal-real-time) inicio) 
                   internal-time-units-per-second)))
      (list :solucao nil
            :nos-gerados nos-gerados
            :nos-expandidos nos-expandidos
            :tempo tempo))))

;;; DFS
(defun dfs (estado-inicial objetivo-fn operadores-fn aplicar-fn 
            &optional (profundidade-maxima 20) (max-nos 10000))
  (let ((inicio (get-internal-real-time))
        (nos-gerados 1)
        (nos-expandidos 0)
        (abertos (list (criar-no estado-inicial)))
        (fechados nil))
    
    (loop while (and abertos (< nos-expandidos max-nos)) do
      (let ((no-atual (pop abertos)))
        
        (when (<= (no-profundidade no-atual) profundidade-maxima)
          (incf nos-expandidos)
          
          (when (funcall objetivo-fn (no-estado no-atual))
            (let ((tempo (/ (- (get-internal-real-time) inicio) 
                           internal-time-units-per-second)))
              (return-from dfs 
                (list :solucao (recuperar-caminho no-atual)
                      :nos-gerados nos-gerados
                      :nos-expandidos nos-expandidos
                      :tempo tempo))))
          
          (push (no-estado no-atual) fechados)
          
          (let ((sucessores (gerar-sucessores no-atual operadores-fn aplicar-fn)))
            (dolist (suc (reverse sucessores))
              (unless (estado-visitado-p (no-estado suc) fechados)
                (incf nos-gerados)
                (push suc abertos)))))))
    
    (let ((tempo (/ (- (get-internal-real-time) inicio) 
                   internal-time-units-per-second)))
      (list :solucao nil
            :nos-gerados nos-gerados
            :nos-expandidos nos-expandidos
            :tempo tempo))))

;;; A*
(defun inserir-ordenado (no lista)
  (cond
    ((null lista) (list no))
    ((<= (no-f no) (no-f (car lista)))
     (cons no lista))
    (t (cons (car lista) (inserir-ordenado no (cdr lista))))))

(defun a-estrela (estado-inicial objetivo-fn operadores-fn aplicar-fn heuristica-fn 
                  &optional (max-nos 50000))
  (let ((inicio (get-internal-real-time))
        (nos-gerados 1)
        (nos-expandidos 0)
        (no-inicial (criar-no estado-inicial 
                             :heuristica (funcall heuristica-fn estado-inicial)))
        (abertos (list no-inicial))
        (fechados nil))
    
    (loop while (and abertos (< nos-expandidos max-nos)) do
      (let ((no-atual (pop abertos)))
        (incf nos-expandidos)
        
        (when (funcall objetivo-fn (no-estado no-atual))
          (let ((tempo (/ (- (get-internal-real-time) inicio) 
                         internal-time-units-per-second)))
            (return-from a-estrela 
              (list :solucao (recuperar-caminho no-atual)
                    :nos-gerados nos-gerados
                    :nos-expandidos nos-expandidos
                    :tempo tempo))))
        
        (push (no-estado no-atual) fechados)
        
        (let ((sucessores (gerar-sucessores no-atual operadores-fn aplicar-fn)))
          (dolist (suc sucessores)
            (unless (estado-visitado-p (no-estado suc) fechados)
              (setf (no-heuristica suc) (funcall heuristica-fn (no-estado suc)))
              
              (let ((existente (find (no-estado suc) abertos 
                                    :key #'no-estado 
                                    :test #'estado-igual-p)))
                (cond
                  ((null existente)
                   (incf nos-gerados)
                   (setf abertos (inserir-ordenado suc abertos)))
                  ((< (no-custo suc) (no-custo existente))
                   (setf abertos (remove existente abertos))
                   (setf abertos (inserir-ordenado suc abertos))))))))))
    
    (let ((tempo (/ (- (get-internal-real-time) inicio) 
                   internal-time-units-per-second)))
      (list :solucao nil
            :nos-gerados nos-gerados
            :nos-expandidos nos-expandidos
            :tempo tempo))))

;;; Estatísticas
(defun fator-ramificacao (nos-gerados profundidade)
  (if (= profundidade 0)
      0
      (expt nos-gerados (/ 1.0 profundidade))))

(defun penetrancia (profundidade nos-gerados)
  (if (= nos-gerados 0)
      0
      (/ profundidade (float nos-gerados))))


;;;; projeto.lisp
;;;; Interface e coordenação

(defun carregar-projeto ()
  "Carrega todos os ficheiros"
  (load "puzzle.lisp")
  (load "procura.lisp")
  (format t "~%Projeto carregado!~%"))

(defun resolver-simples (problema algoritmo)
  "Resolve um problema de forma simples
   problema: 'A 'B 'C 'D 'E 'F
   algoritmo: 'BFS 'DFS 'A*-BASE 'A*-MELHORADA"
  (let ((estado (tabuleiro-teste problema)))
    (format t "~%Resolvendo Problema ~a com ~a...~%" problema algoritmo)
    (mostrar-tabuleiro estado)
    
    (let ((resultado
           (case algoritmo
             (BFS (bfs estado #'solucao-p #'operadores-aplicaveis #'aplicar-operador))
             (DFS (dfs estado #'solucao-p #'operadores-aplicaveis #'aplicar-operador 20))
             (A*-BASE (a-estrela estado #'solucao-p #'operadores-aplicaveis 
                                #'aplicar-operador #'heuristica-base))
             (A*-MELHORADA (a-estrela estado #'solucao-p #'operadores-aplicaveis 
                                     #'aplicar-operador #'heuristica-melhorada))
             (t (format t "Algoritmo inválido!~%")))))
      
      (when resultado
        (let ((solucao (getf resultado :solucao))
              (nos-gerados (getf resultado :nos-gerados))
              (nos-expandidos (getf resultado :nos-expandidos))
              (tempo (getf resultado :tempo)))
          
          (if solucao
              (let* ((profundidade (no-profundidade (car (last solucao))))
                     (caminho-ops (caminho-operadores solucao)))
                (format t "~%========== SOLUÇÃO ==========~%")
                (format t "Profundidade: ~a movimentos~%" profundidade)
                (format t "Nós gerados: ~a~%" nos-gerados)
                (format t "Nós expandidos: ~a~%" nos-expandidos)
                (format t "Tempo: ~,3f segundos~%" tempo)
                (format t "~%Movimentos:~%")
                (dolist (op caminho-ops)
                  (format t "  ~a~%" (operador-para-string op)))
                (format t "~%Estado final:~%")
                (mostrar-tabuleiro (no-estado (car (last solucao)))))
              (format t "~%Solução não encontrada!~%")))))))

(defun testar-todos ()
  "Testa todos os problemas com todos os algoritmos"
  (dolist (prob '(A B C D E))
    (dolist (alg '(BFS DFS A*-BASE A*-MELHORADA))
      (format t "~%~%=================================~%")
      (resolver-simples prob alg)
      (format t "=================================~%"))))

