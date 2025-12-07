;;; ----------------------------------------------------------------------------------------------------
;;; Funções Auxiliares de Algoritmos 
;;; ----------------------------------------------------------------------------------------------------

(defun abertos-bfs (abertos sucessores)
  "Ordena��o para BFS: sucessores adicionados no FIM (FIFO). [cite: 85, 87]"
  (append abertos sucessores))

(defun abertos-dfs (abertos sucessores)
  "Ordena��o para DFS: sucessores adicionados no IN�CIO (LIFO). [cite: 88, 90]"
  (append sucessores abertos))

(defun no-existe (no lista &optional algoritmo)
  "Verifica se existe um n� na lista com o mesmo estado. [cite: 91, 93]"
  (let ((estado-alvo (no-estado no)))
    (some #'(lambda (n) (equal estado-alvo (no-estado n)))
          lista)))


;;; ----------------------------------------------------------------------------------------------------
;;; Algoritmos de Procura 
;;; ----------------------------------------------------------------------------------------------------

(defun bfs (no-inicial solucaop sucessores operadores 
            &optional (abertos (list no-inicial)) (fechados nil))
  "Algoritmo de Procura na Largura (Breadth-First Search). [cite: 94]"
  (cond
    ((null abertos) nil) ; Sem solução
    ((funcall solucaop (car abertos)) (car abertos)) ; Solução encontrada
    (t (let* ((no-atual (car abertos))
              (restantes-abertos (cdr abertos))
              (novos-sucessores (funcall sucessores no-atual operadores 'bfs))
              
              (sucessores-filtrados (remove-if #'(lambda (s) (no-existe s fechados 'bfs)) 
                                               novos-sucessores)))
         
         (bfs no-inicial solucaop sucessores operadores 
              (abertos-bfs restantes-abertos sucessores-filtrados) ; Reordena para BFS
              (cons no-atual fechados)))))) ; Move n� atual para Fechados

(defun dfs (no-inicial solucaop sucessores operadores profundidade-max
            &optional (abertos (list no-inicial)) (fechados nil))
  "Algoritmo de Procura na Profundidade (Depth-First Search). [cite: 97]"
  (cond
    ((null abertos) nil) ; Sem solução
    ((funcall solucaop (car abertos)) (car abertos)) ; Solução encontrada
    (t (let* ((no-atual (car abertos))
              (restantes-abertos (cdr abertos))
              (novos-sucessores (funcall sucessores no-atual operadores 'dfs profundidade-max))

              (sucessores-filtrados (remove-if #'(lambda (s) (no-existe s fechados 'dfs))
                                               novos-sucessores)))
         
         (dfs no-inicial solucaop sucessores operadores profundidade-max
              (abertos-dfs restantes-abertos sucessores-filtrados) ; Reordena para DFS
              (cons no-atual fechados))))))
    
(defun A* (no-inicial solucaop sucessores operadores profundidade-max
            &optional (abertos (list no-inicial)) (fechados nil))
 
  (cond
    ((null abertos) nil) ; Sem solução
    ((funcall solucaop (car abertos)) (car abertos)) ; Solução encontrada
    (t (let* ((no-atual (car abertos))
              (restantes-abertos (cdr abertos))
              (novos-sucessores (funcall sucessores no-atual operadores 'dfs profundidade-max))
              
              (sucessores-filtrados (remove-if #'(lambda (s) (no-existe s fechados 'dfs))
                                               novos-sucessores)))
         
         (dfs no-inicial solucaop sucessores operadores profundidade-max
              (abertos-dfs restantes-abertos sucessores-filtrados) ; Reordena para DFS
              (cons no-atual fechados))))))