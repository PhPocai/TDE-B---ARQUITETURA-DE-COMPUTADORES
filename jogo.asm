.model small
.stack 100h


.data

; -----------------------------
; Constantes do modo de video
; -----------------------------
TELA_LARG       EQU 320    ; Largura da tela VGA: 320 pixels por linha.
TELA_ALT        EQU 200    ; Altura da tela VGA: 200 linhas de pixels.
SOLO_Y          EQU 193    ; Linha inicial do solo na parte inferior da tela.
SEG_VIDEO       EQU 0A000h ; Segmento de memoria da tela no modo de video 13h.
FONTE_LARG      EQU 8      ; Largura, em pixels, do caractere da BIOS no modo 13h.
TELA_COLUNAS    EQU TELA_LARG / FONTE_LARG ; Quantidade de caracteres por linha: 40.
MENU_AJUDA_LIN  EQU 23     ; Linha das instrucoes, perto da base da tela inicial.
FIM_AJUDA_LIN   EQU 23     ; Linha da mensagem de retorno, bem abaixo do placar final.

FUNDO_LARGURA EQU 400      ; Largura do sprite do fundo; excede a tela para permitir rolagem.
FUNDO_ALTURA  EQU 48       ; Altura, em pixels, de cada faixa do fundo.

; As faixas se sobrepoem: o terreno verde cobre a base das montanhas azuis.
CENARIO_MONTANHAS_Y EQU 105 ; Linha Y onde a faixa de montanhas comeca.
CENARIO_TERRENO_Y   EQU 125 ; Sobe o bitmap 20 px: seu vale mais baixo fica no topo do salto (Y=168).
CENARIO_TERRENO_BASE_Y EQU CENARIO_TERRENO_Y + FUNDO_ALTURA ; Linha imediatamente abaixo do bitmap verde.
CENARIO_TERRENO_BASE_ALT EQU SOLO_Y - CENARIO_TERRENO_BASE_Y ; Completa a base verde ate a pista, sem cobrir o relevo.
CENARIO_BASE_Y      EQU CENARIO_MONTANHAS_Y + FUNDO_ALTURA ; Linha imediatamente apos as montanhas.
CENARIO_BASE_ALT    EQU SOLO_Y - CENARIO_BASE_Y ; Altura da area azul entre montanhas e solo.
CENARIO_MAX_DESLOC  EQU FUNDO_LARGURA - 1 ; Maior deslocamento antes de reiniciar o fundo.
CENARIO_VELOC       EQU 1   ; Pixels deslocados pelo cenario em cada atualizacao.

JIPE_LARG       EQU 20      ; Largura do bitmap do jipe.
JIPE_ALT        EQU 10      ; Altura do bitmap do jipe.
NAVE_LARG       EQU 14      ; Largura do bitmap de cada nave.
NAVE_ALT        EQU 14      ; Altura do bitmap de cada nave.
BURACO_LARG     EQU 14      ; Largura do bitmap do buraco.
BURACO_ALT      EQU 7       ; Altura do bitmap do buraco.
PEDRA_LARG      EQU 14      ; Largura do bitmap da pedra.
PEDRA_ALT       EQU 14      ; Altura do bitmap da pedra.
CORACAO_LARG    EQU 18      ; Largura do icone de vidas no HUD.
CORACAO_ALT     EQU 11      ; Altura do icone de vidas no HUD.
RELOGIO_LARG    EQU 7       ; Largura do icone de tempo no HUD.
RELOGIO_ALT     EQU 8       ; Altura do icone de tempo no HUD.
TEMPO_INICIAL   EQU 50      ; Quantidade de segundos no inicio da partida.
FRAME_US        EQU 25000   ; Espera de 25 mil microssegundos entre os frames.
VIDAS_INICIAIS  EQU 3       ; Numero de vidas atribuido ao iniciar a partida.
JIPE_INICIAL_X  EQU 10      ; Posicao horizontal do jipe ao iniciar ou perder vida.
JIPE_MIN_X      EQU 0       ; Limite esquerdo permitido para o jipe.
JIPE_MAX_X      EQU 150     ; Limite direito permitido para o jipe.
JIPE_VELOC      EQU 4       ; Pixels movidos pelo jipe em cada comando lateral.
JIPE_BASE_Y     EQU 183     ; Posicao vertical do jipe quando esta sobre o solo.
JIPE_MENU_Y     EQU 84      ; Posicao vertical do jipe decorativo no menu.
JIPE_MENU_MAX_X EQU TELA_LARG - JIPE_LARG ; Ultimo X que mantem o jipe inteiro no menu.
BURACO_Y        EQU 193     ; Posicao vertical que alinha o buraco ao chao.
PEDRA_Y         EQU 179     ; Posicao vertical que apoia a pedra no chao.
JUMP_ALTURA     EQU 15      ; Altura maxima atingida pelo jipe no salto.
JUMP_TOPO_PX    EQU 5       ; Pixels subidos ou descidos a cada atualizacao do salto.
OBJ_VELOC       EQU 2       ; Pixels que naves e obstaculos avancam para a esquerda por frame.
BURACO_SPAWN_X  EQU 340     ; X inicial do buraco, fora da borda direita da tela.
PEDRA_SPAWN_X   EQU 460     ; X inicial da pedra, separado do buraco.
BURACO_MAX_X    EQU 306     ; Maior X que permite desenhar o buraco inteiro na tela.
PEDRA_MAX_X     EQU 306     ; Maior X que permite desenhar a pedra inteira na tela.
NAVE_MAX_X      EQU 306     ; Maior X que permite desenhar uma nave inteira na tela.
NAVE_GRUPO_MAX  EQU 3       ; Numero maximo de naves geradas em um grupo.
NAVE_GRUPO_ESPACO EQU 44    ; Distancia horizontal entre duas naves do mesmo grupo.
NAVE_SPAWN_X    EQU 330     ; X inicial da primeira nave antes de aparecer na tela.
NAVE_Y_MIN      EQU 15      ; Menor altura vertical permitida para uma nave.
NAVE_Y_FAIXA    EQU 72      ; Faixa aleatoria adicionada a altura minima da nave.
BURACO_TIPOS    EQU 3       ; Numero de sprites diferentes de buraco disponiveis.
PEDRA_TIPOS     EQU 4       ; Numero de comportamentos sorteados para pedras.
OBSTACULO_SPAWN_FAIXA EQU 81 ; Faixa aleatoria usada ao reposicionar obstaculos.
MENU_ANIM_MAX_X EQU TELA_LARG ; X em que a animacao decorativa do menu reinicia.
MENU_NAVE_1_X   EQU 45      ; Deslocamento da primeira nave em relacao ao jipe do menu.
MENU_NAVE_2_X   EQU 90      ; Deslocamento da segunda nave em relacao ao jipe do menu.
MENU_NAVE_3_X   EQU 135     ; Deslocamento da terceira nave em relacao ao jipe do menu.
MENU_NAVE_Y     EQU 82      ; Posicao vertical das naves decorativas do menu.
HUD_CORACAO_X   EQU 145     ; Posicao horizontal do icone de vidas no HUD.
HUD_RELOGIO_X   EQU 258     ; Posicao horizontal do icone de tempo no HUD.
HUD_Y           EQU 2       ; Posicao vertical comum aos icones do HUD.
HUD_ALT         EQU 15      ; Linhas reservadas ao HUD, excluidas da copia de cada frame.
MENU_ANIM_Y     EQU 82      ; Primeira linha da faixa que contem os sprites do menu.
MENU_ANIM_ALT   EQU 14      ; Altura da faixa animada; cobre o jipe e as tres naves.
OFFSCREEN_WORD  EQU 60000   ; Valor de X usado para manter um objeto fora da tela.

; -----------------------------
; Estado do jogo
; -----------------------------
vidas       db VIDAS_INICIAIS
score       dw 0
tempo       db TEMPO_INICIAL

jipe_x      dw JIPE_INICIAL_X
jipe_y      dw JIPE_BASE_Y
jump_state  db 0
jump_count  db 0

buraco_x    dw BURACO_SPAWN_X
pedra_x     dw PEDRA_SPAWN_X
nave_qtd    db NAVE_GRUPO_MAX
nave_x1     dw NAVE_SPAWN_X
nave_x2     dw NAVE_SPAWN_X + NAVE_GRUPO_ESPACO
nave_x3     dw NAVE_SPAWN_X + NAVE_GRUPO_ESPACO + NAVE_GRUPO_ESPACO
nave_y1     dw 50
nave_y2     dw 72
nave_y3     dw 42
nave_tipo   db 0
buraco_tipo db 0
pedra_tipo  db 0
buraco_saltado db 0
pedra_saltada  db 0
buraco_pontuado db 0
pedra_pontuada  db 0

ultimo_segundo db 0
cenario_desloc dw 0
menu_opcao  db 0
sair_jogo   db 0
menu_anim_x dw 0
hud_score   dw 0           ; Ultimo placar exibido; evita reimprimir sem mudanca.
hud_vidas   db 0           ; Ultima quantidade de vidas exibida.
hud_tempo   db 0           ; Ultimo tempo exibido em segundos.
aleatorio_seed dw 10
; Segmento de destino usado pelas rotinas graficas: video ou buffer oculto.
segmento_desenho dw SEG_VIDEO

draw_y      dw 0

faixa_ptr     dw 0
faixa_w       dw 0
faixa_h       dw 0
faixa_y       dw 0
faixa_desloc  dw 0
faixa_transparente db 0

texto_ptr   dw 0
texto_linha db 0
texto_col   db 0
texto_cor   db 0

num_buf     db "00000",0

; -----------------------------
; Textos
; Textos com varias linhas usam 13 como separador de linha.
; -----------------------------
titulo db "  __  __  ___   ___  _  _",13
       db " |  \/  |/ _ \ / _ \| \| |",13
       db " | |\/| | (_) | (_) | .` |",13
       db " |_|_ |_|\___/ \___/|_|\_|",13
       db " | _ \/_\_   _| _ \/ _ \| |",13
       db " |  _/ _ \| | |   / (_) | |__",13
       db " |_|/_/ \_\_| |_|_\\___/|____|",0

jogar  db "                ",218,196,196,196,196,196,196,196,191,"               ",13
       db "                ",179," JOGAR ",179,"               ",13
       db "                ",192,196,196,196,196,196,196,196,217,"               ",0
       
sair   db "                ",218,196,196,196,196,196,196,196,191,"               ",13
       db "                ",179," SAIR  ",179,"               ",13
       db "                ",192,196,196,196,196,196,196,196,217,"               ",0
       
txt_ajuda   db "Setas: mover/pular Enter: OK Esc: sair",0
TXT_AJUDA_TAM EQU $ - txt_ajuda - 1 ; Comprimento sem o terminador zero.
MENU_AJUDA_COL EQU (TELA_COLUNAS - TXT_AJUDA_TAM) / 2 ; Centraliza a unica linha.

txt_score   db "SCORE ",0

game_over db "      ____     _     __  __  _____      ",13
          db "     / ___|   / \   |  \/  || ____|     ",13
          db "    | |  _   / _ \  | |\/| ||  _|       ",13
          db "    | |_| | / ___ \ | |  | || |___      ",13
          db "     \____|/_/   \_\|_|  |_||_____|     ",13
          db "      ___ __     __ _____  ____   _     ",13
          db "     / _ \\ \   / /| ____||  _ \ | |    ",13
          db "    | | | |\ \ / / |  _|  | |_) || |    ",13
          db "    | |_| | \ V /  | |___ |  _ < |_|    ",13
          db "     \___/   \_/   |_____||_| \_\(_)    ",0
          
txt_final   db "SCORE FINAL ",0
txt_enter   db "Qualquer tecla para voltar ao menu",0
TXT_ENTER_TAM EQU $ - txt_enter - 1 ; Comprimento sem o terminador zero.
FIM_AJUDA_COL EQU (TELA_COLUNAS - TXT_ENTER_TAM) / 2 ; Centraliza a mensagem de retorno.

; ============================================================
; Sprites desenhados manualmente
; ============================================================

jipe db 0,0,0,0,0,0,0,0,0,0,4,0,0,0,0,0,0,0,0,0
     db 0,0,0,0,0,0,0,0,0,0,8,0,0,2,2,2,2,2,0,0
     db 0,0,2,2,2,2,2,2,2,2,2,2,2,2,2,3,3,3,3,0
     db 0,2,2,2,2,2,2,2,2,2,2,2,2,3,3,3,3,3,3,2
     db 0,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
     db 0,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,0
     db 0,8,4,2,2,2,8,4,2,2,2,2,2,2,8,4,2,0,0,0
     db 4,8,8,8,0,4,8,8,8,0,0,0,0,4,8,8,8,0,0,0
     db 8,8,8,4,0,8,8,8,4,0,0,0,0,8,8,8,4,0,0,0
     db 0,4,8,0,0,0,4,8,0,0,0,0,0,0,4,8,0,0,0,0

      ; Variacoes desenhadas, todas medem 14 x 7 pixels.
