;;;; projeto.lisp - Interface do Jogo Solitário 2
;;;; Projeto 2 - Inteligência Artificial 2025/2026
;;;; Interação com o utilizador para os modos:
;;;;   1. Humano vs Computador
;;;;   2. Computador vs Computador

;; Ajusta limites de memória e stack para evitar overflow
#+lispworks
(progn
  (setf sys::*stack-overflow-behaviour* nil)
  (setf sys::*max-lisp-stack-size* 10000000)
  (setf system::*heap-reserve* 500000000))

;;; ============================================================================
;;; FUNÇÕES AUXILIARES
;;; ============================================================================

(defun obter-desktop-path-log ()
  "Retorna o caminho completo para log.dat no Desktop do utilizador."
  (let ((home (or #+lispworks (lispworks:environment-variable "HOME")  
                  #+windows (getenv "USERPROFILE")                     
                  (namestring (user-homedir-pathname)))))              
    (if home
        (concatenate 'string (string-right-trim '(#\/ #\\) home)
                     #+windows "\\Desktop\\log.dat"    
                     #-windows "/Desktop/log.dat")     
        "log.dat")))

;;; ============================================================================
;;; FUNÇÕES DO TABULEIRO E INTERAÇÃO
;;; ============================================================================

(defun tabuleiro-inicial-jogo ()
  "Retorna o tabuleiro inicial do Solitário 2."
  '((nil nil 1 1 1 nil nil)
    (nil nil 1 1 1 nil nil)
    (0 0 0 0 0 0 0)
    (0 0 0 0 0 0 0)
    (0 0 0 0 0 0 0)
    (nil nil 2 2 2 nil nil)
    (nil nil 2 2 2 nil nil)))

(defun imprimir-tabuleiro-jogo (tabuleiro)
  "Imprime o tabuleiro do jogo com legendas e símbolos visuais."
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

;;; ============================================================================
;;; VALIDAÇÃO DE JOGADAS
;;; ============================================================================

(defun jogada-valida-formato-p (jogada)
  "Verifica se a jogada tem o formato correto: (tipo linha coluna)."
  (and (listp jogada)
       (= (length jogada) 3)
       (member (first jogada) '(d e c b cd ce cc cb))
       (numberp (second jogada))
       (numberp (third jogada))
       (>= (second jogada) 1) (<= (second jogada) 7)
       (>= (third jogada) 1) (<= (third jogada) 7)))

(defun validar-primeira-jogada (jogada jogador n-jogada)
  "Verifica se a jogada respeita as restrições da primeira jogada.
   Jogador 1: só pode usar 'b' da linha 2, colunas 3-5
   Jogador 2: só pode usar 'c' da linha 6, colunas 3-5"
  (if (> n-jogada 1)
      t  ; Após primeira jogada, qualquer movimento válido é aceito
      (let ((tipo (first jogada))
            (linha (second jogada))
            (coluna (third jogada)))
        (if (= jogador 1)
            (and (eq tipo 'b)
                 (= linha 2)
                 (>= coluna 3) (<= coluna 5))
            (and (eq tipo 'c)
                 (= linha 6)
                 (>= coluna 3) (<= coluna 5))))))

;;; ============================================================================
;;; LEITURA DE JOGADA DO HUMANO
;;; ============================================================================

(defun ler-jogada-humano (jogador n-jogada)
  "Lê e valida jogada do utilizador com dicas para primeira jogada."
  (format t "~%Insira a sua jogada (tipo linha coluna): ")
  (when (= n-jogada 1)
    (if (= jogador 1)
        (format t "~%[Primeira jogada] Use apenas: (b 2 3), (b 2 4) ou (b 2 5)~%")
        (format t "~%[Primeira jogada] Use apenas: (c 6 3), (c 6 4) ou (c 6 5)~%")))
  (format t "> ")
  (let ((jogada (read)))
    (if (jogada-valida-formato-p jogada)
        (if (validar-primeira-jogada jogada jogador n-jogada)
            jogada
            (progn
              (format t "~%ERRO: Primeira jogada inválida!~%")
              (ler-jogada-humano jogador n-jogada)))
        (progn
          (format t "~%Jogada inválida! Use o formato: (tipo linha coluna)~%")
          (ler-jogada-humano jogador n-jogada)))))

;;; ============================================================================
;;; APLICAÇÃO DE JOGADAS
;;; ============================================================================

(defun aplicar-jogada (tabuleiro jogada jogador)
  "Aplica uma jogada (tipo linha coluna) ao tabuleiro usando operadores do puzzle.lisp.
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
                (format t "~%ERRO: Jogada inválida! Tente novamente.~%")
                nil)))
        (progn
          (format t "~%ERRO: Operador desconhecido: ~a~%" tipo)
          nil))))

