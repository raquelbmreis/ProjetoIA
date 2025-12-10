;;; ----------------------------------------------------------------------------------------------------
;;; Funções Auxiliares de Algoritmos 
;;; ----------------------------------------------------------------------------------------------------

(defun abertos-bfs (fila-abertos lista-sucessores)
  "Ordenação para BFS: sucessores adicionados no FIM (FIFO)."
  (append fila-abertos lista-sucessores))

(defun abertos-dfs (fila-abertos lista-sucessores)
  "Ordenação para DFS: sucessores adicionados no INÍCIO (LIFO)."
  (append lista-sucessores fila-abertos))

(defun no-existe-na-lista (no lista &optional algoritmo)
  "Verifica se existe um nó na lista com o mesmo estado."
  (let ((estado-alvo (no-estado no)))
    (some #'(lambda (n) (equal estado-alvo (no-estado n)))
          lista)))

(defun gerar-sucessores-tabuleiro (estado linhas colunas)
  "Gera sucessores para todas as linhas do tabuleiro."
  (if (null linhas)
      nil
      (append (gerar-sucessores-linha estado (car linhas) colunas)
              (gerar-sucessores-tabuleiro estado (cdr linhas) colunas))))


;;; ----------------------------------------------------------------------------------------------------
;;; Algoritmos de Procura (BFS, DFS — mantidos) 
;;; ----------------------------------------------------------------------------------------------------

(defun bfs (no-inicial solucaop func-sucessores operadores 
            &optional (fila-abertos (list no-inicial)) (lista-fechados nil))
  "Algoritmo de Procura na Largura (Breadth-First Search)."
  (cond
    ((null fila-abertos) nil) ; Sem solução
    ((funcall solucaop (car fila-abertos)) (car fila-abertos)) ; Solução encontrada
    (t (let* ((no-atual (car fila-abertos))
              (fila-restante (cdr fila-abertos))
              (novos-sucessores (funcall func-sucessores no-atual operadores 'bfs))
              
              (sucessores-nao-fechados (remove-if #'(lambda (s) (no-existe-na-lista s lista-fechados 'bfs)) 
                                                   novos-sucessores)))
         
         (bfs no-inicial solucaop func-sucessores operadores 
              (abertos-bfs fila-restante sucessores-nao-fechados) ; Reordena para BFS
              (cons no-atual lista-fechados)))))) ; Move nó atual para Fechados

(defun dfs (no-inicial solucaop func-sucessores operadores profundidade-max
            &optional (fila-abertos (list no-inicial)) (lista-fechados nil))
  "Algoritmo de Procura na Profundidade (Depth-First Search)."
  (cond
    ((null fila-abertos) nil) ; Sem solução
    ((funcall solucaop (car fila-abertos)) (car fila-abertos)) ; Solução encontrada
    (t (let* ((no-atual (car fila-abertos))
              (fila-restante (cdr fila-abertos))
              (novos-sucessores (funcall func-sucessores no-atual operadores 'dfs profundidade-max))

              (sucessores-nao-fechados (remove-if #'(lambda (s) (no-existe-na-lista s lista-fechados 'dfs))
                                                   novos-sucessores)))
         
         (dfs no-inicial solucaop func-sucessores operadores profundidade-max
              (abertos-dfs fila-restante sucessores-nao-fechados) ; Reordena para DFS
              (cons no-atual lista-fechados))))))


;;; ----------------------------------------------------------------------------------------------------
;;; A* — implementação nova (compatível com os sucessores do puzzle.lisp)
;;; ----------------------------------------------------------------------------------------------------

(defstruct no
  estado   ; estado: lista de listas
  pai      ; nó pai (ou nil)
  acao     ; ação que gerou este nó (lista: (op row col))
  g        ; custo desde o inicial
  h        ; heurística
  f)       ; g + h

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
  (sort open #'(lambda (a b) (< (no-f a) (no-f b)))))

(defun astar-search (estado-inicial &optional (max-expanded nil))
  "A* search. Usa open como lista ordenada por f.
Devolve plist: (:path <lista acao.estado> :expanded N :found-p t/nil)."
  (let* ((raiz (criar-no estado-inicial nil nil 0))
         (open (list raiz))
         (melhor-aberto (make-hash-table :test 'equal)) ; estado -> melhor g visto no open
         (fechados (make-hash-table :test 'equal))      ; estado -> g expandido
         (expanded 0))
    ;; registar raiz no open map
    (setf (gethash (no-estado raiz) melhor-aberto) 0)
    (loop while open do
      (when (and max-expanded (>= expanded max-expanded))
        (return (list :path nil :expanded expanded :found-p nil)))
      ;; ordenar open e retirar primeiro (menor f)
      (setq open (ordenar-open-por-f open))
      (let ((node (pop open)))
        (unless node
          (return (list :path nil :expanded expanded :found-p nil)))
        (let* ((estado (no-estado node))
               (g-node (no-g node)))
          ;; se já expandimos este estado com custo melhor, ignorar
          (let ((g-fechado (gethash estado fechados)))
            (when (and g-fechado (<= g-fechado g-node))
              (return-from nil))) ; continua o loop; pop do próximo
          (incf expanded)
          ;; objetivo?
          (when (objetivo-p estado)
            (return (list :path (reconstruir-caminho node) :expanded expanded :found-p t)))
          ;; marcar como fechado com o g atual
          (setf (gethash estado fechados) g-node)
          ;; expandir sucessores — usa a função `sucessores` do puzzle.lisp
          (dolist (mv (sucessores estado))
            ;; mv tem forma (op row col novo-estado) => novo-estado é (nth 3 mv)
            (let* ((op (nth 0 mv))
                   (row (nth 1 mv))
                   (col (nth 2 mv))
                   (novo-estado (nth 3 mv))
                   (novo-g (1+ g-node)))
              ;; se já fechámos com melhor ou igual g, desconsiderar
              (let ((g-ja-fechado (gethash novo-estado fechados)))
                (when (and g-ja-fechado (<= g-ja-fechado novo-g))
                  (return-from nil)))
              ;; se no open encontramos um caminho melhor ou igual, desconsiderar
              (let ((g-melhor-open (gethash novo-estado melhor-aberto)))
                (when (and g-melhor-open (<= g-melhor-open novo-g))
                  (return-from nil)))
              ;; caso contrário, criar filho e inserir no open
              (let ((filho (criar-no novo-estado node (list op row col) novo-g)))
                (push filho open)
                (setf (gethash novo-estado melhor-aberto) novo-g)))))))
    ;; terminou sem solução
    (list :path nil :expanded expanded :found-p nil)))