buraco_01 db 6,6,10,10,10,10,10,10,10,10,10,10,6,6
          db 6,6,10,10,10,10,10,10,10,10,10,10,6,14
          db 14,6,6,6,10,10,10,10,10,10,10,6,6,14
          db 14,14,14,6,6,10,10,10,10,10,10,6,14,14
          db 14,14,14,6,6,10,10,10,10,10,6,14,14,14
          db 14,14,6,14,14,6,10,10,10,6,14,14,14,14
          db 14,14,14,14,14,14,6,6,6,14,14,14,14,14

         
buraco_02 db 6,10,10,10,10,10,10,10,10,10,10,10,6,6
          db 14,6,10,10,10,10,10,10,10,10,6,6,6,14
          db 14,6,6,10,10,10,10,10,10,6,14,14,14,14
          db 14,14,6,6,6,10,10,10,6,6,14,14,14,14
          db 14,14,14,14,6,6,10,6,6,14,14,14,14,14
          db 14,14,14,14,14,6,6,6,14,14,14,14,14,14
          db 14,14,14,14,14,14,6,6,14,14,14,14,14,14


buraco_03 db 6,6,6,10,10,10,10,10,10,10,10,10,6,6
          db 14,14,6,10,10,10,10,10,10,10,10,6,6,14
          db 14,14,6,10,10,10,10,10,10,10,6,6,14,14
          db 14,14,14,6,6,10,10,10,10,6,6,14,14,14
          db 14,14,14,14,6,10,10,10,6,6,14,14,14,14
          db 14,14,14,14,14,6,10,10,6,14,14,14,14,14
          db 14,14,14,14,14,6,6,6,6,14,14,14,14,14

pedra_01 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
         db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
         db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
         db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
         db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
         db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
         db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
         db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
         db 0,0,0,6,8,0,0,0,0,0,0,0,0,0
         db 0,0,0,6,8,0,0,0,0,0,0,0,0,0
         db 0,0,6,6,8,0,0,0,0,0,0,0,0,0
         db 0,0,6,6,8,0,0,0,0,0,0,0,0,0
         db 0,6,6,8,6,0,0,0,0,0,0,0,0,0
         db 6,6,6,6,6,6,8,0,0,0,0,0,0,0

pedra_02 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
         db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
         db 0,0,0,6,6,6,8,0,0,0,0,0,0,0
         db 0,0,6,6,6,6,6,0,8,0,0,0,0,0
         db 0,0,6,8,6,6,6,6,8,0,0,0,0,0
         db 0,0,6,6,6,6,6,8,8,8,0,0,0,0
         db 0,0,6,6,6,6,8,8,8,8,0,0,0,0
         db 0,6,6,6,6,6,8,8,6,8,8,0,0,0
         db 0,6,6,6,6,6,8,6,6,6,8,0,0,0
         db 0,6,6,6,6,8,6,6,6,6,8,0,0,0
         db 0,6,6,6,8,6,6,6,6,8,8,0,0,0
         db 6,6,6,6,6,6,6,6,8,8,8,8,0,0
         db 6,6,6,6,6,6,8,6,6,6,8,8,0,0
         db 6,6,6,6,6,6,6,6,8,8,8,8,8,0

pedra_03 db 0,0,0,0,0,8,8,8,8,0,0,0,0,0
         db 0,0,0,0,6,6,6,6,8,8,0,0,0,0
         db 0,0,0,0,6,6,6,8,8,8,0,0,0,0
         db 0,0,0,6,6,8,8,6,6,8,0,0,0,0
         db 0,0,0,6,6,8,6,6,6,8,8,0,0,0
         db 0,0,0,6,6,6,6,6,8,6,8,0,0,0
         db 0,0,6,6,6,6,6,8,8,6,8,0,0,0
         db 0,6,6,6,6,6,8,6,6,6,8,8,0,0
         db 0,6,6,6,6,6,6,6,6,8,8,8,0,0
         db 0,6,6,6,6,6,6,6,8,8,6,8,8,0
         db 0,6,6,6,8,8,6,6,8,6,6,6,8,0
         db 0,6,6,6,8,6,6,6,6,6,6,6,8,8
         db 6,6,6,6,6,6,6,6,6,6,6,6,6,8
         db 6,6,6,6,6,6,6,6,6,6,6,6,6,6

relogio db 0,0,14,14,14,0,0
        db 0,14,14,7,14,14,0
        db 14,14,14,7,14,14,14
        db 14,14,14,7,14,14,14
        db 14,14,14,7,7,7,14
        db 14,14,14,14,14,14,14
        db 0,14,14,14,14,14,0
        db 0,0,14,14,14,0,0

nave_01 db 0,0,0,0,0,0,5,5,0,0,0,0,0,0
        db 0,0,0,0,5,5,4,4,5,5,0,0,0,0
        db 0,0,0,5,4,4,4,4,4,4,5,0,0,0
        db 0,0,0,5,4,14,4,4,14,4,5,0,0,0
        db 0,0,5,4,4,4,4,4,4,4,4,5,0,0
        db 0,5,4,4,4,4,4,4,4,4,4,4,5,0
        db 5,4,4,4,5,5,5,5,5,5,4,4,4,5
        db 0,0,5,0,0,4,0,0,4,0,0,5,0,0
        db 0,5,0,0,0,0,4,4,0,0,0,0,5,0
        db 0,0,5,0,0,0,0,0,0,0,0,5,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0

nave_02 db 0,0,0,5,5,5,5,0,0,0,0,0,0,0
        db 0,0,5,14,5,5,14,5,0,0,0,0,0,0
        db 0,0,5,14,5,5,14,5,0,0,0,0,0,0
        db 0,0,5,5,5,5,5,5,0,0,0,0,0,0
        db 0,0,5,5,5,5,5,5,0,0,0,0,0,0
        db 0,0,0,5,4,4,5,0,0,0,0,0,0,0
        db 0,0,5,5,0,0,5,5,0,0,0,0,0,0
        db 0,4,5,0,0,0,0,5,4,0,0,0,0,0
        db 5,5,0,0,0,0,0,0,5,5,0,0,0,0
        db 5,0,0,0,0,0,0,0,0,5,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0

nave_03 db 0,0,5,0,0,0,0,0,0,0,0,5,0,0
        db 0,0,5,5,0,0,0,0,0,0,5,5,0,0
        db 0,0,0,5,5,0,0,0,0,5,5,0,0,0
        db 0,0,0,0,5,0,0,0,0,5,0,0,0,0
        db 5,5,14,14,14,14,14,14,14,14,14,14,5,5
        db 0,5,5,14,14,14,14,14,14,14,14,5,5,0
        db 0,0,5,5,14,14,14,14,14,14,5,5,0,0
        db 0,0,0,5,5,14,14,14,14,5,5,0,0,0
        db 0,0,0,0,5,5,5,5,5,5,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0

coracao_03 db 0,0,4,4,0,0,4,4,0,0,4,4,0,0,4,4,0,0
           db 0,0,4,4,0,0,4,4,0,0,4,4,0,0,4,4,0,0
           db 4,4,0,0,4,4,0,0,4,4,4,4,4,4,4,4,4,4
           db 4,4,0,0,4,4,0,0,4,4,4,4,4,4,4,4,4,4
           db 4,4,0,0,4,4,0,0,4,4,4,4,4,4,4,4,4,4
           db 4,4,0,0,4,4,0,0,4,4,4,4,4,4,4,4,4,4
           db 0,0,4,4,0,0,4,4,0,0,4,4,4,4,4,4,0,0
           db 0,0,4,4,0,0,4,4,0,0,4,4,4,4,4,4,0,0
           db 0,0,4,4,0,0,4,4,0,0,4,4,4,4,4,4,0,0
           db 0,0,0,0,4,4,0,0,4,4,0,0,4,4,0,0,0,0
           db 0,0,0,0,4,4,0,0,4,4,0,0,4,4,0,0,0,0

coracao_02 db 0,0,4,4,0,0,4,4,0,0,4,4,0,0,0,0,0,0
           db 0,0,4,4,0,0,4,4,0,0,4,4,0,0,0,0,0,0
           db 4,4,0,0,4,4,4,4,4,4,4,4,4,4,0,0,0,0
           db 4,4,0,0,4,4,4,4,4,4,4,4,4,4,0,0,0,0
           db 4,4,0,0,4,4,4,4,4,4,4,4,4,4,0,0,0,0
           db 4,4,0,0,4,4,4,4,4,4,4,4,4,4,0,0,0,0
           db 0,0,4,4,0,0,4,4,4,4,4,4,0,0,0,0,0,0
           db 0,0,4,4,0,0,4,4,4,4,4,4,0,0,0,0,0,0
           db 0,0,4,4,0,0,4,4,4,4,4,4,0,0,0,0,0,0
           db 0,0,0,0,4,4,0,0,4,4,0,0,0,0,0,0,0,0
           db 0,0,0,0,4,4,0,0,4,4,0,0,0,0,0,0,0,0

coracao_01 db 0,0,4,4,0,0,4,4,0,0,0,0,0,0,0,0,0,0
           db 0,0,4,4,0,0,4,4,0,0,0,0,0,0,0,0,0,0
           db 4,4,4,4,4,4,4,4,4,4,0,0,0,0,0,0,0,0
           db 4,4,4,4,4,4,4,4,4,4,0,0,0,0,0,0,0,0
           db 4,4,4,4,4,4,4,4,4,4,0,0,0,0,0,0,0,0
           db 4,4,4,4,4,4,4,4,4,4,0,0,0,0,0,0,0,0
           db 0,0,4,4,4,4,4,4,0,0,0,0,0,0,0,0,0,0
           db 0,0,4,4,4,4,4,4,0,0,0,0,0,0,0,0,0,0
           db 0,0,4,4,4,4,4,4,0,0,0,0,0,0,0,0,0,0
           db 0,0,0,0,4,4,0,0,0,0,0,0,0,0,0,0,0,0
           db 0,0,0,0,4,4,0,0,0,0,0,0,0,0,0,0,0,0