;;; ============================================================================
;;; VERIFICAÇÃO DE VITÓRIA
;;; ============================================================================

(defun verificar-vitoria (tabuleiro jogador)
  "Verifica se o jogador atingiu o objetivo usando função do puzzle.lisp."
  (objetivo-p tabuleiro jogador))

;;; ============================================================================
;;; JOGADA DO COMPUTADOR
;;; ============================================================================

(defun gerar-sucessores (estado jogador)
  "Wrapper para a função sucessores do puzzle.lisp.
   Converte formato de saída para o esperado pelo algoritmo.
   Retorna lista de ((tipo linha coluna) novo-estado)."
  (let ((sucessores-raw (sucessores estado jogador nil)))
    (mapcar (lambda (suc)
              (list (list (first suc) (second suc) (third suc))  ; (tipo linha coluna)
                    (fourth suc)))                                ; novo-estado
            sucessores-raw)))

(defun vencedor-p (estado jogador)
  "Wrapper para objetivo-p do puzzle.lisp."
  (objetivo-p estado jogador))

(defun jogar (estado tempo-ms)
  "Função principal para o campeonato e chamada pela IA.
   Retorna ((tipo linha coluna) novo-estado).
   Nota: Assume que é sempre o Jogador 1 a jogar (ajustar conforme necessário)."
  (fazer-jogada-ia estado 1 tempo-ms))

(defun jogada-computador (tabuleiro jogador tempo-limite &optional primeira-jogada silencioso)
  "Executa jogada do computador usando algoritmo do algoritmo.lisp.
   Retorna ((tipo linha coluna) novo-estado).
   Se silencioso=T, não mostra mensagens de debug da IA."
  (declare (ignore primeira-jogada))
  
  (unless silencioso
    (format t "~%Computador ~a (~a) a pensar... [Limite: ~a ms]~%" 
            jogador
            (if (= jogador 1) "●" "■")
            tempo-limite))
  
  ;; Chama a função fazer-jogada-ia do algoritmo.lisp
  (let ((resultado (fazer-jogada-ia tabuleiro jogador tempo-limite)))
    (if resultado
        resultado
        (progn
          (format t "~%ERRO: IA não retornou jogada válida!~%")
          (list nil tabuleiro)))))

;;; ============================================================================
;;; LOGGING DE ESTATÍSTICAS
;;; ============================================================================

(defun escrever-log-jogada (jogada jogador nos-analisados cortes tempo)
  "Escreve estatísticas da jogada no ficheiro log.dat.
   Formato: Jogador, Jogada, Nós analisados, Cortes, Tempo."
  (let ((filepath (obter-desktop-path-log)))
    (with-open-file (stream filepath 
                           :direction :output 
                           :if-exists :append 
                           :if-does-not-exist :create)
      (format stream "~%Jogador: ~a~%" jogador)
      (format stream "Jogada: ~a~%" jogada)
      (format stream "Nós analisados: ~a~%" nos-analisados)
      (format stream "Cortes: ~a~%" cortes)
      (format stream "Tempo: ~,6f segundos~%" tempo)
      (format stream "----------------------------------------~%"))))

