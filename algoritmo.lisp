;;;; algoritmo.lisp
;;;; Implementação da Inteligência Artificial (Negamax com Alfa-Beta)
;;;; Autor: [Teu Nome/Grupo]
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

(defun negar-valor (resultado)
  "Inverte o valor da pontuação num par (valor jogada)."
  (cons (- (car resultado)) (cdr resultado)))

(defun negamax-alfa-beta (estado profundidade alfa beta jogador tempo-limite tempo-inicio stats-fn)
  "Algoritmo recursivo Negamax com cortes Alfa-Beta e verificação de tempo."
  
  ;; 1. Verificar Tempo (Lança exceção 'tempo-esgotado para ser apanhada no wrapper)
  (when (>= (- (get-internal-real-time) tempo-inicio) tempo-limite)
    (throw 'timeout :tempo-esgotado))

  ;; 2. Atualizar Estatística de Nós (via closure)
  (funcall stats-fn :inc-nos)

  ;; 3. Verificar Fim de Jogo ou Profundidade Zero
  ;; Nota: Assume-se que 'jogo-terminado-p' e 'vencedor-p' vêm do puzzle.lisp
  (cond
    ((vencedor-p estado jogador) 
     (cons 10000 nil)) ; Vitória imediata = valor máximo
    ((vencedor-p estado (if (= jogador 1) 2 1)) 
     (cons -10000 nil)) ; Derrota imediata = valor mínimo
    ((zerop profundidade) 
     (cons (funcao-avaliacao estado jogador) nil)) ; Folha da árvore
    (t
     ;; 4. Gerar e Processar Sucessores
     ;; Nota: Assume-se 'gerar-sucessores' do puzzle.lisp devolve ((jogada estado)...)
     (let ((sucessores (gerar-sucessores estado jogador))) 
       (if (null sucessores)
           (cons -10000 nil) ; Sem jogadas = perdeu
           
           ;; Função local recursiva para iterar sobre sucessores (substitui o loop)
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
                               (funcall stats-fn :inc-cortes) ; Regista o corte
                               (cons beta movimento)) ; Retorna beta (fail-hard)
                              
                              ;; Melhoria do Alfa
                              ((> val-rec atual-alfa)
                               (processar-sucessores (cdr lista-suc) val-rec movimento val-rec))
                              
                              ;; Continua sem alterar alfa
                              (t
                               (processar-sucessores (cdr lista-suc) atual-alfa melhor-jogada melhor-val)))))))
             
             ;; Inicia a recursão sobre a lista
             (processar-sucessores sucessores alfa nil -999999)))))))

;;; =========================================================
;;; 3. Wrapper Principal (Iterative Deepening & Closures)
;;; =========================================================

(defun fazer-jogada-ia (estado jogador tempo-ms)
  "Função principal chamada pelo jogo. 
   Gere o tempo, estatísticas e Iterative Deepening."
  
  ;; Define closure para estatísticas (único sítio onde setf é usado/permitido)
  (let ((nos-gerados 0)
        (cortes 0)
        (tempo-inicio (get-internal-real-time))
        (tempo-limite-units (* (/ tempo-ms 1000.0) internal-time-units-per-second))
        (melhor-resultado-global (list -99999 nil))) ;; (valor jogada)

    ;; Função local para manipular contadores (passada para o algoritmo)
    (let ((stats-manager 
           (lambda (acao)
             (case acao
               (:inc-nos (incf nos-gerados))
               (:inc-cortes (incf cortes))
               (:get-nos nos-gerados)
               (:get-cortes cortes)))))

      (format t "~%[IA] A pensar (J~a)... Tempo: ~ams~%" jogador tempo-ms)

      ;; Bloco para apanhar o timeout
      (catch 'timeout
        ;; Iterative Deepening: tenta prof 1, depois 2, depois 3...
        ;; Usamos uma função recursiva auxiliar para simular o loop de profundidade
        (labels ((iterar-profundidade (prof)
                   (when (< (- (get-internal-real-time) tempo-inicio) tempo-limite-units)
                     (let ((resultado (negamax-alfa-beta estado 
                                                         prof 
                                                         -20000 
                                                         20000 
                                                         jogador 
                                                         tempo-limite-units 
                                                         tempo-inicio 
                                                         stats-manager)))
                       ;; Se chegarmos aqui, a busca completou para esta profundidade
                       (setf melhor-resultado-global resultado)
                       
                       ;; Se encontrou vitória garantida, pode parar
                       (unless (> (car resultado) 9000)
                         (iterar-profundidade (1+ prof)))))))
          
          (iterar-profundidade 1)))

      ;; Logging (Obrigatório pelo enunciado)
      (let ((tempo-gasto (/ (- (get-internal-real-time) tempo-inicio) internal-time-units-per-second))
            (nos (funcall stats-manager :get-nos))
            (n-cortes (funcall stats-manager :get-cortes)))
        
        ;; Especifica o ficheiro de log no diretório do projecto para evitar
        ;; tentativas de escrita em C:\Windows\system32 (permissões insuf).
        ;; Logging to file disabled to avoid permission issues on some systems.
        ;; (with-open-file (stream "C:/Users/admin/OneDrive - Instituto Politecnico de Setúbal/Desktop/Projeto - fase 2/log.dat"
        ;;                        :direction :output :if-exists :append :if-does-not-exist :create)
        ;;   (format stream "JOGADA IA | Profundidade atingida: ? | Nos: ~d | Cortes: ~d | Tempo: ~fs~%"
        ;;           nos n-cortes tempo-gasto))
        ;; Se desejar, podemos reativar e tornar o caminho portátil usando `uiop:getcwd`.
        
        (format t "[IA] Terminado. Nos: ~d. Cortes: ~d. Decisao: ~a~%" nos n-cortes (cdr melhor-resultado-global))
        
        ;; Retorna o formato pedido: ((tipo l c) novo-estado-calculado)
        ;; Nota: Como o Negamax devolve apenas a jogada, precisamos recuperar o estado
        (let ((jogada-escolhida (cdr melhor-resultado-global)))
          (if jogada-escolhida
              (let ((suc (gerar-sucessores estado jogador)))
                 ;; Procura na lista de sucessores o estado correspondente à jogada
                 (find jogada-escolhida suc :key #'car :test #'equal))
              ;; Fallback (se timeout na prof 1 ou sem jogadas): primeira válida
              (first (gerar-sucessores estado jogador))))))))