; Cenario convertido dos bitmaps.
cenario_montanhas db 252 dup(00h), 9 dup(09h), 87 dup(00h), 09h, 9 dup(01h), 4 dup(09h), 38 dup(00h)
        db 204 dup(00h), 3 dup(09h), 44 dup(00h), 09h, 7 dup(01h), 2 dup(09h), 36 dup(00h)
        db 9 dup(09h), 42 dup(00h), 9 dup(01h), 5 dup(09h), 38 dup(00h)
        db 23 dup(00h), 4 dup(09h), 25 dup(00h), 8 dup(09h), 24 dup(00h), 6 dup(09h), 4 dup(01h)
        db 3 dup(09h), 106 dup(00h), 3 dup(09h), 4 dup(01h), 36 dup(00h), 3 dup(09h), 11 dup(01h)
        db 2 dup(09h), 31 dup(00h), 5 dup(09h), 5 dup(01h), 4 dup(09h), 40 dup(00h), 10 dup(01h)
        db 5 dup(09h), 38 dup(00h)
        db 22 dup(00h), 2 dup(09h), 4 dup(01h), 09h, 22 dup(00h), 9 dup(01h), 2 dup(09h)
        db 21 dup(00h), 2 dup(09h), 9 dup(01h), 3 dup(09h), 31 dup(00h), 09h, 4 dup(01h)
        db 67 dup(00h), 6 dup(09h), 5 dup(01h), 32 dup(00h), 4 dup(09h), 12 dup(01h), 3 dup(09h)
        db 29 dup(00h), 4 dup(09h), 9 dup(01h), 3 dup(09h), 40 dup(00h), 13 dup(01h), 2 dup(09h)
        db 38 dup(00h)
        db 22 dup(00h), 2 dup(09h), 5 dup(01h), 22 dup(00h), 9 dup(01h), 2 dup(09h), 21 dup(00h)
        db 09h, 7 dup(01h), 7 dup(09h), 27 dup(00h), 8 dup(01h), 09h, 35 dup(00h), 4 dup(09h)
        db 26 dup(00h), 5 dup(09h), 7 dup(01h), 31 dup(00h), 3 dup(09h), 11 dup(01h), 2 dup(09h)
        db 2 dup(01h), 3 dup(09h), 28 dup(00h), 09h, 12 dup(01h), 2 dup(09h), 39 dup(00h), 09h
        db 8 dup(01h), 4 dup(09h), 2 dup(01h), 3 dup(09h), 37 dup(00h)
        db 22 dup(00h), 7 dup(01h), 09h, 21 dup(00h), 09h, 8 dup(01h), 2 dup(09h), 19 dup(00h)
        db 3 dup(09h), 7 dup(01h), 7 dup(09h), 21 dup(00h), 2 dup(09h), 9 dup(01h), 3 dup(09h)
        db 2 dup(01h), 28 dup(00h), 7 dup(09h), 2 dup(01h), 2 dup(09h), 22 dup(00h), 5 dup(09h)
        db 5 dup(01h), 3 dup(09h), 3 dup(01h), 27 dup(00h), 4 dup(09h), 10 dup(01h), 6 dup(09h)
        db 3 dup(01h), 3 dup(09h), 26 dup(00h), 9 dup(01h), 2 dup(09h), 4 dup(01h), 35 dup(00h)
        db 10 dup(01h), 9 dup(09h), 2 dup(01h), 4 dup(09h), 34 dup(00h)
        db 22 dup(00h), 7 dup(01h), 09h, 20 dup(00h), 09h, 8 dup(01h), 3 dup(09h), 19 dup(00h)
        db 2 dup(09h), 6 dup(01h), 9 dup(09h), 19 dup(00h), 09h, 12 dup(01h), 09h, 4 dup(01h)
        db 27 dup(00h), 4 dup(09h), 6 dup(01h), 2 dup(09h), 20 dup(00h), 6 dup(09h), 4 dup(01h)
        db 6 dup(09h), 2 dup(01h), 09h, 26 dup(00h), 3 dup(09h), 7 dup(01h), 11 dup(09h), 2 dup(01h)
        db 4 dup(09h), 25 dup(00h), 09h, 5 dup(01h), 7 dup(09h), 2 dup(01h), 34 dup(00h)
        db 12 dup(01h), 8 dup(09h), 2 dup(01h), 4 dup(09h), 34 dup(00h)
        db 21 dup(00h), 9 dup(01h), 17 dup(00h), 3 dup(09h), 9 dup(01h), 4 dup(09h), 18 dup(00h)
        db 09h, 6 dup(01h), 10 dup(09h), 15 dup(00h), 15 dup(01h), 3 dup(09h), 4 dup(01h)
        db 2 dup(09h), 22 dup(00h), 3 dup(09h), 9 dup(01h), 3 dup(09h), 17 dup(00h), 5 dup(09h)
        db 8 dup(01h), 7 dup(09h), 3 dup(01h), 24 dup(00h), 4 dup(09h), 7 dup(01h), 11 dup(09h)
        db 2 dup(01h), 4 dup(09h), 25 dup(00h), 09h, 8 dup(01h), 4 dup(09h), 2 dup(01h), 09h
        db 33 dup(00h), 11 dup(01h), 9 dup(09h), 2 dup(01h), 4 dup(09h), 34 dup(00h)
        db 21 dup(00h), 5 dup(01h), 2 dup(09h), 2 dup(01h), 16 dup(00h), 09h, 6 dup(01h), 3 dup(09h)
        db 3 dup(01h), 4 dup(09h), 18 dup(00h), 7 dup(01h), 10 dup(09h), 12 dup(00h), 16 dup(01h)
        db 5 dup(09h), 4 dup(01h), 2 dup(09h), 21 dup(00h), 3 dup(09h), 8 dup(01h), 5 dup(09h)
        db 16 dup(00h), 3 dup(09h), 9 dup(01h), 10 dup(09h), 5 dup(01h), 19 dup(00h), 5 dup(09h)
        db 7 dup(01h), 12 dup(09h), 2 dup(01h), 5 dup(09h), 24 dup(00h), 09h, 4 dup(01h), 09h
        db 2 dup(01h), 5 dup(09h), 2 dup(01h), 2 dup(09h), 32 dup(00h), 9 dup(01h), 11 dup(09h)
        db 5 dup(01h), 2 dup(09h), 33 dup(00h)
        db 21 dup(00h), 6 dup(01h), 09h, 2 dup(01h), 15 dup(00h), 09h, 8 dup(01h), 2 dup(09h)
        db 2 dup(01h), 5 dup(09h), 18 dup(00h), 7 dup(01h), 10 dup(09h), 11 dup(00h), 16 dup(01h)
        db 6 dup(09h), 4 dup(01h), 2 dup(09h), 21 dup(00h), 3 dup(09h), 8 dup(01h), 5 dup(09h)
        db 15 dup(00h), 3 dup(09h), 9 dup(01h), 13 dup(09h), 2 dup(01h), 2 dup(09h), 17 dup(00h)
        db 5 dup(09h), 6 dup(01h), 14 dup(09h), 2 dup(01h), 6 dup(09h), 23 dup(00h), 09h, 6 dup(01h)
        db 6 dup(09h), 2 dup(01h), 2 dup(09h), 32 dup(00h), 9 dup(01h), 12 dup(09h), 4 dup(01h)
        db 5 dup(09h), 30 dup(00h)
        db 20 dup(00h), 09h, 9 dup(01h), 15 dup(00h), 11 dup(01h), 7 dup(09h), 18 dup(00h)
        db 6 dup(01h), 11 dup(09h), 10 dup(00h), 15 dup(01h), 8 dup(09h), 7 dup(01h), 19 dup(00h)
        db 4 dup(09h), 6 dup(01h), 7 dup(09h), 13 dup(00h), 2 dup(09h), 11 dup(01h), 16 dup(09h)
        db 2 dup(01h), 18 dup(09h), 8 dup(01h), 17 dup(09h), 3 dup(01h), 6 dup(09h), 21 dup(00h)
        db 09h, 4 dup(01h), 8 dup(09h), 3 dup(01h), 09h, 29 dup(00h), 11 dup(01h), 15 dup(09h)
        db 4 dup(01h), 6 dup(09h), 27 dup(00h)
        db 19 dup(00h), 2 dup(09h), 8 dup(01h), 09h, 15 dup(00h), 09h, 3 dup(01h), 3 dup(09h)
        db 2 dup(01h), 9 dup(09h), 18 dup(00h), 09h, 4 dup(01h), 14 dup(09h), 8 dup(00h)
        db 10 dup(01h), 14 dup(09h), 6 dup(01h), 18 dup(00h), 2 dup(09h), 8 dup(01h), 7 dup(09h)
        db 13 dup(00h), 2 dup(09h), 8 dup(01h), 38 dup(09h), 9 dup(01h), 20 dup(09h), 3 dup(01h)
        db 5 dup(09h), 20 dup(00h), 09h, 3 dup(01h), 10 dup(09h), 2 dup(01h), 09h, 27 dup(00h)
        db 5 dup(01h), 09h, 7 dup(01h), 16 dup(09h), 4 dup(01h), 7 dup(09h), 25 dup(00h)
        db 18 dup(00h), 2 dup(09h), 9 dup(01h), 09h, 12 dup(00h), 2 dup(09h), 4 dup(01h), 4 dup(09h)
        db 2 dup(01h), 9 dup(09h), 18 dup(00h), 09h, 5 dup(01h), 13 dup(09h), 7 dup(00h), 9 dup(01h)
        db 17 dup(09h), 5 dup(01h), 17 dup(00h), 3 dup(09h), 7 dup(01h), 7 dup(09h), 13 dup(00h)
        db 09h, 9 dup(01h), 35 dup(09h), 10 dup(01h), 25 dup(09h), 3 dup(01h), 5 dup(09h)
        db 16 dup(00h), 09h, 8 dup(01h), 7 dup(09h), 2 dup(01h), 09h, 27 dup(00h), 13 dup(01h)
        db 16 dup(09h), 10 dup(01h), 3 dup(09h), 23 dup(00h)
        db 18 dup(00h), 09h, 5 dup(01h), 4 dup(09h), 2 dup(01h), 2 dup(09h), 7 dup(00h), 09h
        db 5 dup(01h), 5 dup(09h), 4 dup(01h), 9 dup(09h), 16 dup(00h), 7 dup(01h), 14 dup(09h)
        db 5 dup(00h), 7 dup(01h), 21 dup(09h), 2 dup(01h), 09h, 2 dup(01h), 17 dup(00h), 3 dup(09h)
        db 4 dup(01h), 09h, 2 dup(01h), 6 dup(09h), 12 dup(00h), 8 dup(01h), 39 dup(09h), 6 dup(01h)
        db 30 dup(09h), 4 dup(01h), 3 dup(09h), 14 dup(00h), 3 dup(09h), 4 dup(01h), 3 dup(09h)
        db 3 dup(01h), 5 dup(09h), 3 dup(01h), 2 dup(09h), 25 dup(00h), 12 dup(01h), 21 dup(09h)
        db 2 dup(01h), 2 dup(09h), 3 dup(01h), 4 dup(09h), 21 dup(00h)
        db 17 dup(00h), 2 dup(09h), 5 dup(01h), 4 dup(09h), 4 dup(01h), 8 dup(09h), 4 dup(01h)
        db 6 dup(09h), 2 dup(01h), 10 dup(09h), 17 dup(00h), 7 dup(01h), 14 dup(09h), 3 dup(00h)
        db 9 dup(01h), 21 dup(09h), 5 dup(01h), 09h, 16 dup(00h), 09h, 5 dup(01h), 2 dup(09h)
        db 2 dup(01h), 6 dup(09h), 11 dup(00h), 9 dup(01h), 75 dup(09h), 4 dup(01h), 3 dup(09h)
        db 14 dup(00h), 2 dup(09h), 9 dup(01h), 8 dup(09h), 3 dup(01h), 09h, 25 dup(00h)
        db 10 dup(01h), 24 dup(09h), 7 dup(01h), 3 dup(09h), 21 dup(00h)
        db 17 dup(00h), 09h, 5 dup(01h), 7 dup(09h), 2 dup(01h), 17 dup(09h), 3 dup(01h), 9 dup(09h)
        db 18 dup(00h), 2 dup(09h), 5 dup(01h), 12 dup(09h), 12 dup(01h), 24 dup(09h), 5 dup(01h)
        db 09h, 15 dup(00h), 09h, 4 dup(01h), 2 dup(09h), 4 dup(01h), 4 dup(09h), 10 dup(00h), 09h
        db 9 dup(01h), 78 dup(09h), 4 dup(01h), 4 dup(09h), 10 dup(00h), 2 dup(09h), 8 dup(01h)
        db 11 dup(09h), 3 dup(01h), 23 dup(00h), 09h, 10 dup(01h), 27 dup(09h), 2 dup(01h), 09h
        db 8 dup(01h), 3 dup(09h), 15 dup(00h)
        db 17 dup(00h), 09h, 5 dup(01h), 25 dup(09h), 2 dup(01h), 11 dup(09h), 17 dup(00h)
        db 3 dup(09h), 4 dup(01h), 19 dup(09h), 3 dup(01h), 29 dup(09h), 3 dup(01h), 09h
        db 15 dup(00h), 09h, 3 dup(01h), 4 dup(09h), 2 dup(01h), 5 dup(09h), 10 dup(00h), 09h
        db 7 dup(01h), 82 dup(09h), 2 dup(01h), 5 dup(09h), 8 dup(00h), 3 dup(09h), 3 dup(01h)
        db 3 dup(09h), 2 dup(01h), 13 dup(09h), 2 dup(01h), 4 dup(09h), 15 dup(00h), 13 dup(01h)
        db 29 dup(09h), 2 dup(01h), 6 dup(09h), 3 dup(01h), 2 dup(09h), 15 dup(00h)
        db 17 dup(00h), 09h, 4 dup(01h), 26 dup(09h), 2 dup(01h), 11 dup(09h), 17 dup(00h)
        db 3 dup(09h), 7 dup(01h), 48 dup(09h), 3 dup(01h), 2 dup(09h), 14 dup(00h), 09h
        db 10 dup(01h), 4 dup(09h), 17 dup(01h), 33 dup(09h), 4 dup(01h), 47 dup(09h), 3 dup(01h)
        db 4 dup(09h), 7 dup(00h), 09h, 6 dup(01h), 09h, 3 dup(01h), 13 dup(09h), 2 dup(01h)
        db 4 dup(09h), 15 dup(00h), 13 dup(01h), 29 dup(09h), 3 dup(01h), 6 dup(09h), 5 dup(01h)
        db 14 dup(00h)
        db 17 dup(00h), 09h, 5 dup(01h), 25 dup(09h), 2 dup(01h), 13 dup(09h), 14 dup(00h)
        db 4 dup(09h), 3 dup(01h), 52 dup(09h), 3 dup(01h), 2 dup(09h), 14 dup(00h), 09h, 4 dup(01h)
        db 2 dup(09h), 2 dup(01h), 6 dup(09h), 9 dup(01h), 41 dup(09h), 4 dup(01h), 48 dup(09h)
        db 2 dup(01h), 4 dup(09h), 6 dup(00h), 2 dup(09h), 5 dup(01h), 09h, 2 dup(01h), 15 dup(09h)
        db 2 dup(01h), 12 dup(09h), 7 dup(00h), 12 dup(01h), 31 dup(09h), 3 dup(01h), 8 dup(09h)
        db 2 dup(01h), 3 dup(09h), 11 dup(00h)
        db 15 dup(00h), 3 dup(09h), 5 dup(01h), 25 dup(09h), 2 dup(01h), 15 dup(09h), 12 dup(00h)
        db 09h, 7 dup(01h), 52 dup(09h), 3 dup(01h), 09h, 14 dup(00h), 09h, 4 dup(01h), 2 dup(09h)
        db 3 dup(01h), 4 dup(09h), 10 dup(01h), 39 dup(09h), 6 dup(01h), 48 dup(09h), 4 dup(01h)
        db 3 dup(09h), 5 dup(00h), 2 dup(09h), 4 dup(01h), 09h, 3 dup(01h), 16 dup(09h), 5 dup(01h)
        db 9 dup(09h), 6 dup(00h), 12 dup(01h), 42 dup(09h), 3 dup(01h), 2 dup(09h), 11 dup(00h)
        db 14 dup(00h), 4 dup(09h), 4 dup(01h), 24 dup(09h), 2 dup(01h), 21 dup(09h), 8 dup(00h)
        db 6 dup(01h), 54 dup(09h), 3 dup(01h), 09h, 13 dup(00h), 09h, 9 dup(01h), 5 dup(09h)
        db 4 dup(01h), 45 dup(09h), 4 dup(01h), 52 dup(09h), 2 dup(01h), 5 dup(09h), 2 dup(00h)
        db 2 dup(09h), 3 dup(01h), 3 dup(09h), 3 dup(01h), 20 dup(09h), 2 dup(01h), 14 dup(09h)
        db 2 dup(01h), 09h, 3 dup(01h), 49 dup(09h), 3 dup(01h), 09h, 11 dup(00h)
        db 14 dup(00h), 3 dup(09h), 4 dup(01h), 24 dup(09h), 2 dup(01h), 23 dup(09h), 7 dup(00h)
        db 09h, 5 dup(01h), 54 dup(09h), 3 dup(01h), 2 dup(09h), 12 dup(00h), 09h, 4 dup(01h), 09h
        db 3 dup(01h), 6 dup(09h), 3 dup(01h), 46 dup(09h), 4 dup(01h), 62 dup(09h), 4 dup(01h)
        db 3 dup(09h), 2 dup(01h), 21 dup(09h), 2 dup(01h), 15 dup(09h), 3 dup(01h), 52 dup(09h)
        db 3 dup(01h), 09h, 10 dup(00h)
        db 13 dup(00h), 09h, 6 dup(01h), 23 dup(09h), 3 dup(01h), 24 dup(09h), 7 dup(00h)
        db 2 dup(09h), 5 dup(01h), 52 dup(09h), 3 dup(01h), 3 dup(09h), 12 dup(00h), 7 dup(01h)
        db 56 dup(09h), 4 dup(01h), 62 dup(09h), 3 dup(01h), 4 dup(09h), 2 dup(01h), 96 dup(09h)
        db 3 dup(01h), 7 dup(09h), 2 dup(00h)
        db 12 dup(00h), 2 dup(09h), 4 dup(01h), 24 dup(09h), 2 dup(01h), 27 dup(09h), 6 dup(00h)
        db 7 dup(01h), 53 dup(09h), 2 dup(01h), 3 dup(09h), 9 dup(00h), 3 dup(09h), 4 dup(01h)
        db 59 dup(09h), 3 dup(01h), 68 dup(09h), 3 dup(01h), 98 dup(09h), 2 dup(01h), 9 dup(09h)
        db 11 dup(00h), 3 dup(09h), 2 dup(01h), 57 dup(09h), 3 dup(00h), 2 dup(09h), 5 dup(01h)
        db 59 dup(09h), 8 dup(00h), 2 dup(09h), 5 dup(01h), 57 dup(09h), 5 dup(01h), 69 dup(09h)
        db 01h, 111 dup(09h)
        db 10 dup(00h), 63 dup(09h), 3 dup(00h), 09h, 5 dup(01h), 65 dup(09h), 7 dup(01h)
        db 60 dup(09h), 4 dup(01h), 104 dup(09h), 4 dup(01h), 74 dup(09h)
        db 9 dup(00h), 67 dup(09h), 4 dup(01h), 62 dup(09h), 7 dup(01h), 64 dup(09h), 2 dup(01h)
        db 106 dup(09h), 5 dup(01h), 74 dup(09h)
        db 7 dup(00h), 67 dup(09h), 6 dup(01h), 132 dup(09h), 4 dup(01h), 102 dup(09h), 8 dup(01h)
        db 74 dup(09h)
        db 6 dup(00h), 65 dup(09h), 8 dup(01h), 135 dup(09h), 2 dup(01h), 101 dup(09h), 10 dup(01h)
        db 73 dup(09h)
        db 4 dup(00h), 66 dup(09h), 9 dup(01h), 236 dup(09h), 7 dup(01h), 3 dup(09h), 2 dup(01h)
        db 73 dup(09h)
        db 3 dup(00h), 64 dup(09h), 11 dup(01h), 236 dup(09h), 6 dup(01h), 5 dup(09h), 3 dup(01h)
        db 72 dup(09h)
        db 65 dup(09h), 10 dup(01h), 238 dup(09h), 4 dup(01h), 11 dup(09h), 2 dup(01h), 70 dup(09h)
        db 309 dup(09h), 8 dup(01h), 12 dup(09h), 4 dup(01h), 67 dup(09h)
        db 309 dup(09h), 5 dup(01h), 17 dup(09h), 4 dup(01h), 65 dup(09h)
        db 307 dup(09h), 6 dup(01h), 20 dup(09h), 2 dup(01h), 65 dup(09h)
        db 305 dup(09h), 6 dup(01h), 22 dup(09h), 6 dup(01h), 61 dup(09h)
        db 305 dup(09h), 5 dup(01h), 90 dup(09h)
        db 304 dup(09h), 6 dup(01h), 90 dup(09h)
        db 302 dup(09h), 5 dup(01h), 93 dup(09h)
        db 400 dup(09h)
        db 400 dup(09h)
        db 400 dup(09h)
        db 400 dup(09h)
        db 400 dup(09h)
        db 400 dup(09h)
        db 400 dup(09h)
        db 400 dup(09h)
        db 400 dup(09h)