;;; ============================================================================
;;; MODO 1: HUMANO VS COMPUTADOR
;;; ============================================================================

(defun jogo-humano-vs-computador ()
  "Loop principal do jogo Humano vs Computador.
   Permite escolher quem começa e define tempo limite para o computador."
  (format t "~%=== SOLITÁRIO 2 - Humano vs Computador ===~%")
  (format t "~%Quem começa?~%")
  (format t "1 - Humano (Jogador 1 - ●)~%")
  (format t "2 - Computador (Jogador 1 - ●)~%")
  (format t "Escolha: ")
  (let* ((escolha (read))
         (humano-jogador (if (= escolha 1) 1 2))
         (computador-jogador (if (= escolha 1) 2 1)))
    
    (format t "~%Tempo limite para o computador (1-20 segundos): ")
    (let* ((tempo-seg (read))
           (tempo-ms (* tempo-seg 1000))
           (tabuleiro (tabuleiro-inicial-jogo))
           (jogador-atual 1)
           (n-jogada 1))
      
      (format t "~%~%╔════════════════════════════════════════╗~%")
      (format t "║          JOGO INICIADO!                ║~%")
      (format t "╠════════════════════════════════════════╣~%")
      (format t "║  Humano:     Jogador ~a (~a)            ║~%" 
              humano-jogador 
              (if (= humano-jogador 1) "●" "■"))
      (format t "║  Computador: Jogador ~a (~a)            ║~%" 
              computador-jogador 
              (if (= computador-jogador 1) "●" "■"))
      (format t "╚════════════════════════════════════════╝~%")
      
      ;; Loop principal do jogo
      (loop
        ;; Verifica vitória do jogador anterior
        (let ((jogador-anterior (if (= jogador-atual 1) 2 1)))
          (when (and (> n-jogada 1) 
                    (verificar-vitoria tabuleiro jogador-anterior))
            (imprimir-tabuleiro-jogo tabuleiro)
            (format t "~%~%╔════════════════════════════════════════╗~%")
            (format t "║         🏆 JOGO TERMINADO! 🏆          ║~%")
            (format t "╠════════════════════════════════════════╣~%")
            (format t "║    Vencedor: Jogador ~a (~a)            ║~%" 
                    jogador-anterior
                    (if (= jogador-anterior 1) "●" "■"))
            (format t "╚════════════════════════════════════════╝~%~%")
            (return)))
        
        (format t "~%~%┌────────────────────────────────────────┐~%")
        (format t "│  Jogada #~a - Jogador ~a (~a)           ~:[  ~;   ~]│~%" 
                n-jogada
                jogador-atual 
                (if (= jogador-atual 1) "●" "■")
                (< n-jogada 10))
        (format t "└────────────────────────────────────────┘~%")
        
        (imprimir-tabuleiro-jogo tabuleiro)
        
        ;; Executa jogada
        (let ((novo-tabuleiro nil)
              (jogada nil))
          (if (= jogador-atual humano-jogador)
              ;; Jogada do humano
              (progn
                (loop
                  (setf jogada (ler-jogada-humano jogador-atual n-jogada))
                  (setf novo-tabuleiro (aplicar-jogada tabuleiro jogada jogador-atual))
                  (when novo-tabuleiro (return))
                  (format t "~%❌ Movimento inválido! Tente outro.~%"))
                (format t "~%✓ Jogada aplicada: ~a~%" jogada))
              
              ;; Jogada do computador
              (let* ((inicio (get-internal-real-time))
                     (resultado (jogada-computador tabuleiro jogador-atual tempo-ms (= n-jogada 1) t))
                     (fim (get-internal-real-time))
                     (tempo-decorrido (/ (- fim inicio) internal-time-units-per-second)))
                (setf jogada (first resultado))
                (setf novo-tabuleiro (second resultado))
                (format t "~%🤖 Computador jogou: ~a  [~,3fs]~%" jogada tempo-decorrido)
                
                ;; TODO: Extrair estatísticas reais do algoritmo
                (escrever-log-jogada jogada jogador-atual 0 0 tempo-decorrido)))
          
          (setf tabuleiro novo-tabuleiro)
          (setf n-jogada (1+ n-jogada))
          (setf jogador-atual (if (= jogador-atual 1) 2 1)))))))

