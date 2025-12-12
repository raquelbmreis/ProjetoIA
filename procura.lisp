;; procura.lisp - Algoritmos de procura

(defstruct no
  estado
  pai
  acao
  g ;custo do caminho desde o início
  h ; valor da heurística
  f ; custo total estimado (g + h)
)


;; Adiciona sucessores no fim da fila 
(defun abertos-bfs (fila-abertos lista-sucessores)
  (append fila-abertos lista-sucessores))

;; Adiciona sucessores no início da pilha 
(defun abertos-dfs (fila-abertos lista-sucessores)
  (append lista-sucessores fila-abertos))

;; Verifica se um nó já existe numa lista
(defun no-existe-na-lista (no lista)
  (let ((estado-alvo (no-estado no)))
    (some #'(lambda (n) (equal estado-alvo (no-estado n))) lista)))

;; Encontra um nó com estado específico numa lista
(defun encontrar-no-na-lista (estado lista)
  (find-if #'(lambda (n) (equal estado (no-estado n))) lista))


;; BFS - BREADTH-FIRST SEARCH (PROCURA EM LARGURA)
(defun processar-no-bfs (no-atual fila-restante lista-fechados solucaop func-sucessores operadores gerados expandidos)
  "Processa um nó no BFS e retorna novo estado da busca."
  (if (funcall solucaop no-atual)
      ;; CASO 1: Nó atual é solução - retorna status 'solucao
      (list :status 'solucao 
            :no no-atual 
            :gerados gerados 
            :expandidos expandidos)
      ;; CASO 2: Expandir nó - gerar sucessores
      (let* ((novos-sucessores (funcall func-sucessores no-atual operadores 'bfs))
             (num-todos-sucessores (length novos-sucessores))
             ;; Filtra sucessores que já foram visitados (estão em fechados)
             (sucessores-nao-fechados 
              (remove-if #'(lambda (s) (no-existe-na-lista s lista-fechados)) 
                        novos-sucessores)))
        (list :status 'continua
              ;; Adiciona sucessores no fim da fila (FIFO)
              :fila (abertos-bfs fila-restante sucessores-nao-fechados)
              ;; Move nó atual para lista de fechados
              :fechados (cons no-atual lista-fechados)
              ;; Contabiliza os sucessores gerados (mesmo duplicados)
              :gerados (+ gerados num-todos-sucessores)
              ;; Incrementa contador de nós expandidos
              :expandidos (1+ expandidos)))))


(defun bfs-iterativo (fila-abertos lista-fechados solucaop func-sucessores operadores gerados expandidos tempo-inicio)
  (cond
    ((null fila-abertos)
     (list :solucao nil 
           :gerados gerados 
           :expandidos expandidos
           :tempo (/ (- (get-internal-real-time) tempo-inicio) internal-time-units-per-second)))
    (t
     (let* ((resultado (processar-no-bfs (car fila-abertos) (cdr fila-abertos) 
                                         lista-fechados solucaop func-sucessores 
                                         operadores gerados expandidos))
            (status (getf resultado :status)))
       (if (eq status 'solucao)
           (list :solucao (getf resultado :no)
                 :gerados (getf resultado :gerados)
                 :expandidos (getf resultado :expandidos)
                 :tempo (/ (- (get-internal-real-time) tempo-inicio) internal-time-units-per-second))
           (bfs-iterativo (getf resultado :fila)
                         (getf resultado :fechados)
                         solucaop
                         func-sucessores
                         operadores
                         (getf resultado :gerados)
                         (getf resultado :expandidos)
                         tempo-inicio))))))

;; Função principal do BFS 
(defun bfs (no-inicial solucaop func-sucessores operadores 
            &optional (fila-abertos (list no-inicial)) (lista-fechados nil) 
                      (gerados 1) (expandidos 0) (tempo-inicio (get-internal-real-time)))
  (bfs-iterativo fila-abertos lista-fechados solucaop func-sucessores 
                 operadores gerados expandidos tempo-inicio))

;; DFS - DEPTH-FIRST SEARCH (PROCURA EM PROFUNDIDADE)
(defun processar-no-dfs (no-atual fila-restante lista-fechados solucaop func-sucessores operadores prof-max gerados expandidos)
  "Processa um nó no DFS e retorna novo estado da busca."
  (if (funcall solucaop no-atual)
      (list :status 'solucao 
            :no no-atual 
            :gerados gerados 
            :expandidos expandidos)
      (let* (
             (novos-sucessores (funcall func-sucessores no-atual operadores 'dfs prof-max))
             (num-todos-sucessores (length novos-sucessores))
             (sucessores-nao-fechados 
              (remove-if #'(lambda (s) (no-existe-na-lista s lista-fechados))
                        novos-sucessores)))
        (list :status 'continua
              :fila (abertos-dfs fila-restante sucessores-nao-fechados)
              :fechados (cons no-atual lista-fechados)
              :gerados (+ gerados num-todos-sucessores)
              :expandidos (1+ expandidos)))))

(defun dfs-iterativo (fila-abertos lista-fechados solucaop func-sucessores operadores prof-max gerados expandidos tempo-inicio)
  (cond
    ((null fila-abertos)
     (list :solucao nil 
           :gerados gerados 
           :expandidos expandidos
           :tempo (/ (- (get-internal-real-time) tempo-inicio) internal-time-units-per-second)))
    (t
     (let* ((resultado (processar-no-dfs (car fila-abertos) (cdr fila-abertos) 
                                         lista-fechados solucaop func-sucessores 
                                         operadores prof-max gerados expandidos))
            (status (getf resultado :status)))
       (if (eq status 'solucao)
           (list :solucao (getf resultado :no)
                 :gerados (getf resultado :gerados)
                 :expandidos (getf resultado :expandidos)
                 :tempo (/ (- (get-internal-real-time) tempo-inicio) internal-time-units-per-second))
           (dfs-iterativo (getf resultado :fila)
                         (getf resultado :fechados)
                         solucaop
                         func-sucessores
                         operadores
                         prof-max
                         (getf resultado :gerados)
                         (getf resultado :expandidos)
                         tempo-inicio))))))

;; Função principal do DFS 
(defun dfs (no-inicial solucaop func-sucessores operadores profundidade-max
            &optional (fila-abertos (list no-inicial)) (lista-fechados nil)
                      (gerados 1) (expandidos 0) (tempo-inicio (get-internal-real-time)))
  (dfs-iterativo fila-abertos lista-fechados solucaop func-sucessores 
                 operadores profundidade-max gerados expandidos tempo-inicio))

;;Heuristica fornecida no enunciado
(defun heuristica-base (state)
  "Heurística fornecida no enunciado: h(x) = 1 / (o(x) + 1)
   o(x) - nº de peças possíveis de serem movidas."
  (let ((pecas-moviveis (contar-pecas-moviveis-tabuleiro state (range 1 7) (range 1 7))))
    (if (zerop (+ pecas-moviveis 1))
        0
        (/ 1.0 (+ pecas-moviveis 1)))))

(defun contar-pecas-moviveis-linha (state row cols)
  "Conta quantas peças podem ser movidas numa linha."
  (if (null cols)
      0
      (let ((col (car cols)))
        (+ (if (and (equal (obter-elemento state row col) 1)
                    (or (movimento-valido state row col 0 1)
                        (movimento-valido state row col 0 -1)
                        (movimento-valido state row col -1 0)
                        (movimento-valido state row col 1 0)))
               1
               0)
           (contar-pecas-moviveis-linha state row (cdr cols))))))

(defun contar-pecas-moviveis-tabuleiro (state rows cols)
  "Conta quantas peças podem ser movidas no tabuleiro todo."
  (if (null rows)
      0
      (+ (contar-pecas-moviveis-linha state (car rows) cols)
         (contar-pecas-moviveis-tabuleiro state (cdr rows) cols))))

;; Heuristica - número de pinos - 1
(defun heuristica-pinos-menos-1 (state)
  "Heurística admissível: número de pinos - 1
   É admissível porque cada jogada remove exatamente 1 pino."
  (let ((num-pinos (contar-uns state)))
    (if (<= num-pinos 1)
        0
        (1- num-pinos))))

;; Heuristica - pinos isolados
(defun heuristica-pinos-isolados (state)
  "Heurística melhorada que considera pinos isolados e bloqueados"
  (let* ((num-pinos (contar-uns state))
         (base (if (<= num-pinos 1) 0 (1- num-pinos)))
         (isolados (contar-pinos-problematicos state)))
    (+ base (* 2.0 isolados))))  ; Penalidade maior para pinos problemáticos

(defun contar-pinos-problematicos (state)
  "Conta pinos isolados ou em cantos (mais difíceis de capturar)"
  (labels ((num-vizinhos (row col)
             (let ((count 0))
               (when (equal (obter-elemento state (1+ row) col) 1) (incf count))
               (when (equal (obter-elemento state (1- row) col) 1) (incf count))
               (when (equal (obter-elemento state row (1+ col)) 1) (incf count))
               (when (equal (obter-elemento state row (1- col)) 1) (incf count))
               count))
           (eh-canto (row col)
             (or (and (= row 1) (member col '(3 4 5)))
                 (and (= row 7) (member col '(3 4 5)))
                 (and (= col 1) (member row '(3 4 5)))
                 (and (= col 7) (member row '(3 4 5)))))
           (aux (row col acc)
             (cond
               ((> row 7) acc)
               ((> col 7) (aux (1+ row) 1 acc))
               (t (let ((val (obter-elemento state row col)))
                    (aux row (1+ col)
                         (if (and (numberp val) (= val 1))
                             (let ((vizinhos (num-vizinhos row col)))
                               (cond
                                 ((= vizinhos 0) (+ acc 3))  ; Isolado total
                                 ((and (= vizinhos 1) (eh-canto row col)) (+ acc 2))  ; Canto com 1 vizinho
                                 ((= vizinhos 1) (+ acc 1))  ; Quase isolado
                                 (t acc)))
                             acc)))))))
    (aux 1 1 0)))

(defun heuristica (state &optional (tipo 1))
  "Chama heurística: 1=base, 2=pinos-menos-1, 3=pinos-isolados-v2"
  (cond
    ((= tipo 1) (heuristica-base state))
    ((= tipo 2) (heuristica-pinos-menos-1 state))
    ((= tipo 3) (heuristica-pinos-isolados state))
    (t (heuristica-pinos-menos-1 state))))


;; A* - ALGORITMO A-STAR 

;; Cria um novo nó com heurística calculada
(defun criar-no (estado &optional (pai nil) (acao nil) (g 0) (tipo-heuristica 1))
  (let ((h (heuristica estado tipo-heuristica)))
    (make-no :estado estado :pai pai :acao acao :g g :h h :f (+ g h))))

;; Reconstrói o caminho do nó inicial até o nó final
(defun reconstruir-caminho (no)
  (labels ((construir (n acc)
             (if (null n)
                 acc ; 
                 (construir (no-pai n) 
                           (cons (cons (no-acao n) (no-estado n)) acc)))))
    (construir no nil)))

;; Ordena lista aberta por valor f crescente 
(defun ordenar-aberto-por-f (open)
  (sort (copy-list open) #'(lambda (a b) (< (no-f a) (no-f b)))))

;; Verifica se estado já foi processado com custo menor ou igual
(defun estado-ja-processado (estado fechados-alist g-atual)
  (let ((entrada (assoc estado fechados-alist :test #'equal)))
    (and entrada (<= (cdr entrada) g-atual))))

;; Verifica se estado está na lista aberta e retorna seu g
(defun estado-em-open (estado open-list)
  (let ((no (encontrar-no-na-lista estado open-list)))
    (if no (no-g no) nil)))

;; Expande um nó no A* - gera e filtra sucessores
(defun expandir-no-astar (node resto-open fechados-alist tipo-heuristica)
  (let* ((estado (no-estado node))
         (g-node (no-g node))
         (novos-fechados (cons (cons estado g-node) fechados-alist))
         (sucessores-brutos (sucessores estado))
         (num-sucessores-totais (length sucessores-brutos))
         (filhos (mapcar 
                  #'(lambda (mv)
                      (let* ((op (nth 0 mv))      ; operador (cd, ce, cc, cb)
                             (row (nth 1 mv))     ; linha de origem
                             (col (nth 2 mv))     ; coluna de origem
                             (novo-estado (nth 3 mv)) ; estado resultante
                             (novo-g (1+ g-node)))    ; custo incrementa em 1
                        (list novo-estado novo-g op row col)))
                  sucessores-brutos))
         (filhos-validos 
          (remove-if 
           #'(lambda (f)
               (let ((est (first f))  ; estado do filho
                     (g (second f)))  ; custo g do filho
                 (or ;; Já foi processado com custo melhor ou igual?
                     (estado-ja-processado est novos-fechados g)
                     ;; Já está em abertos com custo melhor ou igual?
                     (let ((g-open (estado-em-open est resto-open)))
                       (and g-open (<= g-open g))))))
           filhos))
         ;; Cria nós para filhos válidos com heurística
         (novos-nos 
          (mapcar 
           #'(lambda (f)
               (criar-no (first f) node 
                        (list (third f) (fourth f) (fifth f))
                        (second f) tipo-heuristica))
           filhos-validos))
         ;; Adiciona novos nós à lista aberta
         (novo-open (append resto-open novos-nos)))
    (list :open novo-open 
          :fechados novos-fechados
          :num-gerados num-sucessores-totais)))

(defun astar-iterativo (open fechados-alist gerados expandidos tipo-heuristica tempo-inicio)
  (declare (optimize (speed 3) (safety 0) (space 0) (debug 0)))
  (cond
    ((null open)
     (list :path nil 
           :expanded expandidos 
           :generated gerados
           :found-p nil
           :tempo (/ (- (get-internal-real-time) tempo-inicio) internal-time-units-per-second)))
    (t
     (let* (;; Ordena por f para pegar o melhor
            (open-ordenado (ordenar-aberto-por-f open))
            (node (car open-ordenado))      ; Nó com menor f
            (resto-open (cdr open-ordenado))
            (estado (no-estado node))
            (g-node (no-g node)))
       (cond
         ((estado-ja-processado estado fechados-alist g-node)
          (astar-iterativo resto-open fechados-alist gerados expandidos tipo-heuristica tempo-inicio))
         ((objetivo-p estado)
          (list :path (reconstruir-caminho node) 
                :expanded (1+ expandidos) 
                :generated gerados
                :found-p t
                :tempo (/ (- (get-internal-real-time) tempo-inicio) internal-time-units-per-second)))
         (t
          (let* ((resultado (expandir-no-astar node resto-open fechados-alist tipo-heuristica))
                 (novo-open (getf resultado :open))
                 (novos-fechados (getf resultado :fechados))
                 (num-filhos (getf resultado :num-gerados))
                 (novos-gerados (+ gerados num-filhos)))
            (astar-iterativo novo-open novos-fechados novos-gerados (1+ expandidos) 
                           tipo-heuristica tempo-inicio))))))))

;; Função principal do A* 
(defun pesquisa-astar (estado-inicial &optional (tipo-heuristica 1) (max-expanded nil))
  (declare (ignore max-expanded))
  (let* ((raiz (criar-no estado-inicial nil nil 0 tipo-heuristica))
         (tempo-inicio (get-internal-real-time)))
    (astar-iterativo (list raiz) nil 1 0 tipo-heuristica tempo-inicio)))


;; Conta número de pinos (1s) no tabuleiro
;; Usado por algumas heurísticas
(defun contar-uns (state)
  "Conta número de pinos (1s) no tabuleiro"
  (if (null state)
      0
      (+ (count 1 (car state)) (contar-uns (cdr state)))))

;; IDA* - ITERATIVE DEEPENING A* 

(defun pesquisa-ida-estrela(estado-inicial &optional (tipo-heuristica 2) (limite-maximo most-positive-fixnum) (logging nil))
  "IDA* otimizado com transposition table funcional"
  (declare (optimize (speed 3) (safety 0) (space 0) (debug 0)))
  
  (let ((tempo-inicio (get-internal-real-time))
        (iteracao 0)          ; Contador de iterações
        (total-nos-gerados 0)) ; Contador global
    
    (labels (
      ;; DFS limitado por f (f-limiar)
      (dfs-contorno (no limiar caminho-estados trans-table gerados-local expandidos-local)
        (let ((f-no (no-f no))
              (estado (no-estado no)))
          (cond
            ((> f-no limiar)
             (list nil f-no gerados-local expandidos-local trans-table))
            ((let ((g-prev (cdr (assoc estado trans-table :test #'equal))))
               (and g-prev (<= g-prev (no-g no))))
             (list nil most-positive-fixnum gerados-local expandidos-local trans-table))
            ((objetivo-p estado)
             (when logging
               (format t "Solução encontrada! f=~a, g=~a, h=~a~%" f-no (no-g no) (no-h no)))
             (list (list no) :solucao gerados-local (1+ expandidos-local) trans-table))
            (t
             (let* (
                    (novo-trans-table (cons (cons estado (no-g no)) trans-table))
                    (sucessores-brutos (sucessores estado))
                    (novo-caminho (cons estado caminho-estados)))
               
               (when (and logging (> (length sucessores-brutos) 0))
                 (format t "Expandindo: f=~a, ~a sucessores~%" f-no (length sucessores-brutos)))
               
               ;; Processa todos os sucessores
               (processar-sucessores 
                sucessores-brutos 
                no 
                limiar 
                novo-caminho 
                novo-trans-table
                most-positive-fixnum        ; proximo-limite inicial
                (+ gerados-local (length sucessores-brutos))
                (1+ expandidos-local)
                tipo-heuristica))))))
      ;; Processa lista de sucessores recursivamente
      (processar-sucessores (sucessores pai limiar caminho trans-table proximo-limite gerados expandidos tipo-h)
        (if (null sucessores)
            (list nil proximo-limite gerados expandidos trans-table)
            (let* ((mv (car sucessores))
                   (novo-estado (nth 3 mv))
                   (novo-g (1+ (no-g pai))))
              
              (if (member novo-estado caminho :test #'equal)
                  (processar-sucessores (cdr sucessores) pai limiar caminho trans-table
                                        proximo-limite gerados expandidos tipo-h)

                  (let* ((filho (criar-no novo-estado pai 
                                          (list (nth 0 mv) (nth 1 mv) (nth 2 mv))
                                          novo-g tipo-h))

                         (resultado (dfs-contorno filho limiar caminho trans-table gerados expandidos)))
                    (destructuring-bind (solucao prox-lim gerados-acc expandidos-acc novo-tt) resultado
                      (cond

                        ((eq prox-lim :solucao)

                         (list (cons filho solucao) :solucao gerados-acc expandidos-acc novo-tt))
                        
                        (t
                         (let ((novo-proximo-limite (min proximo-limite prox-lim)))
                           (processar-sucessores (cdr sucessores) pai limiar caminho novo-tt
                                                 novo-proximo-limite gerados-acc expandidos-acc tipo-h))))))))))
      
      ;; Função principal do IDA* 
      (ida-iter (limite gerados-total expandidos-total)
        (incf iteracao)
        
        (when (and logging (<= iteracao 10))
          (format t "~%Iteração ~a: Limiar=~a, Nós gerados=~a~%" 
                  iteracao limite total-nos-gerados))
        
        (if (> limite limite-maximo)
            (list nil gerados-total expandidos-total)
            (let ((resultado (dfs-contorno (criar-no estado-inicial nil nil 0 tipo-heuristica)
                                           limite nil nil gerados-total expandidos-total)))
              (destructuring-bind (solucao prox-lim gerados-acc expandidos-acc tt) resultado
                (declare (ignore tt)) 
                (setf total-nos-gerados gerados-acc)
                
                (when logging
                  (format t "Iteração ~a concluída: ~a nós gerados~%" iteracao gerados-acc))
                
                (cond
                  ((eq prox-lim :solucao)
                   (list solucao gerados-acc expandidos-acc))
                  
                  ((= prox-lim most-positive-fixnum)
                   (list nil gerados-acc expandidos-acc))
                  
                  (t
                   (ida-iter prox-lim gerados-acc expandidos-acc))))))))
      
      (when logging
        (format t "~%=== Iniciando IDA* Otimizado ===~%"))
      
      (let* (
             (raiz (criar-no estado-inicial nil nil 0 tipo-heuristica))
             (limite-inicial (no-h raiz))
             (resultado-final (ida-iter limite-inicial 1 0))
             (tempo-total (/ (- (get-internal-real-time) tempo-inicio) internal-time-units-per-second)))
        
        (list :path (when (first resultado-final) 
                      (reconstruir-caminho (car (last (first resultado-final)))))
              :expanded (third resultado-final)
              :generated (second resultado-final)
              :found-p (not (null (first resultado-final)))
              :tempo tempo-total)))))