cenario_terreno db 400 dup(00h)
        db 400 dup(00h)
        db 400 dup(00h)
        db 400 dup(00h)
        db 400 dup(00h)
        db 400 dup(00h)
        db 400 dup(00h)
        db 335 dup(00h), 4 dup(02h), 61 dup(00h)
        db 333 dup(00h), 7 dup(02h), 2 dup(0Ah), 58 dup(00h)
        db 333 dup(00h), 8 dup(02h), 2 dup(0Ah), 57 dup(00h)
        db 89 dup(00h), 3 dup(0Ah), 117 dup(00h), 3 dup(02h), 2 dup(0Ah), 117 dup(00h), 11 dup(02h)
        db 4 dup(0Ah), 54 dup(00h)
        db 86 dup(00h), 2 dup(0Ah), 4 dup(02h), 0Ah, 114 dup(00h), 6 dup(02h), 0Ah, 115 dup(00h)
        db 7 dup(02h), 5 dup(0Ah), 3 dup(02h), 3 dup(0Ah), 53 dup(00h)
        db 83 dup(00h), 0Ah, 10 dup(02h), 0Ah, 110 dup(00h), 6 dup(02h), 2 dup(0Ah), 2 dup(02h)
        db 2 dup(0Ah), 19 dup(00h), 7 dup(02h), 0Ah, 61 dup(00h), 3 dup(02h), 18 dup(00h)
        db 10 dup(02h), 7 dup(0Ah), 2 dup(02h), 5 dup(0Ah), 50 dup(00h)
        db 79 dup(00h), 4 dup(0Ah), 7 dup(02h), 2 dup(0Ah), 3 dup(02h), 5 dup(0Ah), 103 dup(00h)
        db 2 dup(0Ah), 5 dup(02h), 5 dup(0Ah), 2 dup(02h), 3 dup(0Ah), 14 dup(00h), 11 dup(02h)
        db 2 dup(0Ah), 56 dup(00h), 2 dup(0Ah), 3 dup(02h), 0Ah, 02h, 15 dup(00h), 9 dup(02h)
        db 20 dup(0Ah), 46 dup(00h)
        db 78 dup(00h), 2 dup(0Ah), 8 dup(02h), 6 dup(0Ah), 3 dup(02h), 4 dup(0Ah), 101 dup(00h)
        db 0Ah, 5 dup(02h), 13 dup(0Ah), 10 dup(00h), 9 dup(02h), 3 dup(0Ah), 4 dup(02h), 2 dup(0Ah)
        db 54 dup(00h), 7 dup(02h), 0Ah, 13 dup(00h), 9 dup(02h), 23 dup(0Ah), 44 dup(00h)
        db 75 dup(00h), 10 dup(02h), 12 dup(0Ah), 3 dup(02h), 5 dup(0Ah), 94 dup(00h), 2 dup(0Ah)
        db 6 dup(02h), 19 dup(0Ah), 3 dup(00h), 10 dup(02h), 7 dup(0Ah), 2 dup(02h), 3 dup(0Ah)
        db 50 dup(00h), 2 dup(0Ah), 8 dup(02h), 2 dup(0Ah), 10 dup(00h), 9 dup(02h), 26 dup(0Ah)
        db 42 dup(00h)
        db 73 dup(00h), 0Ah, 10 dup(02h), 22 dup(0Ah), 92 dup(00h), 2 dup(0Ah), 6 dup(02h)
        db 21 dup(0Ah), 00h, 0Ah, 8 dup(02h), 16 dup(0Ah), 47 dup(00h), 12 dup(02h), 2 dup(0Ah)
        db 8 dup(00h), 9 dup(02h), 28 dup(0Ah), 41 dup(00h)
        db 70 dup(00h), 2 dup(0Ah), 10 dup(02h), 27 dup(0Ah), 87 dup(00h), 2 dup(0Ah), 6 dup(02h)
        db 23 dup(0Ah), 7 dup(02h), 23 dup(0Ah), 41 dup(00h), 18 dup(02h), 0Ah, 00h, 11 dup(02h)
        db 33 dup(0Ah), 38 dup(00h)
        db 68 dup(00h), 2 dup(0Ah), 10 dup(02h), 33 dup(0Ah), 80 dup(00h), 2 dup(0Ah), 5 dup(02h)
        db 25 dup(0Ah), 5 dup(02h), 30 dup(0Ah), 37 dup(00h), 20 dup(02h), 0Ah, 10 dup(02h)
        db 36 dup(0Ah), 36 dup(00h)
        db 67 dup(00h), 0Ah, 10 dup(02h), 37 dup(0Ah), 76 dup(00h), 2 dup(0Ah), 5 dup(02h)
        db 26 dup(0Ah), 5 dup(02h), 32 dup(0Ah), 35 dup(00h), 29 dup(02h), 40 dup(0Ah), 35 dup(00h)
        db 63 dup(00h), 12 dup(02h), 43 dup(0Ah), 71 dup(00h), 6 dup(02h), 27 dup(0Ah), 6 dup(02h)
        db 38 dup(0Ah), 28 dup(00h), 31 dup(02h), 44 dup(0Ah), 31 dup(00h)
        db 61 dup(00h), 11 dup(02h), 49 dup(0Ah), 66 dup(00h), 5 dup(02h), 28 dup(0Ah), 7 dup(02h)
        db 41 dup(0Ah), 25 dup(00h), 30 dup(02h), 47 dup(0Ah), 30 dup(00h)
        db 58 dup(00h), 15 dup(02h), 51 dup(0Ah), 61 dup(00h), 6 dup(02h), 28 dup(0Ah), 6 dup(02h)
        db 48 dup(0Ah), 18 dup(00h), 20 dup(02h), 3 dup(0Ah), 8 dup(02h), 50 dup(0Ah), 28 dup(00h)
        db 54 dup(00h), 2 dup(0Ah), 15 dup(02h), 58 dup(0Ah), 52 dup(00h), 2 dup(0Ah), 6 dup(02h)
        db 29 dup(0Ah), 6 dup(02h), 53 dup(0Ah), 12 dup(00h), 16 dup(02h), 8 dup(0Ah), 8 dup(02h)
        db 56 dup(0Ah), 23 dup(00h)
        db 54 dup(00h), 14 dup(02h), 62 dup(0Ah), 50 dup(00h), 2 dup(0Ah), 5 dup(02h), 29 dup(0Ah)
        db 6 dup(02h), 56 dup(0Ah), 9 dup(00h), 15 dup(02h), 10 dup(0Ah), 8 dup(02h), 58 dup(0Ah)
        db 22 dup(00h)
        db 52 dup(00h), 14 dup(02h), 67 dup(0Ah), 45 dup(00h), 0Ah, 7 dup(02h), 27 dup(0Ah)
        db 8 dup(02h), 62 dup(0Ah), 3 dup(00h), 2 dup(0Ah), 14 dup(02h), 8 dup(0Ah), 10 dup(02h)
        db 56 dup(0Ah), 3 dup(02h), 21 dup(00h)
        db 50 dup(00h), 0Ah, 10 dup(02h), 73 dup(0Ah), 02h, 42 dup(00h), 0Ah, 5 dup(02h)
        db 28 dup(0Ah), 8 dup(02h), 68 dup(0Ah), 12 dup(02h), 10 dup(0Ah), 9 dup(02h), 59 dup(0Ah)
        db 3 dup(02h), 00h, 0Ah, 18 dup(00h)
        db 46 dup(00h), 11 dup(02h), 76 dup(0Ah), 3 dup(02h), 3 dup(0Ah), 35 dup(00h), 7 dup(02h)
        db 29 dup(0Ah), 6 dup(02h), 69 dup(0Ah), 12 dup(02h), 11 dup(0Ah), 9 dup(02h), 61 dup(0Ah)
        db 4 dup(02h), 3 dup(0Ah), 15 dup(00h)
        db 43 dup(00h), 0Ah, 8 dup(02h), 83 dup(0Ah), 3 dup(02h), 3 dup(0Ah), 31 dup(00h), 0Ah
        db 7 dup(02h), 29 dup(0Ah), 7 dup(02h), 68 dup(0Ah), 11 dup(02h), 12 dup(0Ah), 9 dup(02h)
        db 62 dup(0Ah), 5 dup(02h), 5 dup(0Ah), 12 dup(00h)
        db 41 dup(00h), 0Ah, 6 dup(02h), 89 dup(0Ah), 3 dup(02h), 3 dup(0Ah), 28 dup(00h), 0Ah
        db 4 dup(02h), 30 dup(0Ah), 8 dup(02h), 67 dup(0Ah), 12 dup(02h), 12 dup(0Ah), 9 dup(02h)
        db 66 dup(0Ah), 6 dup(02h), 4 dup(0Ah), 10 dup(00h)
        db 37 dup(00h), 9 dup(02h), 8 dup(0Ah), 3 dup(02h), 81 dup(0Ah), 3 dup(02h), 5 dup(0Ah)
        db 23 dup(00h), 7 dup(02h), 28 dup(0Ah), 9 dup(02h), 66 dup(0Ah), 12 dup(02h), 13 dup(0Ah)
        db 9 dup(02h), 70 dup(0Ah), 5 dup(02h), 3 dup(0Ah), 9 dup(00h)
        db 34 dup(00h), 10 dup(02h), 8 dup(0Ah), 7 dup(02h), 82 dup(0Ah), 2 dup(02h), 7 dup(0Ah)
        db 15 dup(00h), 3 dup(0Ah), 7 dup(02h), 27 dup(0Ah), 9 dup(02h), 66 dup(0Ah), 12 dup(02h)
        db 14 dup(0Ah), 9 dup(02h), 74 dup(0Ah), 4 dup(02h), 4 dup(0Ah), 6 dup(00h)
        db 31 dup(00h), 3 dup(0Ah), 7 dup(02h), 4 dup(0Ah), 12 dup(02h), 97 dup(0Ah), 10 dup(00h)
        db 9 dup(02h), 28 dup(0Ah), 7 dup(02h), 68 dup(0Ah), 13 dup(02h), 12 dup(0Ah), 7 dup(02h)
        db 88 dup(0Ah), 4 dup(00h)
        db 29 dup(00h), 5 dup(0Ah), 3 dup(02h), 7 dup(0Ah), 9 dup(02h), 103 dup(0Ah), 7 dup(00h)
        db 6 dup(02h), 32 dup(0Ah), 5 dup(02h), 69 dup(0Ah), 12 dup(02h), 12 dup(0Ah), 7 dup(02h)
        db 92 dup(0Ah), 2 dup(00h)
        db 26 dup(00h), 15 dup(0Ah), 10 dup(02h), 106 dup(0Ah), 5 dup(00h), 5 dup(02h), 31 dup(0Ah)
        db 6 dup(02h), 68 dup(0Ah), 12 dup(02h), 14 dup(0Ah), 6 dup(02h), 94 dup(0Ah), 2 dup(00h)
        db 22 dup(00h), 18 dup(0Ah), 7 dup(02h), 114 dup(0Ah), 5 dup(02h), 29 dup(0Ah), 7 dup(02h)
        db 70 dup(0Ah), 10 dup(02h), 13 dup(0Ah), 7 dup(02h), 98 dup(0Ah)
        db 19 dup(00h), 20 dup(0Ah), 3 dup(02h), 118 dup(0Ah), 4 dup(02h), 30 dup(0Ah), 3 dup(02h)
        db 0Ah, 02h, 72 dup(0Ah), 6 dup(02h), 2 dup(0Ah), 02h, 13 dup(0Ah), 5 dup(02h), 102 dup(0Ah)
        db 17 dup(00h), 22 dup(0Ah), 02h, 119 dup(0Ah), 4 dup(02h), 107 dup(0Ah), 5 dup(02h)
        db 16 dup(0Ah), 3 dup(02h), 106 dup(0Ah)
        db 13 dup(00h), 255 dup(0Ah), 5 dup(02h), 127 dup(0Ah)
        db 11 dup(00h), 255 dup(0Ah), 4 dup(02h), 130 dup(0Ah)
        db 7 dup(00h), 257 dup(0Ah), 6 dup(02h), 130 dup(0Ah)
        db 4 dup(00h), 259 dup(0Ah), 2 dup(02h), 135 dup(0Ah)
        db 3 dup(00h), 259 dup(0Ah), 2 dup(02h), 136 dup(0Ah)
        db 400 dup(0Ah)
        db 400 dup(0Ah)
        db 400 dup(0Ah)
        db 400 dup(0Ah)
        db 400 dup(0Ah)

