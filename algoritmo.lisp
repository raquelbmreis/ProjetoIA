;;;; algoritmo.lisp
;;;; Implementação da Inteligência Artificial (Negamax com Alfa-Beta)
;;;; Otimizado para parar quando encontra melhor jogada
;;;; Paradigma: Funcional (sem loops explícitos, sem variáveis globais)

;;; =========================================================
;;; 1. Heurísticas e Avaliação
;;; =========================================================

;; Auxiliar recursiva para contar peças de um jogador
(defun contar-pecas (tabuleiro jogador &optional (linha 1))
  "Conta quantas peças 'jogador' existem no tabuleiro de forma recursiva."
  (if (null tabuleiro)
      0
      (+ (count jogador (car tabuleiro)) 
         (contar-pecas (cdr tabuleiro) jogador (1+ linha)))))

;; Auxiliar recursiva para calcular o avanço (distância à base oposta)
(defun calcular-avanco (tabuleiro jogador &optional (linha-idx 1))
  "Soma o 'peso' de avanço. J1 quer linhas maiores (ir para baixo), 
   J2 quer linhas menores (ir para cima)."
  (if (null tabuleiro)
      0
      (let ((pecas-na-linha (count jogador (car tabuleiro))))
        (+ (* pecas-na-linha 
              (if (= jogador 1) 
                  linha-idx          ; J1 ganha pontos por estar em linhas altas (baixo)
                  (- 8 linha-idx)))  ; J2 ganha pontos por estar em linhas baixas (cima)
           (calcular-avanco (cdr tabuleiro) jogador (1+ linha-idx))))))

(defun funcao-avaliacao (estado jogador-atual)
  "Retorna um valor numérico para o estado do ponto de vista do jogador-atual.
   Valor = (Material * 100) + (Avanço * 10)."
  (let* ((adv (if (= jogador-atual 1) 2 1))
         (pecas-jog (contar-pecas estado jogador-atual))
         (pecas-adv (contar-pecas estado adv))
         (avanco-jog (calcular-avanco estado jogador-atual))
         (avanco-adv (calcular-avanco estado adv)))
    
    ;; Fórmula de avaliação linear simples
    (- (+ (* pecas-jog 100) (* avanco-jog 10))
       (+ (* pecas-adv 100) (* avanco-adv 10)))))

;;; =========================================================
;;; 2. Motor de Busca: Negamax com Cortes Alfa-Beta
;;; =========================================================

