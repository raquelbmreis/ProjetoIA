;;; procura.lisp - Algoritmos de Procura

;;; ----------------------------------------------------------------------------------------------------
;;; Estrutura de Nó
;;; ----------------------------------------------------------------------------------------------------

(defstruct no
  estado   ; estado: lista de listas
  pai      ; nó pai (ou nil)
  acao     ; ação que gerou este nó (lista: (op row col))
  g        ; custo desde o inicial
  h        ; heurística
  f)       ; g + h

;;; ----------------------------------------------------------------------------------------------------
;;; Funções Auxiliares de Algoritmos 
;;; ----------------------------------------------------------------------------------------------------

(defun abertos-bfs (fila-abertos lista-sucessores)
  "Ordenação para BFS: sucessores adicionados no FIM (FIFO)."
  (append fila-abertos lista-sucessores))

(defun abertos-dfs (fila-abertos lista-sucessores)
  "Ordenação para DFS: sucessores adicionados no INÍCIO (LIFO)."
  (append lista-sucessores fila-abertos))

(defun no-existe-na-lista (no lista)
  "Verifica se existe um nó na lista com o mesmo estado."
  (let ((estado-alvo (no-estado no)))
    (some #'(lambda (n) (equal estado-alvo (no-estado n)))
          lista)))

;;; ----------------------------------------------------------------------------------------------------
;;; Algoritmos de Procura (BFS, DFS) 
;;; ----------------------------------------------------------------------------------------------------

(defun bfs (no-inicial solucaop func-sucessores operadores 
            &optional (fila-abertos (list no-inicial)) (lista-fechados nil))
  "Algoritmo de Procura na Largura (Breadth-First Search)."
  (cond
    ((null fila-abertos) nil)
    ((funcall solucaop (car fila-abertos)) (car fila-abertos))
    (t (let* ((no-atual (car fila-abertos))
              (fila-restante (cdr fila-abertos))
              (novos-sucessores (funcall func-sucessores no-atual operadores 'bfs))
              (sucessores-nao-fechados 
               (remove-if #'(lambda (s) (no-existe-na-lista s lista-fechados)) 
                          novos-sucessores)))
         (bfs no-inicial solucaop func-sucessores operadores 
              (abertos-bfs fila-restante sucessores-nao-fechados)
              (cons no-atual lista-fechados))))))

(defun dfs (no-inicial solucaop func-sucessores operadores profundidade-max
            &optional (fila-abertos (list no-inicial)) (lista-fechados nil))
  "Algoritmo de Procura na Profundidade (Depth-First Search)."
  (cond
    ((null fila-abertos) nil)
    ((funcall solucaop (car fila-abertos)) (car fila-abertos))
    (t (let* ((no-atual (car fila-abertos))
              (fila-restante (cdr fila-abertos))
              (novos-sucessores (funcall func-sucessores no-atual operadores 'dfs profundidade-max))
              (sucessores-nao-fechados 
               (remove-if #'(lambda (s) (no-existe-na-lista s lista-fechados))
                          novos-sucessores)))
         (dfs no-inicial solucaop func-sucessores operadores profundidade-max
              (abertos-dfs fila-restante sucessores-nao-fechados)
              (cons no-atual lista-fechados))))))

;;; ----------------------------------------------------------------------------------------------------
;;; A* - Implementação
;;; ----------------------------------------------------------------------------------------------------

(defun heuristica-pecas (estado)
  "Heurística admissível: número mínimo de movimentos restantes = pinos - 1."
  (max 0 (1- (count-ones estado))))

(defun criar-no (estado &optional (pai nil) (acao nil) (g 0))
  "Cria struct `no` preenchida com g, h, f."
  (let ((h (heuristica-pecas estado)))
    (make-no :estado estado :pai pai :acao acao :g g :h h :f (+ g h))))

(defun reconstruir-caminho (no)
  "Reconstrói caminho do nó inicial até `no`.
   Retorna lista de pares (acao . estado) do inicial -> final."
  (let ((caminho '()))
    (loop while no do
      (push (cons (no-acao no) (no-estado no)) caminho)
      (setf no (no-pai no)))
    (nreverse caminho)))

(defun ordenar-open-por-f (open)
  "Ordena lista `open` por f ascendente (menor f primeiro)."
  (sort (copy-list open) #'(lambda (a b) (< (no-f a) (no-f b)))))

(defun astar-search (estado-inicial &optional (max-expanded nil))
  "A* search. Usa open como lista ordenada por f.
   Devolve plist: (:path <lista acao.estado> :expanded N :found-p t/nil)."
  (let* ((raiz (criar-no estado-inicial nil nil 0))
         (open (list raiz))
         (melhor-aberto (make-hash-table :test 'equal))
         (fechados (make-hash-table :test 'equal))
         (expanded 0))
    (setf (gethash (no-estado raiz) melhor-aberto) 0)
    
    (loop named search-loop do
      ;; Verificar limite de expansões
      (when (and max-expanded (>= expanded max-expanded))
        (return-from search-loop (list :path nil :expanded expanded :found-p nil)))
      
      ;; Verificar se open está vazio
      (when (null open)
        (return-from search-loop (list :path nil :expanded expanded :found-p nil)))
      
      ;; Ordenar e retirar melhor nó
      (setq open (ordenar-open-por-f open))
      (let ((node (pop open)))
        (unless node
          (return-from search-loop (list :path nil :expanded expanded :found-p nil)))
        
        (let* ((estado (no-estado node))
               (g-node (no-g node))
               (g-fechado (gethash estado fechados)))
          
          ;; Se já expandimos com custo melhor, ignorar
          (unless (and g-fechado (<= g-fechado g-node))
            (incf expanded)
            
            ;; Verificar objetivo
            (when (objetivo-p estado)
              (return-from search-loop 
                (list :path (reconstruir-caminho node) :expanded expanded :found-p t)))
            
            ;; Marcar como fechado
            (setf (gethash estado fechados) g-node)
            
            ;; Expandir sucessores
            (dolist (mv (sucessores estado))
              (let* ((op (nth 0 mv))
                     (row (nth 1 mv))
                     (col (nth 2 mv))
                     (novo-estado (nth 3 mv))
                     (novo-g (1+ g-node))
                     (g-ja-fechado (gethash novo-estado fechados))
                     (g-melhor-open (gethash novo-estado melhor-aberto)))
                
                ;; Só adicionar se não foi fechado com melhor custo
                ;; e não está no open com melhor custo
                (unless (or (and g-ja-fechado (<= g-ja-fechado novo-g))
                           (and g-melhor-open (<= g-melhor-open novo-g)))
                  (let ((filho (criar-no novo-estado node (list op row col) novo-g)))
                    (push filho open)
                    (setf (gethash novo-estado melhor-aberto) novo-g))))))))
      
      ;; Se chegou aqui, continua o loop
      )))