; Buffer separado da memoria de video: o quadro e montado aqui antes de aparecer.
BUFFER_VIDEO SEGMENT PARA PUBLIC 'BUFFER'
buffer_video db 64000 dup(?)
BUFFER_VIDEO ENDS

.code

inicio:
    mov ax, @data
    mov ds, ax
    call MenuPrincipal
    call ModoTexto
    mov ax, 4C00h
    int 21h

; ------------------------------------------------------------
; Funcao: ativa modo de video 13h.
; Entrada: nenhuma.
; Saida: ES aponta para A000h.
; ------------------------------------------------------------
ModoVideo PROC
    mov ax, 0013h
    int 10h
    mov ax, SEG_VIDEO
    mov es, ax
    mov segmento_desenho, ax
    ret
ModoVideo ENDP

; ------------------------------------------------------------
; Funcao: retorna ao modo texto 03h.
; Entrada: nenhuma.
; Saida: tela volta ao texto.
; ------------------------------------------------------------
ModoTexto PROC
    mov ax, 0003h
    int 10h
    ret
ModoTexto ENDP

; ------------------------------------------------------------
; Funcao: limpa toda a tela grafica com preto.
; Entrada: segmento_desenho define o destino do desenho.
; Saida: destino grafico preenchido com 00h.
; ------------------------------------------------------------
LimpaTela PROC
    push ax
    push cx
    push di
    mov ax, segmento_desenho
    mov es, ax
    xor di, di
    xor ax, ax
    mov cx, 32000
    rep stosw
    pop di
    pop cx
    pop ax
    ret
LimpaTela ENDP

; ------------------------------------------------------------
; Funcao: calcula offset de video.
; Entrada: AX = y, BX = x.
; Saida: DI = y * 320 + x, valido para video ou buffer.
; ------------------------------------------------------------
CalculaOffset PROC
    push ax
    push bx
    push dx
    mov dx, ax
    shl ax, 6
    shl dx, 8
    add ax, dx
    add ax, bx
    mov di, ax
    pop dx
    pop bx
    pop ax
    ret
CalculaOffset ENDP

; ------------------------------------------------------------
; Funcao: desenha retangulo preenchido.
; Entrada: AX = x, BX = y, CX = largura, DX = altura, SI = cor.
; Saida: pixels escritos na tela.
; ------------------------------------------------------------
DesenhaRet PROC
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp

    ; BP guarda a linha atual e BX preserva a coluna inicial.
    mov bp, bx
    mov bx, ax
    mov ax, segmento_desenho
    mov es, ax
DR_Linha:
    cmp dx, 0
    je DR_Fim
    mov ax, bp
    call CalculaOffset
    push cx
    mov ax, si
    rep stosb
    pop cx
    inc bp
    dec dx
    jmp DR_Linha
DR_Fim:
    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DesenhaRet ENDP

; ------------------------------------------------------------
; Funcao: desenha sprite com transparencia.
; Entrada: SI = bitmap, AX = x, BX = y, CX = largura, DX = altura.
; Saida: pixels diferentes de 00h sao copiados para a tela.
; ------------------------------------------------------------
DesenhaSprite PROC
    push di
    push bp

    mov bp, bx
    mov bx, ax
    mov ax, segmento_desenho
    mov es, ax
DS_Linha:
    cmp dx, 0
    je DS_Fim
    mov ax, bp
    call CalculaOffset
    push cx
DS_Coluna:
    lodsb
    cmp al, 0
    je DS_Transp
    mov es:[di], al
DS_Transp:
    inc di
    loop DS_Coluna
    pop cx
    inc bp
    dec dx
    jmp DS_Linha
DS_Fim:
    pop bp
    pop di
    ret
DesenhaSprite ENDP

; ------------------------------------------------------------
; Funcao: escreve texto em modo grafico usando BIOS.
; O caractere 13 inicia uma nova linha na mesma coluna.
; Entrada: texto_ptr, texto_linha, texto_col, texto_cor.
; Saida: string terminada em 0 exibida na tela.
; ------------------------------------------------------------
EscreveTexto PROC
    push ax
    push bx
    push cx
    push dx
    push si
    push bp
    push es

    mov si, texto_ptr
ET_ProximaLinha:
    mov bp, si
    xor cx, cx
ET_Conta:
    mov al, [si]
    cmp al, 0
    je ET_Imprime
    cmp al, 13
    je ET_Imprime
    inc si
    inc cx
    jmp ET_Conta

ET_Imprime:
    cmp cx, 0
    je ET_AposLinha
    mov ax, ds
    mov es, ax
    push si
    mov ax, 1300h
    mov bh, 0
    mov bl, texto_cor
    mov dh, texto_linha
    mov dl, texto_col
    int 10h
    pop si
ET_AposLinha:
    mov al, [si]
    cmp al, 0
    je ET_Fim
    inc si
    cmp byte ptr [si], 10
    jne ET_IncrementaLinha
    inc si
ET_IncrementaLinha:
    inc texto_linha
    jmp ET_ProximaLinha
ET_Fim:
    pop es
    pop bp
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
EscreveTexto ENDP

; ------------------------------------------------------------
; Funcao: converte AX para texto decimal com 5 digitos.
; Entrada: AX = numero.
; Saida: num_buf preenchido.
; ------------------------------------------------------------
ConverteNumero PROC
    push ax
    push bx
    push cx
    push dx
    push di
    mov bx, 10
    mov cx, 5
    lea di, num_buf+4
CN_Loop:
    xor dx, dx
    div bx
    add dl, '0'
    mov [di], dl
    dec di
    loop CN_Loop
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret
ConverteNumero ENDP

; ------------------------------------------------------------
; Funcao: mostra uma string em uma posicao.
; Entrada: SI=texto, DH=linha, DL=coluna, BL=cor.
; Saida: texto exibido.
; ------------------------------------------------------------
PrintAt PROC
    mov texto_ptr, si
    mov texto_linha, dh
    mov texto_col, dl
    mov texto_cor, bl
    call EscreveTexto
    ret
PrintAt ENDP

; ------------------------------------------------------------
; Funcao: esvazia o buffer do teclado.
; Entrada: nenhuma.
; Saida: remove teclas pendentes para evitar pulos de tela.
; ------------------------------------------------------------
LimpaTeclado PROC
    push ax