(defun negamax-alfa-beta (estado profundidade alfa beta jogador tempo-limite tempo-inicio stats-fn)
  "Algoritmo recursivo Negamax com cortes Alfa-Beta e verificação de tempo."
  
  ;; 1. Verificar Tempo (Lança exceção 'timeout para ser apanhada no wrapper)
  (when (>= (- (get-internal-real-time) tempo-inicio) tempo-limite)
    (throw 'timeout :tempo-esgotado))

  ;; 2. Atualizar Estatística de Nós (via closure)
  (funcall stats-fn :inc-nos)

  ;; 3. Verificar Fim de Jogo ou Profundidade Zero
  (cond
    ((vencedor-p estado jogador) 
     (cons 10000 nil)) ; Vitória imediata = valor máximo
    ((vencedor-p estado (if (= jogador 1) 2 1)) 
     (cons -10000 nil)) ; Derrota imediata = valor mínimo
    ((zerop profundidade) 
     (cons (funcao-avaliacao estado jogador) nil)) ; Folha da árvore
    (t
     ;; 4. Gerar e Processar Sucessores
     (let ((sucessores (gerar-sucessores estado jogador))) 
       (if (null sucessores)
           (cons -10000 nil) ; Sem jogadas = perdeu
           
           ;; Função local recursiva para iterar sobre sucessores
           (labels ((processar-sucessores (lista-suc atual-alfa melhor-jogada melhor-val)
                      (if (null lista-suc)
                          (cons melhor-val melhor-jogada) ; Fim da lista, retorna o melhor
                          
                          (let* ((item (car lista-suc))
                                 (movimento (car item))
                                 (novo-estado (cadr item))
                                 ;; Chamada recursiva com troca de sinal e troca de alfa/beta
                                 (res-rec (negamax-alfa-beta novo-estado 
                                                             (1- profundidade) 
                                                             (- beta) 
                                                             (- atual-alfa) 
                                                             (if (= jogador 1) 2 1) ; Troca jogador
                                                             tempo-limite 
                                                             tempo-inicio
                                                             stats-fn))
                                 (val-rec (- (car res-rec)))) ; Nega o valor retornado

                            (cond
                              ;; Corte Beta (Pruning)
                              ((>= val-rec beta)
                               (funcall stats-fn :inc-cortes-beta) ; Regista corte beta
                               (cons beta movimento)) ; Retorna beta (fail-hard)
                              
                              ;; Melhoria do Alfa (possível corte alfa futuro)
                              ((> val-rec atual-alfa)
                               (when (< atual-alfa val-rec)
                                 (funcall stats-fn :inc-cortes-alfa)) ; Regista corte alfa
                               (processar-sucessores (cdr lista-suc) val-rec movimento val-rec))
                              
                              ;; Continua sem alterar alfa
                              (t
                               (processar-sucessores (cdr lista-suc) atual-alfa melhor-jogada melhor-val)))))))
             
             ;; Inicia a recursão sobre a lista
             (processar-sucessores sucessores alfa nil -999999)))))))

;;; =========================================================
;;; 3. Wrapper Principal (Iterative Deepening & Closures)
;;; =========================================================

(defun fazer-jogada-ia-com-stats (estado jogador tempo-ms)
  "Função principal chamada pelo jogo. 
   Gere o tempo, estatísticas e Iterative Deepening.
   OTIMIZAÇÃO: Para quando encontra jogada estável ou tempo suficiente usado."
  
  ;; Define closure para estatísticas
  (let ((nos-gerados 0)
        (cortes-alfa 0)
        (cortes-beta 0)
        (tempo-inicio (get-internal-real-time))
        (tempo-limite-units (* (/ tempo-ms 1000.0) internal-time-units-per-second))
        (melhor-resultado-global (list -99999 nil))
        (profundidade-atingida 0)
        (tempo-minimo-units (* 0.1 internal-time-units-per-second))) ;; 100ms mínimo

    ;; Função local para manipular contadores
    (let ((stats-manager 
           (lambda (acao)
             (case acao
               (:inc-nos (incf nos-gerados))
               (:inc-cortes-alfa (incf cortes-alfa))
               (:inc-cortes-beta (incf cortes-beta))
               (:get-nos nos-gerados)
               (:get-cortes-alfa cortes-alfa)
               (:get-cortes-beta cortes-beta)))))

      ;; Bloco para apanhar o timeout
      (catch 'timeout
        ;; Iterative Deepening com otimização de paragem
        (labels ((iterar-profundidade (prof resultado-anterior)
                   (let ((tempo-decorrido (- (get-internal-real-time) tempo-inicio)))
                     
                     ;; Critérios de paragem otimizada:
                     ;; 1. Tempo limite atingido
                     ;; 2. Vitória garantida encontrada
                     ;; 3. Profundidade boa E tempo mínimo gasto (evita desperdício)
                     ;; 4. Resultado estável (mesmo movimento por 2 profundidades)
                     (when (and (< tempo-decorrido tempo-limite-units)
                               (or (null resultado-anterior) 
                                   (not (> (car resultado-anterior) 9000))) ; Não é vitória garantida
                               (or (< prof 3) ; Sempre faz pelo menos prof 3
                                   (< tempo-decorrido tempo-minimo-units))) ; Gasta pelo menos 100ms
                       
                       (let ((resultado (negamax-alfa-beta estado 
                                                           prof 
                                                           -20000 
                                                           20000 
                                                           jogador 
                                                           tempo-limite-units 
                                                           tempo-inicio 
                                                           stats-manager)))
                         
                         ;; Atualiza melhor resultado
                         (setf melhor-resultado-global resultado)
                         (setf profundidade-atingida prof)
                         
                         ;; Critérios de paragem antecipada:
                         (cond
                           ;; Vitória garantida - para imediatamente
                           ((> (car resultado) 9000)
                            nil)
                           
                           ;; Profundidade razoável (6+) e gastou tempo mínimo
                           ((and (>= prof 6) 
                                 (>= tempo-decorrido tempo-minimo-units))
                            ;; Verifica se resultado estabilizou
                            (if (and resultado-anterior
                                     (equal (cdr resultado) (cdr resultado-anterior)))
                                nil ; Para - resultado estável
                                (iterar-profundidade (1+ prof) resultado)))
                           
                           ;; Continua normalmente
                           (t
                            (iterar-profundidade (1+ prof) resultado))))))))
          
          (iterar-profundidade 1 nil)))

      ;; Prepara resultado com estatísticas
      (let ((jogada-escolhida (cdr melhor-resultado-global)))
        (if jogada-escolhida
            (let ((suc (gerar-sucessores estado jogador)))
              (list 
               :resultado (find jogada-escolhida suc :key #'car :test #'equal)
               :stats (list :nos nos-gerados
                           :cortes-alfa cortes-alfa
                           :cortes-beta cortes-beta
                           :profundidade profundidade-atingida)))
            ;; Fallback: primeira jogada válida
            (list 
             :resultado (first (gerar-sucessores estado jogador))
             :stats (list :nos nos-gerados
                         :cortes-alfa cortes-alfa
                         :cortes-beta cortes-beta
                         :profundidade profundidade-atingida)))))))

;;; =========================================================
;;; 4. Função de Compatibilidade (para campeonato)
;;; =========================================================

(defun fazer-jogada-ia (estado jogador tempo-ms)
  "Wrapper para compatibilidade com interface antiga.
   Retorna apenas ((tipo l c) novo-estado)."
  (getf (fazer-jogada-ia-com-stats estado jogador tempo-ms) :resultado))