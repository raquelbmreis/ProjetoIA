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
;; FUNÇÕES DO JOGO SOLITÁRIO 2 (2 JOGADORES)
;; ============================================================================

;; Tabuleiro inicial do jogo Solitário 2
(defun tabuleiro-inicial-jogo ()
  '((nil nil 1 1 1 nil nil)
    (nil nil 1 1 1 nil nil)
    (0 0 0 0 0 0 0)
    (0 0 0 0 0 0 0)
    (0 0 0 0 0 0 0)
    (nil nil 2 2 2 nil nil)
    (nil nil 2 2 2 nil nil)))

;; Imprime o tabuleiro do jogo com legendas
(defun imprimir-tabuleiro-jogo (tabuleiro)
  (format t "~%   1 2 3 4 5 6 7~%")
  (dotimes (i 7)
    (format t " ~a " (1+ i))
    (dotimes (j 7)
      (let ((val (nth j (nth i tabuleiro))))
        (format t "~a " 
                (cond ((null val) " ")
                      ((= val 0) "○")
                      ((= val 1) "●")
                      ((= val 2) "■")
                      (t "?")))))
    (format t "~%"))
  (format t "~%"))

;; Verifica se a jogada é válida (formato correto)
(defun jogada-valida-formato-p (jogada)
  (and (listp jogada)
       (= (length jogada) 3)
       (member (first jogada) '(d e c b cd ce cc cb))
       (numberp (second jogada))
       (numberp (third jogada))
       (>= (second jogada) 1) (<= (second jogada) 7)
       (>= (third jogada) 1) (<= (third jogada) 7)))

;; Valida se a jogada é permitida na primeira rodada
(defun validar-primeira-jogada (jogada jogador n-jogada)
  "Verifica se a jogada respeita as restrições da primeira jogada."
  (if (> n-jogada 1)
      t  ; Após primeira jogada, qualquer movimento válido é aceito
      (let ((tipo (first jogada))
            (linha (second jogada))
            (coluna (third jogada)))
        (if (= jogador 1)
            ;; Jogador 1: só pode jogar 'b' da linha 2, colunas 3-5
            (and (eq tipo 'b)
                 (= linha 2)
                 (>= coluna 3) (<= coluna 5))
            ;; Jogador 2: só pode jogar 'c' da linha 6, colunas 3-5
            (and (eq tipo 'c)
                 (= linha 6)
                 (>= coluna 3) (<= coluna 5))))))

;; Lê jogada do utilizador
(defun ler-jogada-humano (jogador n-jogada)
  "Lê e valida jogada do utilizador."
  (format t "~%Insira a sua jogada (tipo linha coluna): ")
  (if (= n-jogada 1)
      (if (= jogador 1)
          (format t "~%[Primeira jogada] Use apenas: (b 2 3), (b 2 4) ou (b 2 5)~%")
          (format t "~%[Primeira jogada] Use apenas: (c 6 3), (c 6 4) ou (c 6 5)~%")))
  (format t "> ")
  (let ((jogada (read)))
    (if (jogada-valida-formato-p jogada)
        (if (validar-primeira-jogada jogada jogador n-jogada)
            jogada
            (progn
              (format t "~%ERRO: Primeira jogada invalida!~%")
              (ler-jogada-humano jogador n-jogada)))
        (progn
          (format t "~%Jogada invalida! Use o formato: (tipo linha coluna)~%")
          (ler-jogada-humano jogador n-jogada)))))

;; Aplica uma jogada ao tabuleiro
(defun aplicar-jogada (tabuleiro jogada jogador)
  "Aplica uma jogada (tipo linha coluna) ao tabuleiro.
   Retorna o novo tabuleiro ou NIL se jogada inválida."
  (let* ((tipo (first jogada))
         (linha (second jogada))
         (coluna (third jogada))
         (operador-fn (case tipo
                       (d #'operador-d)
                       (e #'operador-e)
                       (c #'operador-c)
                       (b #'operador-b)
                       (cd #'operador-cd)
                       (ce #'operador-ce)
                       (cc #'operador-cc)
                       (cb #'operador-cb)
                       (t nil))))
    
    (if operador-fn
        (let ((novo-estado (funcall operador-fn tabuleiro linha coluna jogador)))
          (if novo-estado
              novo-estado
              (progn
                (format t "~%ERRO: Jogada invalida! Tente novamente.~%")
                nil)))
        (progn
          (format t "~%ERRO: Operador desconhecido: ~a~%" tipo)
          nil))))

;; Verifica se o jogador venceu
(defun verificar-vitoria (tabuleiro jogador)
  "Verifica se o jogador atingiu o objetivo (usando função do puzzle.lisp)."
  (objetivo-p tabuleiro jogador))

;; Jogada do computador (NPC)
(defun jogada-computador (tabuleiro jogador tempo-limite &optional primeira-jogada)
  "Executa jogada do computador usando algoritmo de procura.
   Por agora, retorna uma jogada aleatória válida."
  (format t "~%Computador (Jogador ~a) a pensar...~%" jogador)
  (format t "Tempo limite: ~a ms~%" tempo-limite)
  
  ;; TODO: Chamar função jogar do algoritmo (alfabeta/negamax) do procura.lisp
  ;; Exemplo: (jogar tabuleiro tempo-limite)
  
  ;; Por agora: gera sucessores e escolhe o primeiro válido
  (let ((sucessores-possiveis (sucessores tabuleiro jogador primeira-jogada)))
    (if sucessores-possiveis
        (let* ((escolhido (first sucessores-possiveis))
               (tipo (first escolhido))
               (linha (second escolhido))
               (coluna (third escolhido))
               (novo-estado (fourth escolhido)))
          ;; Retorna no formato esperado: ((tipo linha coluna) novo-estado)
          (list (list tipo linha coluna) novo-estado))
        ;; Sem movimentos válidos (não deve acontecer)
        (progn
          (format t "~%ERRO: Nenhum movimento valido disponivel!~%")
          (list nil tabuleiro)))))

;; Escreve estatísticas da jogada no log.dat
(defun escrever-log-jogada (jogada jogador nos-analisados cortes-alfa cortes-beta tempo)
  (let ((filepath (concatenate 'string 
                               (string-right-trim '(#\/ #\\) 
                                                 (or #+lispworks (lispworks:environment-variable "HOME")
                                                     #+windows (getenv "USERPROFILE")
                                                     (namestring (user-homedir-pathname))))
                               #+windows "\\Desktop\\log.dat"
                               #-windows "/Desktop/log.dat")))
    (with-open-file (stream filepath :direction :output :if-exists :append :if-does-not-exist :create)
      (format stream "~%Jogador: ~a~%" jogador)
      (format stream "Jogada: ~a~%" jogada)
      (format stream "Nos analisados: ~a~%" nos-analisados)
      (format stream "Cortes alfa: ~a~%" cortes-alfa)
      (format stream "Cortes beta: ~a~%" cortes-beta)
      (format stream "Tempo: ~,6f segundos~%" tempo)
      (format stream "----------------------------------------~%"))))

;; Loop principal do jogo Humano vs Computador
(defun jogo-humano-vs-computador ()
  (format t "~%=== SOLITÁRIO 2 - Humano vs Computador ===~%")
  (format t "~%Quem começa? (1 - Humano / 2 - Computador): ")
  (let* ((escolha (read))
         (humano-jogador (if (= escolha 1) 1 2))
         (computador-jogador (if (= escolha 1) 2 1)))
    
    (format t "~%Tempo limite para o computador (1-20 segundos): ")
    (let* ((tempo-seg (read))
           (tempo-ms (* tempo-seg 1000))
           (tabuleiro (tabuleiro-inicial-jogo))
           (jogador-atual 1)  ; Jogador 1 sempre começa
           (n-jogada 1))      ; Contador de jogadas
      
      (format t "~%Jogo iniciado!~%")
      (format t "Humano: Jogador ~a (peças ~a)~%" 
              humano-jogador 
              (if (= humano-jogador 1) "●" "■"))
      (format t "Computador: Jogador ~a (peças ~a)~%" 
              computador-jogador 
              (if (= computador-jogador 1) "●" "■"))
      
      ;; Loop do jogo
      (loop
        (imprimir-tabuleiro-jogo tabuleiro)
        
        ;; Verifica vitória do jogador anterior
        (let ((jogador-anterior (if (= jogador-atual 1) 2 1)))
          (when (and (> n-jogada 1) 
                    (verificar-vitoria tabuleiro jogador-anterior))
            (format t "~%=== JOGO TERMINADO ===~%")
            (format t "Vencedor: Jogador ~a (~a)!~%" 
                    jogador-anterior
                    (if (= jogador-anterior 1) "●" "■"))
            (return)))
        
        (format t "~%Turno do Jogador ~a (~a)~%" 
                jogador-atual 
                (if (= jogador-atual 1) "●" "■"))
        
        ;; Jogada
        (let ((novo-tabuleiro nil)
              (jogada nil))
          (if (= jogador-atual humano-jogador)
              ;; Jogada humano
              (progn
                (loop
                  (setf jogada (ler-jogada-humano jogador-atual n-jogada))
                  (setf novo-tabuleiro (aplicar-jogada tabuleiro jogada jogador-atual))
                  (when novo-tabuleiro (return))
                  (format t "~%Movimento invalido! Tente outro.~%"))
                (format t "~%Jogada aplicada: ~a~%" jogada))
              ;; Jogada computador
              (let* ((inicio (get-internal-real-time))
                     (resultado (jogada-computador tabuleiro jogador-atual tempo-ms (= n-jogada 1)))
                     (fim (get-internal-real-time))
                     (tempo-decorrido (/ (- fim inicio) internal-time-units-per-second)))
                (setf jogada (first resultado))
                (setf novo-tabuleiro (second resultado))
                (format t "~%Computador jogou: ~a~%" jogada)
                (format t "Tempo: ~,3f segundos~%" tempo-decorrido)
                ;; Escreve log (valores dummy por agora)
                (escrever-log-jogada jogada jogador-atual 0 0 0 tempo-decorrido)))
          
          (setf tabuleiro novo-tabuleiro)
          (setf n-jogada (1+ n-jogada))
          (setf jogador-atual (if (= jogador-atual 1) 2 1)))))))

;; Loop principal do jogo Computador vs Computador
(defun jogo-computador-vs-computador ()
  (format t "~%=== SOLITÁRIO 2 - Computador vs Computador ===~%")
  (format t "~%Tempo limite para cada jogada (1-20 segundos): ")
  (let* ((tempo-seg (read))
         (tempo-ms (* tempo-seg 1000))
         (tabuleiro (tabuleiro-inicial-jogo))
         (jogador-atual 1)
         (n-jogada 1))
    
    (format t "~%Jogo iniciado!~%")
    
    ;; Loop do jogo
    (loop
      (imprimir-tabuleiro-jogo tabuleiro)
      
      ;; Verifica vitória do jogador anterior
      (let ((jogador-anterior (if (= jogador-atual 1) 2 1)))
        (when (and (> n-jogada 1)
                  (verificar-vitoria tabuleiro jogador-anterior))
          (format t "~%=== JOGO TERMINADO ===~%")
          (format t "Vencedor: Jogador ~a (~a)!~%" 
                  jogador-anterior
                  (if (= jogador-anterior 1) "●" "■"))
          (return)))
      
      (format t "~%Turno do Jogador ~a (~a)~%" 
              jogador-atual 
              (if (= jogador-atual 1) "●" "■"))
      
      ;; Jogada computador
      (let* ((inicio (get-internal-real-time))
             (resultado (jogada-computador tabuleiro jogador-atual tempo-ms (= n-jogada 1)))
             (fim (get-internal-real-time))
             (tempo-decorrido (/ (- fim inicio) internal-time-units-per-second))
             (jogada (first resultado))
             (novo-tabuleiro (second resultado)))
        
        (format t "~%Computador jogou: ~a~%" jogada)
        (format t "Tempo: ~,3f segundos~%" tempo-decorrido)
        
        ;; Escreve log (valores dummy por agora)
        (escrever-log-jogada jogada jogador-atual 0 0 0 tempo-decorrido)
        
        (setf tabuleiro novo-tabuleiro)
        (setf n-jogada (1+ n-jogada))
        (setf jogador-atual (if (= jogador-atual 1) 2 1))
        
        ;; Pausa para visualização
        (format t "~%Pressione ENTER para continuar...")
        (read-line)))))

;; Mostra menu de opções ao utilizador
(defun mostrar-menu ()
  (format t "~%===== Menu do Solitario =====~%")
  (format t "1 - Ver tabuleiro de um problema~%")
  (format t "2 - Resolver com BFS~%")
  (format t "3 - Resolver com DFS~%")
  (format t "4 - Resolver com A*~%")
  (format t "5 - Resolver com IDA*~%")
  (format t "6 - Jogar Solitario 2 (Humano vs Computador)~%")
  (format t "7 - Jogar Solitario 2 (Computador vs Computador)~%")
  (format t "8 - Sair~%")
  (format t "Escolha uma opcao: "))

(defun main ()
  (format t "~%=== Solitario - IA 2025/2026 ===~%")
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
        
        ;; Opção 6: Jogo Humano vs Computador
        ((= op 6)
         (jogo-humano-vs-computador))
        
        ;; Opção 7: Jogo Computador vs Computador
        ((= op 7)
         (jogo-computador-vs-computador))
        
        ;; Opção 8: Sair do programa
        ((= op 8)
         (format t "~%A sair...~%")
         (return)) ; Sai do loop
        
        ;; Opção inválida
        (t (format t "~%Opcao invalida.~%"))))))