LT_Loop:
    mov ah, 01h
    int 16h
    jz LT_Fim
    mov ah, 00h
    int 16h
    jmp LT_Loop
LT_Fim:
    pop ax
    ret
LimpaTeclado ENDP

; ------------------------------------------------------------
; Funcao: desenha os sprites decorativos da tela inicial.
; Entrada: menu_anim_x indica o deslocamento horizontal do grupo.
; Saida: jipe e tres tipos de nave aparecem entre titulo e menu.
; ------------------------------------------------------------
DesenhaDecoracaoMenu PROC
    ; O mesmo deslocamento e aplicado aos quatro sprites.
    mov si, OFFSET jipe
    mov ax, menu_anim_x
    mov bx, JIPE_MENU_Y
    mov cx, JIPE_LARG
    mov dx, JIPE_ALT
    cmp ax, JIPE_MENU_MAX_X
    ja DDM_Nave1
    call DesenhaSprite

DDM_Nave1:
    mov si, OFFSET nave_01
    mov ax, menu_anim_x
    add ax, MENU_NAVE_1_X
    mov bx, MENU_NAVE_Y
    mov cx, NAVE_LARG
    mov dx, NAVE_ALT
    cmp ax, NAVE_MAX_X
    ja DDM_Nave2
    call DesenhaSprite

DDM_Nave2:
    mov si, OFFSET nave_02
    mov ax, menu_anim_x
    add ax, MENU_NAVE_2_X
    mov bx, MENU_NAVE_Y
    mov cx, NAVE_LARG
    mov dx, NAVE_ALT
    cmp ax, NAVE_MAX_X
    ja DDM_Nave3
    call DesenhaSprite

DDM_Nave3:
    mov si, OFFSET nave_03
    mov ax, menu_anim_x
    add ax, MENU_NAVE_3_X
    mov bx, MENU_NAVE_Y
    mov cx, NAVE_LARG
    mov dx, NAVE_ALT
    cmp ax, NAVE_MAX_X
    ja DDM_Fim
    call DesenhaSprite
DDM_Fim:
    ret
DesenhaDecoracaoMenu ENDP

; ------------------------------------------------------------
; Funcao: avanca e apresenta somente a faixa animada da tela inicial.
; Entrada: menu_anim_x.
; Saida: grupo deslocado; faixa copiada pronta para a VGA, destino restaurado.
; ------------------------------------------------------------
AtualizaMenuAnimacao PROC
    inc menu_anim_x
    cmp menu_anim_x, MENU_ANIM_MAX_X
    jbe AMA_Fim
    mov menu_anim_x, 0
AMA_Fim:
    ; Limpa somente a faixa no buffer e apresenta os quatro sprites prontos.
    mov ax, SEG buffer_video
    mov segmento_desenho, ax
    xor ax, ax
    mov bx, MENU_ANIM_Y
    mov cx, TELA_LARG
    mov dx, MENU_ANIM_ALT
    xor si, si
    call DesenhaRet
    call DesenhaDecoracaoMenu
    call AguardaRetraco
    mov ax, MENU_ANIM_Y
    mov dx, MENU_ANIM_ALT
    call CopiaFaixaVideo
    mov ax, SEG_VIDEO
    mov segmento_desenho, ax
    ret
AtualizaMenuAnimacao ENDP

; ------------------------------------------------------------
; Funcao: atualiza as caixas Jogar/Sair com a cor da selecao.
; Entrada: menu_opcao (0 = Jogar, 1 = Sair), destino VGA.
; Saida: caixas exibidas; titulo e faixa animada preservados.
; ------------------------------------------------------------
DesenhaOpcoesMenu PROC
    lea si, jogar
    mov dh, 13
    mov dl, 0
    mov bl, 0Fh
    cmp menu_opcao, 0
    jne DOM_JogarCor
    mov bl, 0Ch
DOM_JogarCor:
    call PrintAt
    lea si, sair
    mov dh, 17
    mov dl, 0
    mov bl, 0Fh
    cmp menu_opcao, 1
    jne DOM_SairCor
    mov bl, 0Ch
DOM_SairCor:
    call PrintAt
    ret
DesenhaOpcoesMenu ENDP

; ------------------------------------------------------------
; Funcao: controla o menu; desenha partes fixas somente ao entrar.
; Entrada: nenhuma.
; Saida: inicia jogo ou finaliza programa.
; ------------------------------------------------------------
MenuPrincipal PROC
    call ModoVideo
MP_Abre:
    ; Uma limpeza ao entrar no menu ou voltar da partida.
    call LimpaTela
    lea si, titulo
    mov dh, 2
    mov dl, 5
    mov bl, 0Ah
    call PrintAt
    call DesenhaOpcoesMenu

    lea si, txt_ajuda
    mov dh, MENU_AJUDA_LIN
    mov dl, MENU_AJUDA_COL
    mov bl, 08h
    call PrintAt

MP_Ciclo:
    ; Consulta a tecla sem bloquear para a decoracao continuar animada.
    mov ah, 01h
    int 16h
    jz MP_SemTecla
    mov ah, 00h
    int 16h
    cmp al, 13
    je MP_Enter
    cmp al, 0
    jne MP_SemTecla
    cmp ah, 48h
    je MP_CimaBaixo
    cmp ah, 50h
    je MP_CimaBaixo
    jmp MP_SemTecla
MP_CimaBaixo:
    xor menu_opcao, 1
    call DesenhaOpcoesMenu
    jmp MP_SemTecla
MP_Enter:
    cmp menu_opcao, 0
    jne MP_Fim
    call IniciaPartida
    jmp MP_Abre
MP_SemTecla:
    call AtualizaMenuAnimacao
    call AguardaFrame
    jmp MP_Ciclo
MP_Fim:
    ret
MenuPrincipal ENDP

; ------------------------------------------------------------
; Funcao: reinicia variaveis e entra no loop da partida.
; Entrada: nenhuma.
; Saida: retorna ao menu apos Game Over ou Esc.
; ------------------------------------------------------------
IniciaPartida PROC
    mov vidas, VIDAS_INICIAIS ; Restaura a quantidade de vidas definida para uma nova partida.
    mov score, 0
    mov tempo, TEMPO_INICIAL
    mov jipe_x, JIPE_INICIAL_X
    mov jipe_y, JIPE_BASE_Y
    mov jump_state, 0
    mov jump_count, 0
    mov buraco_saltado, 0
    mov pedra_saltada, 0
    mov buraco_pontuado, 0
    mov pedra_pontuada, 0
    ; Usa o relogio da BIOS como semente inicial dos sorteios.
    mov ah, 00h
    int 1Ah
    mov aleatorio_seed, dx
    ; Guarda o segundo atual; o cronometro passa a usar o relogio do DOS.
    mov ah, 2Ch
    int 21h
    mov ultimo_segundo, dh
    call ReiniciaBuraco
    call ReiniciaPedra
    call GeraGrupoNaves
    mov cenario_desloc, 0
    mov sair_jogo, 0

    ; Remove o menu uma vez; preserva o HUD nos frames seguintes.
    call LimpaTela
    call IniciaStatus

LoopPartida:
    call LeEntrada
    cmp sair_jogo, 1
    je FimPartida
    call AtualizaJogo
    call DesenhaJogo
    cmp vidas, 0
    je LP_GameOver
    cmp tempo, 0
    jne LoopPartida
LP_GameOver:
    call TelaGameOver
FimPartida:
    ret
IniciaPartida ENDP

; ------------------------------------------------------------
; Funcao: le teclado sem bloquear.
; Entrada: nenhuma.
; Saida: altera posicao do jipe, salto ou saida.
; ------------------------------------------------------------
LeEntrada PROC
    push ax
    mov ah, 01h
    int 16h
    jz LE_Fim
    mov ah, 00h
    int 16h
    cmp al, 27
    je LE_Esc
    cmp al, 0
    jne LE_Fim
    cmp ah, 4Bh
    je LE_Esq
    cmp ah, 4Dh
    je LE_Dir
    cmp ah, 48h
    je LE_Pulo
    jmp LE_Fim
LE_Esc:
    mov sair_jogo, 1
    jmp LE_Fim
LE_Esq:
    ; Evita que 2 - 4 vire FFFEh e apareca no lado oposto da tela.
    cmp jump_state, 0
    jne LE_Fim
    cmp jipe_x, JIPE_VELOC
    jae LE_EsqMove
    mov jipe_x, JIPE_MIN_X
    jmp LE_Fim
LE_EsqMove:
    sub jipe_x, JIPE_VELOC
    jmp LE_Fim
LE_Dir:
    ; Calcula antes de gravar para nunca ultrapassar JIPE_MAX_X.
    cmp jump_state, 0
    jne LE_Fim
    mov ax, jipe_x
    add ax, JIPE_VELOC
    cmp ax, JIPE_MAX_X
    jbe LE_DirMove
    mov jipe_x, JIPE_MAX_X
    jmp LE_Fim
LE_DirMove:
    mov jipe_x, ax
    jmp LE_Fim
LE_Pulo:
    cmp jump_state, 0
    jne LE_Fim
    mov jump_state, 1
    mov jump_count, 0
LE_Fim:
    pop ax
    ret
LeEntrada ENDP

; ------------------------------------------------------------
; Funcao: atualiza salto, cenario, naves e colisoes.
; Entrada: estado atual do jogo.
; Saida: estado do proximo frame.
; ------------------------------------------------------------
AtualizaJogo PROC
    call AtualizaSalto
    call AtualizaObjetos
    call VerificaColisoes
    ret
AtualizaJogo ENDP

; ------------------------------------------------------------
; Funcao: controla salto trapezoidal simples.
; Entrada: jump_state e jump_count.
; Saida: jipe_y atualizado.
; ------------------------------------------------------------
AtualizaSalto PROC
    cmp jump_state, 0
    je AS_Fim
    ; O jipe avanca sozinho enquanto esta no ar.
    call AvancaJipeNoAr
    cmp jump_state, 1
    je AS_Sobe
    cmp jump_state, 2
    je AS_Topo
    cmp jump_state, 3
    je AS_Desce
    jmp AS_Fim
AS_Sobe:
    sub jipe_y, 3
    add jump_count, 3
    cmp jump_count, JUMP_ALTURA
    jb AS_Fim
    mov jump_state, 2
    mov jump_count, 0
    jmp AS_Fim
AS_Topo:
    ; A descida e liberada por AvancaJipeNoAr apos 5 pixels automaticos.
    jmp AS_Fim
AS_Desce:
    add jipe_y, 3
    cmp jipe_y, JIPE_BASE_Y
    jb AS_Fim
    mov jipe_y, JIPE_BASE_Y
    mov jump_state, 0
    mov jump_count, 0
AS_Fim:
    ret
AtualizaSalto ENDP

; ------------------------------------------------------------
; Funcao: avanca o jipe durante o salto e conta o trecho no topo.
; Entrada: jipe_x, jump_state e jump_count.
; Saida: jipe avanca automaticamente e inicia a descida apos 5 pixels.
; ------------------------------------------------------------
AvancaJipeNoAr PROC
    cmp jipe_x, JIPE_MAX_X
    jae AJNA_ContaTopo
    inc jipe_x
AJNA_ContaTopo:
    cmp jump_state, 2
    jne AJNA_Fim
    inc jump_count
    cmp jump_count, JUMP_TOPO_PX
    jb AJNA_Fim
    mov jump_state, 3
    mov jump_count, 0
AJNA_Fim:
    ret
AvancaJipeNoAr ENDP

; ------------------------------------------------------------
; Funcao: move obstaculos e naves.
; Entrada: posicoes atuais.
; Saida: posicoes atualizadas e tempo reduzido a cada segundo.
; ------------------------------------------------------------
AtualizaObjetos PROC
    ; O deslocamento percorre os 400 pixels e volta ao inicio sem salto.
    add cenario_desloc, CENARIO_VELOC
    cmp cenario_desloc, CENARIO_MAX_DESLOC
    jbe AO_CenarioOk
    mov cenario_desloc, 0
AO_CenarioOk:
    sub buraco_x, OBJ_VELOC
    cmp buraco_x, OFFSCREEN_WORD
    jb AO_BuracoOk
    call ReiniciaBuraco
AO_BuracoOk:
    sub pedra_x, OBJ_VELOC
    cmp pedra_x, OFFSCREEN_WORD
    jb AO_PedraOk
    call ReiniciaPedra
AO_PedraOk:
    call AtualizaNaves
    call VerificaSuperacoes
    call AtualizaTempo
    ret
AtualizaObjetos ENDP