;;; ============================================================================
;;; MODO 2: COMPUTADOR VS COMPUTADOR
;;; ============================================================================

(defun jogo-computador-vs-computador ()
  "Loop principal do jogo Computador vs Computador.
   Define tempo limite e executa partida completa com pausas para visualização."
  (format t "~%=== SOLITÁRIO 2 - Computador vs Computador ===~%")
  (format t "~%Tempo limite para cada jogada (1-20 segundos): ")
  (let* ((tempo-seg (read))
         (tempo-ms (* tempo-seg 1000))
         (tabuleiro (tabuleiro-inicial-jogo))
         (jogador-atual 1)
         (n-jogada 1))
    
    (format t "~%~%╔════════════════════════════════════════╗~%")
    (format t "║          JOGO INICIADO!                ║~%")
    (format t "╠════════════════════════════════════════╣~%")
    (format t "║  Computador 1: Jogador 1 (●)           ║~%")
    (format t "║  Computador 2: Jogador 2 (■)           ║~%")
    (format t "║  Tempo/Jogada: ~a segundos             ~:[~; ~]║~%" 
            tempo-seg
            (< tempo-seg 10))
    (format t "╚════════════════════════════════════════╝~%")
    
    ;; Loop principal do jogo
    (loop
      ;; Verifica vitória do jogador anterior
      (let ((jogador-anterior (if (= jogador-atual 1) 2 1)))
        (when (and (> n-jogada 1)
                  (verificar-vitoria tabuleiro jogador-anterior))
          (imprimir-tabuleiro-jogo tabuleiro)
          (format t "~%~%╔════════════════════════════════════════╗~%")
          (format t "║         🏆 JOGO TERMINADO! 🏆          ║~%")
          (format t "╠════════════════════════════════════════╣~%")
          (format t "║    Vencedor: Computador ~a (Jogador ~a) ║~%" 
                  jogador-anterior
                  jogador-anterior)
          (format t "║             Peças: ~a                  ║~%"
                  (if (= jogador-anterior 1) "●" "■"))
          (format t "╚════════════════════════════════════════╝~%~%")
          (return)))
      
      ;; Cabeçalho da jogada
      (format t "~%~%┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓~%")
      (format t "┃  JOGADA #~a                            ~:[~; ~]┃~%" 
              n-jogada
              (< n-jogada 10))
      (format t "┣━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┫~%")
      (format t "┃  Computador ~a (Jogador ~a - ~a)          ┃~%" 
              jogador-atual
              jogador-atual
              (if (= jogador-atual 1) "●" "■"))
      (format t "┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛~%")
      
      ;; Mostra tabuleiro ANTES da jogada
      (format t "~%Estado do tabuleiro:~%")
      (imprimir-tabuleiro-jogo tabuleiro)
      
      ;; Jogada do computador
      (format t "~%⏳ A processar...~%")
      (let* ((inicio (get-internal-real-time))
             (resultado (jogada-computador tabuleiro jogador-atual tempo-ms (= n-jogada 1) t))
             (fim (get-internal-real-time))
             (tempo-decorrido (/ (- fim inicio) internal-time-units-per-second))
             (jogada (first resultado))
             (novo-tabuleiro (second resultado)))
        
        ;; Mostra resultado da jogada
        (format t "~%┌────────────────────────────────────────┐~%")
        (format t "│  ✓ Movimento: ~a                      ~:[~;~]│~%" 
                jogada
                (< (length (format nil "~a" jogada)) 10))
        (format t "│  ⏱  Tempo: ~,3f segundos               ~:[~; ~]│~%" 
                tempo-decorrido
                (< tempo-decorrido 10))
        (format t "└────────────────────────────────────────┘~%")
        
        ;; Mostra tabuleiro DEPOIS da jogada
        (format t "~%Resultado após jogada:~%")
        (imprimir-tabuleiro-jogo novo-tabuleiro)
        
        ;; TODO: Extrair estatísticas reais do algoritmo
        (escrever-log-jogada jogada jogador-atual 0 0 tempo-decorrido)
        
        (setf tabuleiro novo-tabuleiro)
        (setf n-jogada (1+ n-jogada))
        (setf jogador-atual (if (= jogador-atual 1) 2 1))
        
        ;; Pausa para visualização
        (format t "~%━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━~%")
        (format t "Pressione ENTER para próxima jogada...~%")
        (format t "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━~%")
        (read-line)))))