; ------------------------------------------------------------
; Funcao: reduz o tempo usando a mudanca real de segundo do DOS.
; Entrada: ultimo_segundo e tempo.
; Saida: tempo diminui uma unica vez a cada segundo de relogio.
; ------------------------------------------------------------
AtualizaTempo PROC
    push ax
    push dx
    mov ah, 2Ch
    int 21h
    cmp dh, ultimo_segundo
    je AT_Fim
    mov ultimo_segundo, dh
    cmp tempo, 0
    je AT_Fim
    dec tempo
AT_Fim:
    pop dx
    pop ax
    ret
AtualizaTempo ENDP

; ------------------------------------------------------------
; Funcao: gera um numero pseudoaleatorio em uma faixa simples.
; Entrada: BX = limite exclusivo, maior que zero.
; Saida: AX = valor entre 0 e BX - 1; aleatorio_seed atualizado.
; ------------------------------------------------------------
GeraAleatorio PROC
    push bx
    push dx
    push si
    mov ax, aleatorio_seed
    mov si, 25173
    mul si
    add ax, 13849
    mov aleatorio_seed, ax
    xor dx, dx
    div bx
    mov ax, dx
    pop si
    pop dx
    pop bx
    ret
GeraAleatorio ENDP

; ------------------------------------------------------------
; Funcao: escolhe nova variacao e posicao inicial para uma cratera.
; Entrada: nenhuma.
; Saida: buraco_x, buraco_tipo e controles de pontuacao reiniciados.
; ------------------------------------------------------------
ReiniciaBuraco PROC
    push ax
    push bx
    ; A margem direita recebe uma variacao, sempre fora da tela.
    mov bx, OBSTACULO_SPAWN_FAIXA
    call GeraAleatorio
    add ax, BURACO_SPAWN_X
    mov buraco_x, ax
    mov bx, BURACO_TIPOS
    call GeraAleatorio
    mov buraco_tipo, al
    mov buraco_saltado, 0
    mov buraco_pontuado, 0
    pop bx
    pop ax
    ret
ReiniciaBuraco ENDP

; ------------------------------------------------------------
; Funcao: escolhe tipo de rocha e a reposiciona apos a cratera.
; Entrada: nenhuma.
; Saida: pedra_x, pedra_tipo e controles de pontuacao reiniciados.
; ------------------------------------------------------------
ReiniciaPedra PROC
    push ax
    push bx
    ; A rocha nasce depois da cratera e nao invade a metade jogavel.
    mov bx, OBSTACULO_SPAWN_FAIXA
    call GeraAleatorio
    add ax, PEDRA_SPAWN_X
    mov pedra_x, ax
    mov bx, PEDRA_TIPOS
    call GeraAleatorio
    mov pedra_tipo, al
    mov pedra_saltada, 0
    mov pedra_pontuada, 0
    pop bx
    pop ax
    ret
ReiniciaPedra ENDP

; ------------------------------------------------------------
; Funcao: cria grupo de 1 a 3 naves de um mesmo tipo.
; Entrada: semente pseudoaleatoria.
; Saida: quantidade, tipo, posicoes X e alturas das naves atualizados.
; ------------------------------------------------------------
GeraGrupoNaves PROC
    push ax
    push bx
    mov bx, NAVE_GRUPO_MAX
    call GeraAleatorio
    inc al
    mov nave_qtd, al
    mov bx, 3                 ; Ha tres sprites de nave: indices 0, 1 e 2.
    call GeraAleatorio
    mov nave_tipo, al
    mov nave_x1, NAVE_SPAWN_X
    mov ax, NAVE_SPAWN_X
    add ax, NAVE_GRUPO_ESPACO
    mov nave_x2, ax
    add ax, NAVE_GRUPO_ESPACO
    mov nave_x3, ax
    mov bx, NAVE_Y_FAIXA
    call GeraAleatorio
    add ax, NAVE_Y_MIN
    mov nave_y1, ax
    mov bx, NAVE_Y_FAIXA
    call GeraAleatorio
    add ax, NAVE_Y_MIN
    mov nave_y2, ax
    mov bx, NAVE_Y_FAIXA
    call GeraAleatorio
    add ax, NAVE_Y_MIN
    mov nave_y3, ax
    cmp nave_qtd, 1
    jne GGN_TemSegunda
    mov nave_x2, OFFSCREEN_WORD
    mov nave_x3, OFFSCREEN_WORD
    jmp GGN_Fim
GGN_TemSegunda:
    cmp nave_qtd, 2
    jne GGN_Fim
    mov nave_x3, OFFSCREEN_WORD
GGN_Fim:
    pop bx
    pop ax
    ret
GeraGrupoNaves ENDP

; ------------------------------------------------------------
; Funcao: desloca as naves ativas e cria outro grupo ao sair da tela.
; Entrada: nave_qtd e posicoes atuais.
; Saida: grupo atual avanca ou e substituido por outro aleatorio.
; ------------------------------------------------------------
AtualizaNaves PROC
    dec nave_x1
    cmp nave_qtd, 1
    je AN_Verifica
    dec nave_x2
    cmp nave_qtd, 2
    je AN_Verifica
    dec nave_x3
AN_Verifica:
    cmp nave_qtd, 1
    jne AN_DuasOuTres
    mov ax, nave_x1
    jmp AN_FimGrupo
AN_DuasOuTres:
    cmp nave_qtd, 2
    jne AN_Tres
    mov ax, nave_x2
    jmp AN_FimGrupo
AN_Tres:
    mov ax, nave_x3
AN_FimGrupo:
    cmp ax, OFFSCREEN_WORD
    jb AN_Fim
    call GeraGrupoNaves
AN_Fim:
    ret
AtualizaNaves ENDP

; ------------------------------------------------------------
; Funcao: atribui pontos uma vez ao superar cratera ou rocha saltando.
; Entrada: posicoes dos obstaculos, jipe e estado do salto.
; Saida: score e marcadores de cada obstaculo atualizados.
; ------------------------------------------------------------
VerificaSuperacoes PROC
    cmp jump_state, 0
    je VS_ConferePassagem
    mov ax, jipe_x
    add ax, JIPE_LARG
    cmp ax, buraco_x
    jbe VS_MarcaPedra
    mov ax, buraco_x
    add ax, BURACO_LARG
    cmp ax, jipe_x
    jbe VS_MarcaPedra
    mov buraco_saltado, 1
VS_MarcaPedra:
    mov ax, jipe_x
    add ax, JIPE_LARG
    cmp ax, pedra_x
    jbe VS_ConferePassagem
    mov ax, pedra_x
    add ax, PEDRA_LARG
    cmp ax, jipe_x
    jbe VS_ConferePassagem
    mov pedra_saltada, 1
VS_ConferePassagem:
    cmp buraco_pontuado, 1
    je VS_Pedra
    cmp buraco_saltado, 1
    jne VS_Pedra
    mov ax, buraco_x
    add ax, BURACO_LARG
    cmp ax, jipe_x
    ja VS_Pedra
    add score, 50
    mov buraco_pontuado, 1
VS_Pedra:
    cmp pedra_pontuada, 1
    je VS_Fim
    cmp pedra_saltada, 1
    jne VS_Fim
    mov ax, pedra_x
    add ax, PEDRA_LARG
    cmp ax, jipe_x
    ja VS_Fim
    add score, 50
    mov pedra_pontuada, 1
VS_Fim:
    ret
VerificaSuperacoes ENDP

; ------------------------------------------------------------
; Funcao: verifica colisao simples do jipe com buraco/rocha.
; Entrada: posicoes dos objetos.
; Saida: perde vida se houver colisao.
; ------------------------------------------------------------
VerificaColisoes PROC
    cmp jump_state, 0
    jne VC_Fim

    mov ax, jipe_x
    add ax, JIPE_LARG
    cmp ax, buraco_x
    jbe VC_Pedra
    mov ax, buraco_x
    add ax, BURACO_LARG
    cmp ax, jipe_x
    jbe VC_Pedra
    call PerdeVida
    jmp VC_Fim

VC_Pedra:
    mov ax, jipe_x
    add ax, JIPE_LARG
    cmp ax, pedra_x
    jbe VC_Fim
    mov ax, pedra_x
    add ax, PEDRA_LARG
    cmp ax, jipe_x
    jbe VC_Fim
    call PerdeVida
VC_Fim:
    ret
VerificaColisoes ENDP

; ------------------------------------------------------------
; Funcao: subtrai vida e reposiciona elementos principais.
; Entrada: vidas atual.
; Saida: vidas decrementada e jipe reiniciado.
; ------------------------------------------------------------
PerdeVida PROC
    cmp vidas, 0
    je PV_Fim
    dec vidas
    mov jipe_x, JIPE_INICIAL_X
    mov jipe_y, JIPE_BASE_Y
    mov jump_state, 0
    mov jump_count, 0
    call ReiniciaBuraco
    call ReiniciaPedra
PV_Fim:
    ret
PerdeVida ENDP

; ------------------------------------------------------------
; Funcao: prepara a partida no buffer e apresenta a area abaixo do HUD.
; Entrada: estado atual.
; Saida: quadro completo e HUD sao exibidos sem limpar a tela visivel.
; ------------------------------------------------------------
DesenhaJogo PROC
    ; Primeiro monta todo o cenario no buffer fora da tela.
    mov ax, SEG buffer_video
    mov segmento_desenho, ax
    call DesenhaCenario
    call DesenhaNaves
    call DesenhaObstaculos
    call DesenhaJipe

    ; A copia para A000h ocorre somente depois do quadro estar completo.
    call AguardaRetraco
    call ApresentaBuffer
    mov ax, SEG_VIDEO
    mov segmento_desenho, ax
    ; A copia preserva o topo; so os valores alterados do HUD sao atualizados.
    call DesenhaStatus
    ret
DesenhaJogo ENDP

; ------------------------------------------------------------
; Funcao: apresenta a area da partida sem sobrescrever o HUD.
; Entrada: buffer_video pronto e retraco vertical iniciado.
; Saida: linhas 15 a 199 atualizadas; primeiras 15 linhas preservadas.
; ------------------------------------------------------------
ApresentaBuffer PROC
    mov ax, HUD_ALT
    mov dx, TELA_ALT - HUD_ALT
    call CopiaFaixaVideo
    ret
ApresentaBuffer ENDP

; ------------------------------------------------------------
; Funcao: copia uma faixa horizontal pronta do buffer para a VGA.
; Entrada: AX = primeira linha, DX = altura; faixa dentro da tela.
; Saida: faixa apresentada, registradores preservados.
; ------------------------------------------------------------
CopiaFaixaVideo PROC
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push ds
    push es
    ; Origem e destino usam a mesma linha; cada linha tem 320 bytes.
    xor bx, bx
    call CalculaOffset
    mov si, OFFSET buffer_video
    add si, di
    mov ax, dx
    mov bx, TELA_LARG / 2
    mul bx
    mov cx, ax
    mov ax, SEG buffer_video
    mov ds, ax
    mov ax, SEG_VIDEO
    mov es, ax
    cld
    rep movsw
    pop es
    pop ds
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
CopiaFaixaVideo ENDP

; ------------------------------------------------------------
; Funcao: aguarda o retraco vertical da VGA.
; Entrada: nenhuma.
; Saida: proximo desenho com menor chance de piscada/rasgo.
; ------------------------------------------------------------
AguardaRetraco PROC
    push ax
    push dx
    ; A porta 03DAh informa o estado do retraco vertical no bit 3.
    mov dx, 03DAh
AR_SaiRetraco:
    in al, dx
    test al, 08h
    jnz AR_SaiRetraco
AR_EntraRetraco:
    in al, dx
    test al, 08h
    jz AR_EntraRetraco
    pop dx
    pop ax
    ret
AguardaRetraco ENDP

; ------------------------------------------------------------
; Funcao: copia um trecho contiguo da faixa para a memoria de video.
; Entrada: SI = origem, DI = destino e CX = quantidade de pixels.
; Saida: SI e DI avancam; 00h so e transparente na camada de terreno.
; ------------------------------------------------------------
CopiaTrechoFaixa PROC
    cmp faixa_transparente, 0
    jne CTF_Transparente
    rep movsb
    ret
CTF_Transparente:
CTF_Pixel:
    lodsb
    cmp al, 00h
    je CTF_PixelTransparente
    mov es:[di], al
CTF_PixelTransparente:
    inc di
    loop CTF_Pixel
    ret
CopiaTrechoFaixa ENDP