;;; ============================================================================
;;; MENU PRINCIPAL
;;; ============================================================================

(defun mostrar-menu ()
  "Mostra o menu de opções ao utilizador."
  (format t "~%╔════════════════════════════════════════╗~%")
  (format t "║   SOLITÁRIO 2 - IA 2025/2026           ║~%")
  (format t "╠════════════════════════════════════════╣~%")
  (format t "║  1 - Humano vs Computador              ║~%")
  (format t "║  2 - Computador vs Computador          ║~%")
  (format t "║  3 - Sair                              ║~%")
  (format t "╚════════════════════════════════════════╝~%")
  (format t "~%Escolha uma opção: "))

(defun main ()
  "Função principal do programa - Menu de seleção de modo de jogo."
  (format t "~%~%")
  (format t "╔════════════════════════════════════════╗~%")
  (format t "║                                        ║~%")
  (format t "║      SOLITÁRIO 2 (2 Jogadores)         ║~%")
  (format t "║   Projeto 2 - Inteligência Artificial  ║~%")
  (format t "║            2025/2026                   ║~%")
  (format t "║                                        ║~%")
  (format t "╚════════════════════════════════════════╝~%")
  (format t "~%Log será guardado em: ~a~%~%" (obter-desktop-path-log))
  
  (loop
    (mostrar-menu)
    (let ((op (read)))
      (cond
        ;; Opção 1: Humano vs Computador
        ((= op 1)
         (jogo-humano-vs-computador))
        
        ;; Opção 2: Computador vs Computador
        ((= op 2)
         (jogo-computador-vs-computador))
        
        ;; Opção 3: Sair
        ((= op 3)
         (format t "~%A sair... Obrigado por jogar!~%")
         (return))
        
        ;; Opção inválida
        (t (format t "~%Opção inválida. Escolha 1, 2 ou 3.~%"))))))


;;; ============================================================================
;;; FUNÇÕES ANTIGAS DO PROJETO 1 (COMENTADAS)
;;; ============================================================================
;; As funções abaixo fazem parte do Projeto 1 (Solitário versão puzzle)
;; e foram mantidas comentadas para referência, mas não são usadas no Projeto 2.

#|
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
    ;; ... outros problemas
  ))

(defun calcular-penetrancia (profundidade gerados) ...)
(defun calcular-fator-ramificacao (gerados expandidos) ...)
(defun comprimento-caminho (caminho) ...)
(defun escrever-resultado-ficheiro (nome-problema algoritmo resultado caminho tempo) ...)
(defun escolher-problema () ...)
(defun imprimir-tabuleiro (tab) ...)
(defun solucao-no-p (no) ...)
(defun sucessores-para-no (no operadores algoritmo &optional profundidade-max) ...)
(defun executar-bfs (tab nome-problema) ...)
(defun executar-dfs (tab nome-problema &optional (prof-max 32)) ...)
(defun executar-astar (tab nome-problema) ...)
(defun executar-ida* (tab nome-problema) ...)
(defun mostrar-resultado (result) ...)
|#