; ------------------------------------------------------------
; Funcao: copia uma faixa do bitmap do cenario para a tela.
; Entrada: faixa_ptr, faixa_w, faixa_h, faixa_y e faixa_desloc.
; Saida: uma janela de 320 pixels de largura e desenhada.
; ------------------------------------------------------------
DesenhaFaixaCenario PROC
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push bp
    push es

    mov ax, segmento_desenho
    mov es, ax
    mov ax, faixa_y
    mov draw_y, ax
    ; BP aponta para o inicio da linha atual no bitmap de 400 pixels.
    mov bp, faixa_ptr
    mov dx, faixa_h
DFC_Linha:
    cmp dx, 0
    je DFC_Fim
    mov ax, draw_y
    xor bx, bx
    call CalculaOffset
    ; Primeiro copia ate o fim do bitmap; o segundo trecho fecha o ciclo.
    mov si, bp
    add si, faixa_desloc
    mov ax, faixa_w
    sub ax, faixa_desloc
    mov cx, TELA_LARG
    cmp ax, cx
    jae DFC_CopiaPrimeiro
    mov cx, ax
DFC_CopiaPrimeiro:
    mov bx, TELA_LARG
    sub bx, cx
    call CopiaTrechoFaixa
    cmp bx, 0
    je DFC_ProximaLinha

    ; O deslocamento passou do fim: completa a linha pelo inicio do bitmap.
    mov si, bp
    mov cx, bx
    call CopiaTrechoFaixa
DFC_ProximaLinha:
    ; A proxima linha do bitmap comeca apos sua largura completa, nao apos 320.
    mov ax, faixa_w
    add bp, ax
    inc draw_y
    dec dx
    jmp DFC_Linha
DFC_Fim:
    pop es
    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DesenhaFaixaCenario ENDP

; ------------------------------------------------------------
; Funcao: desenha ceu, camadas convertidas e solo.
; Entrada: cenario_desloc.
; Saida: cenario completo na tela.
; ------------------------------------------------------------
DesenhaCenario PROC
    ; Limpa o frame anterior antes de copiar as duas faixas do cenario.
    xor ax, ax
    xor bx, bx
    mov cx, TELA_LARG
    mov dx, TELA_ALT
    xor si, si
    call DesenhaRet

    mov faixa_ptr, OFFSET cenario_montanhas
    mov faixa_w, FUNDO_LARGURA
    mov faixa_h, FUNDO_ALTURA
    mov faixa_y, CENARIO_MONTANHAS_Y
    mov ax, cenario_desloc
    mov faixa_desloc, ax
    mov faixa_transparente, 0
    call DesenhaFaixaCenario

    ; Completa o azul abaixo do bitmap das montanhas.
    ; Assim, o 00h transparente do terreno revela o ceu de fundo azul.
    xor ax, ax
    mov bx, CENARIO_BASE_Y
    mov cx, TELA_LARG
    mov dx, CENARIO_BASE_ALT
    mov si, 09h
    call DesenhaRet

    mov faixa_ptr, OFFSET cenario_terreno
    mov faixa_y, CENARIO_TERRENO_Y
    mov faixa_transparente, 1
    call DesenhaFaixaCenario

    ; Continua somente abaixo do bitmap, cuja ultima linha e toda verde-claro.
    ; O contorno e os detalhes originais das montanhas permanecem intactos.
    xor ax, ax
    mov bx, CENARIO_TERRENO_BASE_Y
    mov cx, TELA_LARG
    mov dx, CENARIO_TERRENO_BASE_ALT
    mov si, 0Ah
    call DesenhaRet

    ; Faixa amarela onde buracos e pedras se deslocam.
    xor ax, ax
    mov bx, SOLO_Y
    mov cx, TELA_LARG
    mov dx, 7
    mov si, 0Eh
    call DesenhaRet
    ret
DesenhaCenario ENDP

; ------------------------------------------------------------
; Funcao: inicializa os elementos fixos da barra de status.
; Entrada: tela limpa e segmento_desenho apontando para a VGA.
; Saida: rotulo, relogio e valores iniciais exibidos; cache preparado.
; ------------------------------------------------------------
IniciaStatus PROC
    lea si, txt_score
    mov dh, 0
    mov dl, 1
    mov bl, 0Fh
    call PrintAt
    mov si, OFFSET relogio
    mov ax, HUD_RELOGIO_X
    mov bx, HUD_Y
    mov cx, RELOGIO_LARG
    mov dx, RELOGIO_ALT
    call DesenhaSprite
    ; Valores diferentes dos iniciais obrigam a primeira atualizacao.
    mov hud_score, 0FFFFh
    mov hud_vidas, 0FFh
    mov hud_tempo, 0FFh
    call DesenhaStatus
    ret
IniciaStatus ENDP

; ------------------------------------------------------------
; Funcao: atualiza apenas os campos do HUD que mudaram.
; Entrada: score, vidas, tempo e ultimos valores exibidos (hud_*).
; Saida: campos alterados exibidos; cache atualizado; demais preservados.
; ------------------------------------------------------------
DesenhaStatus PROC
    mov ax, score
    cmp ax, hud_score
    je DS_Vidas
    mov hud_score, ax
    call ConverteNumero
    lea si, num_buf
    mov dh, 0
    mov dl, 8
    mov bl, 0Fh
    call PrintAt

DS_Vidas:
    mov al, vidas
    cmp al, hud_vidas
    je DS_Tempo
    mov hud_vidas, al
    ; Limpa o icone antigo para nao deixar coracoes de vidas perdidas.
    mov ax, HUD_CORACAO_X
    mov bx, HUD_Y
    mov cx, CORACAO_LARG
    mov dx, CORACAO_ALT
    xor si, si
    call DesenhaRet
    cmp vidas, 0
    je DS_Tempo
    cmp vidas, VIDAS_INICIAIS
    je DS_Cor3
    cmp vidas, 2
    je DS_Cor2
    lea ax, coracao_01
    jmp DS_CorOk
DS_Cor3:
    lea ax, coracao_03
    jmp DS_CorOk
DS_Cor2:
    lea ax, coracao_02
DS_CorOk:
    mov si, ax
    mov ax, HUD_CORACAO_X
    mov bx, HUD_Y
    mov cx, CORACAO_LARG
    mov dx, CORACAO_ALT
    call DesenhaSprite

DS_Tempo:
    mov al, tempo
    cmp al, hud_tempo
    je DStatus_Fim
    mov hud_tempo, al
    ; O relogio ocupa as colunas 32 a 34; o numero inicia na coluna 36.
    xor ax, ax
    mov al, tempo
    call ConverteNumero
    lea si, num_buf+3
    mov dh, 0
    mov dl, 36
    mov bl, 0Ch
    call PrintAt
DStatus_Fim:
    ret
DesenhaStatus ENDP

; ------------------------------------------------------------
; Funcao: escolhe bitmap da nave atual.
; Entrada: nave_tipo.
; Saida: AX = offset do sprite.
; ------------------------------------------------------------
PegaNaveAtual PROC
    cmp nave_tipo, 0
    je PNA_1
    cmp nave_tipo, 1
    je PNA_2
    lea ax, nave_03
    ret
PNA_1:
    lea ax, nave_01
    ret
PNA_2:
    lea ax, nave_02
    ret
PegaNaveAtual ENDP

; ------------------------------------------------------------
; Funcao: escolhe o bitmap da cratera sorteada.
; Entrada: buraco_tipo entre 0 e 2.
; Saida: AX = offset do bitmap da cratera.
; ------------------------------------------------------------
PegaBuracoAtual PROC
    cmp buraco_tipo, 0
    je PBA_1
    cmp buraco_tipo, 1
    je PBA_2
    lea ax, buraco_03
    ret
PBA_1:
    lea ax, buraco_01
    ret
PBA_2:
    lea ax, buraco_02
    ret
PegaBuracoAtual ENDP

; ------------------------------------------------------------
; Funcao: escolhe o bitmap da rocha sorteada.
; Entrada: pedra_tipo entre 0 e 3.
; Saida: AX = offset do bitmap; o quarto comportamento reutiliza a arte 3.
; ------------------------------------------------------------
PegaPedraAtual PROC
    cmp pedra_tipo, 0
    je PPA_1
    cmp pedra_tipo, 1
    je PPA_2
    cmp pedra_tipo, 2
    je PPA_3
    lea ax, pedra_03
    ret
PPA_1:
    lea ax, pedra_01
    ret
PPA_2:
    lea ax, pedra_02
    ret
PPA_3:
    lea ax, pedra_03
    ret
PegaPedraAtual ENDP

; ------------------------------------------------------------
; Funcao: desenha uma nave se estiver dentro da tela.
; Entrada: parametros do sprite em registradores; AX contem a coordenada X.
; Saida: nave desenhada ou ignorada.
; ------------------------------------------------------------
DesenhaNaveSeVisivel PROC
    cmp ax, NAVE_MAX_X
    ja DNSV_Fim
    call DesenhaSprite
DNSV_Fim:
    ret
DesenhaNaveSeVisivel ENDP

; ------------------------------------------------------------
; Funcao: desenha grupo de tres naves do mesmo tipo.
; Entrada: nave_qtd e posicoes das naves.
; Saida: naves visiveis desenhadas.
; ------------------------------------------------------------
DesenhaNaves PROC
    call PegaNaveAtual
    mov si, ax
    mov ax, nave_x1
    mov bx, nave_y1
    mov cx, NAVE_LARG
    mov dx, NAVE_ALT
    call DesenhaNaveSeVisivel

    cmp nave_qtd, 1
    je DN_Fim
    call PegaNaveAtual
    mov si, ax
    mov ax, nave_x2
    mov bx, nave_y2
    mov cx, NAVE_LARG
    mov dx, NAVE_ALT
    call DesenhaNaveSeVisivel

    cmp nave_qtd, 2
    je DN_Fim
    call PegaNaveAtual
    mov si, ax
    mov ax, nave_x3
    mov bx, nave_y3
    mov cx, NAVE_LARG
    mov dx, NAVE_ALT
    call DesenhaNaveSeVisivel
DN_Fim:
    ret
DesenhaNaves ENDP

; ------------------------------------------------------------
; Funcao: desenha cratera e rocha.
; Entrada: buraco_x e pedra_x.
; Saida: obstaculos visiveis desenhados.
; ------------------------------------------------------------
DesenhaObstaculos PROC
    cmp buraco_x, BURACO_MAX_X
    ja DO_Pedra
    call PegaBuracoAtual
    mov si, ax
    mov ax, buraco_x
    mov bx, BURACO_Y
    mov cx, BURACO_LARG
    mov dx, BURACO_ALT
    call DesenhaSprite

DO_Pedra:
    cmp pedra_x, PEDRA_MAX_X
    ja DO_Fim
    call PegaPedraAtual
    mov si, ax
    mov ax, pedra_x
    mov bx, PEDRA_Y
    mov cx, PEDRA_LARG
    mov dx, PEDRA_ALT
    call DesenhaSprite
DO_Fim:
    ret
DesenhaObstaculos ENDP

; ------------------------------------------------------------
; Funcao: desenha jipe.
; Entrada: jipe_x e jipe_y.
; Saida: jipe desenhado.
; ------------------------------------------------------------
DesenhaJipe PROC
    mov si, OFFSET jipe
    mov ax, jipe_x
    mov bx, jipe_y
    mov cx, JIPE_LARG
    mov dx, JIPE_ALT
    call DesenhaSprite
    ret
DesenhaJipe ENDP

; ------------------------------------------------------------
; Funcao: pequena pausa entre frames.
; Entrada: nenhuma.
; Saida: execucao suspensa por alguns microssegundos.
; ------------------------------------------------------------
AguardaFrame PROC
    push ax
    push cx
    push dx
    mov ah, 86h
    mov cx, 0
    mov dx, FRAME_US
    int 15h
    pop dx
    pop cx
    pop ax
    ret
AguardaFrame ENDP

; ------------------------------------------------------------
; Funcao: tela de fim de jogo.
; Entrada: score final.
; Saida: aguarda tecla e retorna.
; ------------------------------------------------------------
TelaGameOver PROC
    call LimpaTela
    ; Uma unica chamada imprime as dez linhas separadas por 13.
    lea si, game_over
    mov dh, 5
    mov dl, 0
    mov bl, 0Ch
    call PrintAt
    lea si, txt_final
    mov dh, 17
    mov dl, 12
    mov bl, 0Fh
    call PrintAt
    mov ax, score
    call ConverteNumero
    lea si, num_buf
    mov dh, 17
    mov dl, 25
    mov bl, 0Fh
    call PrintAt
    lea si, txt_enter
    mov dh, FIM_AJUDA_LIN
    mov dl, FIM_AJUDA_COL
    mov bl, 08h
    call PrintAt
    call LimpaTeclado
    mov ah, 00h
    int 16h
    ret
TelaGameOver ENDP

END inicio
