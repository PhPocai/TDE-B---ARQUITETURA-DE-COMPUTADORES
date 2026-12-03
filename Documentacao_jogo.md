# Documentacao didatica do `jogo.asm`

Este documento explica o arquivo `jogo.asm`, uma implementacao em Assembly 8086 do jogo Moon Patrol simplificado, executada no modo grafico `13h` (320 x 200 pixels).

O programa usa tres ideias principais:

1. **Estado do jogo**: variaveis como `jipe_x`, `vidas`, `score` e `tempo` guardam a situacao atual da partida.
2. **Rotinas genericas**: desenho de retangulo, sprite, texto e faixa de cenario sao centralizados em procedimentos reutilizaveis.
3. **Buffer de video**: o cenario e os objetos sao desenhados primeiro em `buffer_video`, fora da tela. A partida copia para `A000h` apenas as linhas 15 a 199, preservando o HUD. O menu copia somente a faixa animada de 14 linhas. Assim a limpeza do buffer nao aparece na tela.

## Convencoes importantes

- `AX`, `BX`, `CX` e `DX` sao registradores gerais do 8086.
- `DS` aponta para os dados do jogo: sprites, textos e variaveis.
- `ES` aponta para o destino grafico: buffer oculto ou memoria de video.
- A memoria de video do modo 13h inicia em `A000h` e possui 64000 bytes: `320 x 200` pixels.
- O offset de um pixel `(x, y)` e calculado por `y * 320 + x`.
- Cor `00h` nos sprites representa transparencia: esse pixel nao sobrescreve o fundo.
- `DesenhaRet` e `DesenhaSprite` recebem os dados de desenho diretamente por registradores; assim, nao dependem de variaveis temporarias globais para X, Y, largura, altura e cor.

## Fluxo geral da partida

Os parametros ficam definidos por `EQU` no inicio do fonte. Posicoes de texto usam linha/coluna de caracteres; posicoes dos sprites usam pixels. As correcoes atuais alinham as regras ao enunciado: X inicial zero, limite horizontal de 140 pixels, obstaculos com a mesma velocidade do terreno e geracao coordenada dos pares.

| Grupo de constantes | O que configura |
|---|---|
| `TELA_LARG`, `TELA_ALT`, `TELA_BYTES`, `TELA_PALAVRAS` | Dimensoes do modo 13h, reserva do buffer e tamanho da limpeza. O modo continua sendo 320 x 200; alterar numeros nao configura outro modo VGA automaticamente. |
| `SOLO_Y`, `SOLO_ALT`, `JIPE_BASE_Y`, `PEDRA_Y`, `BURACO_Y` | Pista e alinhamento dos elementos; alturas e posicoes dependentes sao calculadas a partir das dimensoes. |
| `JUMP_VELOC_Y`, `JUMP_VELOC_X`, `JUMP_ALTURA`, `JUMP_TOPO_PX` | Subida/descida, avanco automatico, altura e trecho do topo do salto. |
| `NAVE_VELOC`, `MENU_ANIM_VELOC`, `NAVE_TIPOS` | Velocidade das naves e do menu e quantidade de artes disponiveis. |
| `MENU_*_LIN`, `MENU_*_COL`, `HUD_*_LIN`, `HUD_*_COL`, `FIM_*_LIN`, `FIM_*_COL` | Posicoes de texto do menu, HUD e Game Over. |
| `FRAME_US`, `TEMPO_INICIAL` | Pausa usada pelo menu e duracao da partida. `FRAME_US` e separado nas partes alta/baixa de CX:DX; a partida continua sincronizada por `AguardaRetraco`. |
| `PONTOS_OBSTACULO`, `NUM_DIGITOS`, `TEMPO_DIGITOS` | Pontos por superacao e largura dos campos numericos. |

Os limites direitos de desenho sao calculados por largura da tela menos largura do sprite. As dimensoes declaradas devem corresponder aos bitmaps; mudar uma constante nao redimensiona sua arte. Cores, codigos da BIOS, caracteres, indices de tipos e estados logicos continuam com seus codigos numericos, pois nao representam coordenadas ou intervalos configuraveis.

```text
inicio
  -> MenuPrincipal
      -> IniciaPartida
          -> LeEntrada
          -> AtualizaJogo
              -> AtualizaSalto / AtualizaObjetos / VerificaColisoes
          -> DesenhaJogo
              -> buffer oculto -> ApresentaBuffer -> HUD
          -> TelaGameOver, quando vidas ou tempo chegam a zero
```

## Relacao entre as rotinas

O programa separa cada quadro em tres etapas: **entrada**, **logica** e **desenho**. Essa separacao e importante porque uma rotina de desenho nao deve decidir regras do jogo, e uma rotina de regra nao deve gravar pixels diretamente.

```text
MenuPrincipal
  ├─ DesenhaOpcoesMenu -> PrintAt (ao entrar ou mudar selecao)
  ├─ AtualizaMenuAnimacao -> DesenhaRet, DesenhaDecoracaoMenu, AguardaRetraco, CopiaFaixaVideo
  ├─ AguardaFrame
  └─ IniciaPartida
       ├─ LeEntrada
       ├─ IniciaStatus -> DesenhaStatus (uma vez antes do loop)
       ├─ AtualizaJogo
       │    ├─ AtualizaSalto -> AvancaJipeNoAr
       │    ├─ AtualizaObjetos
       │    │    ├─ ReiniciaBuraco -> GeraAleatorio
       │    │    ├─ ReiniciaPedra -> GeraAleatorio
       │    │    ├─ AtualizaNaves -> GeraGrupoNaves -> GeraAleatorio
       │    │    └─ AtualizaTempo -> LeSegundos
       │    ├─ VerificaColisoes -> SobrepoeJipe -> PerdeVida
       │         ├─ ReiniciaBuraco
       │         └─ ReiniciaPedra
       │    └─ VerificaSuperacoes
       └─ DesenhaJogo
            ├─ DesenhaCenario -> DesenhaRet, DesenhaFaixaCenario
            │                    -> CopiaTrechoFaixa, CalculaOffset
            ├─ DesenhaNaves -> PegaNaveAtual, DesenhaNaveSeVisivel, DesenhaSprite
            ├─ DesenhaObstaculos -> PegaBuracoAtual/PegaPedraAtual -> DesenhaSprite
            ├─ DesenhaJipe -> DesenhaSprite
            ├─ AguardaRetraco, ApresentaBuffer -> CopiaFaixaVideo
            └─ DesenhaStatus -> ConverteNumero, PrintAt -> EscreveTexto, DesenhaSprite
```

### Como ler o diagrama

- `A -> B` significa que a rotina `A` chama `B`.
- Rotinas no mesmo nivel executam em sequencia; por exemplo, `AtualizaSalto` ocorre antes das colisoes.
- As rotinas que comecam com **Desenha** usam apenas o estado ja calculado. Elas nao alteram vidas, score, tempo ou posicao logica.
- As rotinas que comecam com **Atualiza**, **Gera**, **Reinicia** e **Verifica** formam a logica da partida.

### Relacao entre dados e grupos de rotinas

| Grupo | Le principalmente | Altera principalmente | E chamado por |
|---|---|---|---|
| Entrada | buffer do teclado | `jipe_x`, `jump_state`, `sair_jogo` | `IniciaPartida` |
| Salto | `jump_state`, `jump_count`, `jipe_x`, `jipe_y` | altura e posicao do jipe | `AtualizaJogo` |
| Objetos | posicoes de cenario, naves e obstaculos | posicoes, tipos e score | `AtualizaJogo` |
| Colisao | limites do jipe e obstaculos | `vidas`, reposicionamento | `AtualizaJogo` |
| Cenario | `cenario_desloc` e bitmaps | apenas pixels do buffer | `DesenhaJogo` |
| HUD | `score`, `vidas`, `tempo` | apenas pixels/texto visivel | `DesenhaJogo` |

### Ordem logica de um quadro da partida

1. `LeEntrada` trata no maximo uma tecla pendente. Isso evita parar o jogo esperando o usuario.
2. `AtualizaSalto` altera a altura e faz o avanco automatico enquanto o jipe esta no ar.
3. `AtualizaObjetos` move cenario, naves e obstaculos; tambem atualiza tempo e pontuacao de superacao.
4. `VerificaColisoes` testa a altura real do jipe contra as rochas e o contato das rodas com a pista sobre as crateras, inclusive na subida e na descida. Depois, `VerificaSuperacoes` atribui pontos somente aos obstaculos ultrapassados com altura suficiente.
5. `DesenhaJogo` transforma o estado final do quadro em pixels: primeiro no buffer, depois copia para a VGA somente abaixo do HUD. `DesenhaStatus` compara os valores atuais com `hud_score`, `hud_vidas` e `hud_tempo`, atualizando somente os campos modificados.

Essa ordem evita erros como desenhar o jipe em uma posicao antiga ou pontuar uma cratera antes de ela ser realmente ultrapassada.

## Rotinas de modo de video e desenho basico

### `ModoVideo`

- **Funcao:** ativa o modo grafico `13h`.
- **Entrada:** nenhuma.
- **Saida:** `ES` e `segmento_desenho` passam a apontar para `A000h`.
- **Como funciona:** chama `INT 10h` com `AX = 0013h`. Em seguida prepara o desenho direto na memoria VGA. E chamada no inicio do menu.

### `ModoTexto`

- **Funcao:** retorna ao modo texto padrao.
- **Entrada:** nenhuma.
- **Saida:** tela em modo `03h`.
- **Como funciona:** chama `INT 10h` com `AX = 0003h` antes do encerramento do programa.

### `LimpaTela`

- **Funcao:** preenche todo o destino grafico com preto.
- **Entrada:** `segmento_desenho` deve indicar o destino.
- **Saida:** 64000 pixels recebem a cor `00h`.
- **Como funciona:** usa `REP STOSW` para gravar palavras rapidamente. Quando o jogo esta em andamento, limpa o buffer oculto; no menu e no Game Over, limpa a tela real.

### `CalculaOffset`

- **Funcao:** converte coordenadas de tela em deslocamento de memoria.
- **Entrada:** `AX = y` e `BX = x`.
- **Saida:** `DI = y * 320 + x`.
- **Como funciona:** carrega `TELA_LARG` em `DX`, usa `MUL DX` para calcular `y * TELA_LARG` e soma `x`. Preserva `AX`, `BX` e `DX` na pilha e devolve o endereco em `DI`, sem embutir a largura em deslocamentos binarios.

### `DesenhaRet`

- **Funcao:** desenha um retangulo preenchido.
- **Entrada:** `AX` = X, `BX` = Y, `CX` = largura, `DX` = altura e `SI` = cor.
- **Saida:** retangulo gravado no destino selecionado.
- **Como funciona:** `BP` guarda a linha atual e `BX` preserva a coluna X. A rotina calcula o inicio de cada linha, grava `CX` pixels com `REP STOSB` na cor recebida em `SI` e repete por `DX` linhas. Serve para limpar, criar o ceu, a base azul e o solo, sem usar variaveis temporarias `rect_*`.

### `DesenhaSprite`

- **Funcao:** desenha qualquer bitmap com transparencia.
- **Entrada:** `SI` = endereco do bitmap, `AX` = X, `BX` = Y, `CX` = largura e `DX` = altura.
- **Saida:** pixels nao zero do sprite aparecem no destino.
- **Como funciona:** le cada byte com `LODSB`. Se o valor for zero, apenas avanca o destino; caso contrario, escreve o pixel. Por ser generica, e usada pelo jipe, naves, coracoes, relogio, crateras e rochas.

## Rotinas de texto e interface

### `EscreveTexto`

- **Funcao:** imprime uma string colorida em modo grafico.
- **Entrada:** `texto_ptr`, `texto_linha`, `texto_col` e `texto_cor`.
- **Saida:** texto desenhado pela BIOS.
- **Como funciona:** encontra uma linha da string ate `0` ou `13` (CR), chama `INT 10h/AH=13h` para a linha inteira e avanca a coordenada vertical. Dessa forma, uma string com varias linhas continua sendo um unico dado, como `titulo` e `game_over`.

### `ConverteNumero`

- **Funcao:** transforma o numero sem sinal em `AX` em cinco caracteres decimais.
- **Entrada:** `AX` com o numero.
- **Saida:** `num_buf` preenchido, por exemplo `00050`.
- **Como funciona:** divide o valor por 10 repetidamente. O resto de cada divisao vira um algarismo e e salvo de tras para frente.

### `PrintAt`

- **Funcao:** simplifica a chamada de `EscreveTexto`.
- **Entrada:** `SI` texto, `DH` linha, `DL` coluna e `BL` cor.
- **Saida:** string exibida.
- **Como funciona:** copia os registradores para as variaveis de texto e chama a rotina generica. Evita repeticao de codigo em menu, HUD e Game Over.

### `LimpaTeclado`

- **Funcao:** remove teclas que ficaram pendentes no buffer da BIOS.
- **Entrada:** nenhuma.
- **Saida:** buffer de teclado vazio.
- **Como funciona:** consulta `INT 16h/AH=01h`; enquanto houver tecla, le e remove com `AH=00h`. E usada antes de esperar a tecla no Game Over.

### `DesenhaDecoracaoMenu`

- **Funcao:** desenha o jipe e os tres tipos de nave da tela inicial.
- **Entrada:** `menu_anim_x`.
- **Saida:** decoracao desenhada na faixa central do menu.
- **Como funciona:** soma o deslocamento da animacao a posicao base de cada sprite. Quando um sprite sai pela direita, deixa de ser desenhado para evitar acesso fora da tela.

### `AtualizaMenuAnimacao`

- **Funcao:** movimenta a decoracao do menu.
- **Entrada:** `menu_anim_x`.
- **Saida:** posicao incrementada ou reiniciada em zero.
- **Como funciona:** aumenta uma unidade por quadro. Ao ultrapassar a largura da tela, retorna o grupo para a margem esquerda. Limpa no buffer apenas a faixa entre as linhas 82 e 95, desenha os quatro sprites e apresenta essa faixa pronta por `CopiaFaixaVideo`, depois de `AguardaRetraco`. A limpeza preta nao e copiada separadamente. Titulo, instrucoes e caixas permanecem na VGA.

### `DesenhaOpcoesMenu`

- **Funcao:** exibe as caixas Jogar/Sair com a cor correspondente a selecao.
- **Entrada:** `menu_opcao`, com 0 para Jogar ou 1 para Sair.
- **Saida:** opcao selecionada vermelha e a outra branca.
- **Como funciona:** usa `PrintAt` para escrever as duas caixas somente ao entrar no menu ou quando uma seta muda a selecao.

### `MenuPrincipal`

- **Funcao:** controla a tela inicial e as opcoes Jogar/Sair.
- **Entrada:** `menu_opcao`.
- **Saida:** chama `IniciaPartida` ou retorna para encerrar o programa.
- **Como funciona:** `MP_Abre` limpa a tela e desenha titulo, caixas e instrucoes uma vez. `MP_Ciclo` consulta o teclado sem bloquear e atualiza somente a animacao. Setas chamam `DesenhaOpcoesMenu` para mudar as cores; Enter confirma. Ao retornar da partida, executa `MP_Abre` para reconstruir a tela inicial.

## Rotinas de partida, entrada e salto

### `IniciaPartida`

- **Funcao:** prepara uma nova partida e executa o loop principal.
- **Entrada:** nenhuma.
- **Saida:** retorna ao menu depois de Esc ou Game Over.
- **Como funciona:** restaura vidas, placar, tempo, jipe e marcadores. Inicializa a semente aleatoria, guarda o segundo inicial do DOS e gera os primeiros obstaculos e naves. Limpa a tela uma vez para remover o menu e chama `IniciaStatus`. Em cada volta do loop chama entrada, atualizacao e desenho.

### `LeEntrada`

- **Funcao:** processa uma tecla sem interromper o jogo.
- **Entrada:** buffer de teclado da BIOS.
- **Saida:** pode alterar `jipe_x`, iniciar salto ou ativar `sair_jogo`.
- **Como funciona:** Esc encerra a partida; esquerda/direita movem o jipe tanto no chao quanto no ar. As coordenadas sao limitadas a 0..140, mantendo os 20 pixels do jipe dentro da metade esquerda da tela. Durante o breve desaparecimento apos dano, os comandos de movimento sao ignorados. Cima inicia um salto somente se o jipe estiver no chao.

### `AtualizaJogo`

- **Funcao:** organiza a atualizacao de um quadro.
- **Entrada:** estado atual da partida e `dano_frames`.
- **Saida:** estado do proximo quadro.
- **Como funciona:** reduz o contador de desaparecimento, atualiza salto e objetos, verifica colisoes e somente depois confere a pontuacao de superacao. Essa ordem impede premiar um salto que acabou em choque.

### `AtualizaSalto`

- **Funcao:** controla subida, topo e descida do jipe.
- **Entrada:** `jump_state`, `jump_count` e `jipe_y`.
- **Saida:** altura e fase do salto atualizadas.
- **Como funciona:** estado 1 sobe 3 pixels por quadro ate 15 pixels; estado 2 fica no topo; estado 3 desce 3 pixels por quadro. Enquanto qualquer estado de salto estiver ativo, chama `AvancaJipeNoAr`.

### `AvancaJipeNoAr`

- **Funcao:** desloca automaticamente o jipe no ar e mede o trecho do topo.
- **Entrada:** `jipe_x`, `jipe_x_anterior`, `jump_state`, `jump_count` e `CENARIO_VELOC`.
- **Saida:** X limitado a metade esquerda; a descida e liberada apos `JUMP_TOPO_PX`.
- **Como funciona:** soma `JUMP_VELOC_X` ao movimento por teclas. No topo, conta a distancia em relacao a pista: variacao de X do quadro mais o deslocamento do terreno, usando o valor absoluto. Mesmo no limite direito o solo continua se movendo sob o jipe, portanto o salto termina sem inventar deslocamento de tela nem ficar parado no ar.

## Atualizacao de tempo, objetos e aleatoriedade

### `AtualizaObjetos`

- **Funcao:** movimenta cenario, crateras, rochas e naves.
- **Entrada:** posicoes e velocidades configuradas.
- **Saida:** posicoes atualizadas e novos pares somente depois de ambos os obstaculos sairem.
- **Como funciona:** avanca o periodo do fundo de 0 ate `2 * FUNDO_LARGURA - 1`. Usa `MoveObjeto` para a cratera e a rocha; `OBJ_VELOC = CENARIO_VELOC` mantem o espacamento relativo ao terreno. Quando ambos recebem `OFFSCREEN_WORD`, sorteia outro par. Atualiza naves e cronometro.

### `MoveObjeto`

- **Funcao:** movimenta qualquer coordenada horizontal para a esquerda sem estouro.
- **Entrada:** `AX` = X atual; `BX` = velocidade positiva.
- **Saida:** `AX` = novo X ou `OFFSCREEN_WORD`.
- **Como funciona:** uma coordenada ja removida permanece removida. Para as demais, subtrai a velocidade; se houver emprestimo, troca o resultado negativo pela sentinela. E reutilizada em naves, crateras e rochas.

### `AtualizaTempo`

- **Funcao:** desconta todos os segundos decorridos.
- **Entrada:** `ultimo_segundo` (palavra) e `tempo` restante.
- **Saida:** tempo reduzido pela diferenca entre as leituras, sem ficar negativo.
- **Como funciona:** chama `LeSegundos`, calcula a diferenca e trata a volta dos minutos para zero a cada hora. Se a diferenca for maior ou igual ao tempo restante, grava zero. Assim um quadro lento de tres segundos desconta tres segundos, em vez de apenas um. O jogo dura menos que uma hora; a leitura deve ocorrer ao menos uma vez por hora para esse ciclo ser inequivoco.

### `LeSegundos`

- **Funcao:** converte a leitura do relogio do DOS em segundos do ciclo de uma hora.
- **Entrada:** nenhuma.
- **Saida:** `AX = minuto * SEGUNDOS_MINUTO + segundo`; `BX`, `CX` e `DX` preservados.
- **Como funciona:** usa `INT 21h/AH=2Ch`, extrai minuto de `CL` e segundo de `DH`, multiplica e soma. A mesma rotina e usada na inicializacao e na atualizacao.

### `GeraAleatorio`

- **Funcao:** produz um numero pseudoaleatorio pequeno.
- **Entrada:** `BX` com limite exclusivo maior que zero.
- **Saida:** `AX` entre zero e `BX - 1`; `aleatorio_seed` atualizado.
- **Como funciona:** aplica uma formula linear sobre a semente e calcula o resto da divisao pelo limite. E suficiente para variar tipos, alturas e pontos de surgimento sem usar bibliotecas.

### `ReiniciaBuraco`

- **Funcao:** gera uma nova cratera fora da tela, pela direita.
- **Entrada:** semente aleatoria.
- **Saida:** `buraco_x`, `buraco_tipo`, `buraco_saltado` e `buraco_pontuado` atualizados.
- **Como funciona:** sorteia pequena variacao de distancia e um dos tres bitmaps. Os marcadores sao zerados para que uma nova cratera possa dar pontos apenas uma vez.

### `ReiniciaPedra`

- **Funcao:** sorteia a rocha que segue a cratera do novo par.
- **Entrada:** `buraco_x` ja definido, `BURACO_LARG`, `OBSTACULO_ESPACO` e semente.
- **Saida:** X/tipo da rocha e marcadores reiniciados.
- **Como funciona:** calcula `pedra_x = buraco_x + BURACO_LARG + OBSTACULO_ESPACO + variacao`. Com as velocidades iguais, o espaco livre de pelo menos 150 pixels se mantem. O par seguinte so e criado quando os dois objetos terminarem o percurso, mantendo a rocha entre crateras consecutivas. O quarto indice ainda reutiliza a terceira arte; nao existem tiros nem resistencias implementados.

### `GeraGrupoNaves`

- **Funcao:** cria um grupo de uma a tres naves do mesmo tipo.
- **Entrada:** semente aleatoria e constantes do grupo.
- **Saida:** quantidade, tipo e coordenadas das naves.
- **Como funciona:** sorteia quantidade, tipo, inicio horizontal em `NAVE_SPAWN_X..NAVE_SPAWN_X + NAVE_SPAWN_FAIXA - 1` e alturas entre 15 e 86. Mantem 44 pixels entre as origens, equivalentes a 30 pixels livres entre sprites. Naves nao utilizadas ficam removidas.

### `AtualizaNaves`

- **Funcao:** desloca o grupo de naves para a esquerda.
- **Entrada:** `nave_qtd` e coordenadas X.
- **Saida:** grupo deslocado ou recriado.
- **Como funciona:** move apenas os slots ativos. Quando a ultima nave ativa sai pela esquerda, chama `GeraGrupoNaves`, garantindo que um grupo novo so surja apos o anterior terminar.

### `VerificaSuperacoes`

- **Funcao:** concede pontos uma vez por obstaculo superado por salto.
- **Entrada:** X/Y do jipe, posicoes dos obstaculos e marcadores.
- **Saida:** `score` acrescido de `PONTOS_OBSTACULO` e marcadores atualizados.
- **Como funciona:** marca a passagem no ar somente quando os intervalos horizontais se cruzam e o fundo do jipe esta acima do topo de colisao do obstaculo. Quando o obstaculo termina inteiramente atras do jipe, concede os pontos uma unica vez. E chamada depois das colisoes; perder vida reinicia os marcadores do par.

### `VerificaColisoes`

- **Funcao:** detecta contato indevido com crateras ou sobreposicao com rochas.
- **Entrada:** X/Y e dimensoes dos objetos; contador de desaparecimento.
- **Saida:** chama `PerdeVida` se houver contato.
- **Como funciona:** durante o curto desaparecimento, ignora novos danos. Para a cratera, testa a linha de apoio `BURACO_CONTATO_Y = SOLO_Y - 1`: as rodas precisam sair dela para ultrapassar o buraco. Para a rocha, testa seu retangulo real, inclusive na subida/descida. Nao existe mais imunidade automatica por estar em um estado de salto.

### `SobrepoeJipe`

- **Funcao:** teste generico de colisao entre o jipe e um retangulo.
- **Entrada:** `AX` = X, `BX` = Y, `CX` = largura, `DX` = altura do obstaculo.
- **Saida:** carry `CF=1` se ha sobreposicao; `CF=0` caso contrario.
- **Como funciona:** rejeita objetos removidos, verifica os dois intervalos horizontais e os dois verticais. Bordas que apenas encostam nao contam como sobreposicao. Preserva os registradores modificados e define o carry ao retornar.

### `PerdeVida`

- **Funcao:** aplica a penalidade de colisao.
- **Entrada:** vidas e estado da partida.
- **Saida:** uma vida a menos; jipe em X=0 e contador de desaparecimento ativo.
- **Como funciona:** reduz vidas sem passar de zero, reinicia o salto e gera um novo par coordenado. Por `DANO_DURACAO_FRAMES` quadros, `DesenhaJipe` nao desenha o veiculo; o cenario continua sendo mostrado. Ao zerar vidas, o loop principal abre Game Over.

## Desenho da partida e buffer de video

### `DesenhaJogo`

- **Funcao:** monta e apresenta um quadro completo da partida.
- **Entrada:** estado visual atual.
- **Saida:** cenario, objetos e HUD visiveis.
- **Como funciona:** seleciona `buffer_video`, desenha cenario, naves, obstaculos e jipe fora da tela; espera o retrace e chama `ApresentaBuffer`, que preserva o topo. Troca o destino para VGA e chama `DesenhaStatus`, que escreve somente valores alterados. O cenario continua sendo recomposto no buffer a cada quadro.

### `ApresentaBuffer`

- **Funcao:** apresenta a area da partida sem apagar o HUD.
- **Entrada:** `buffer_video` pronto.
- **Saida:** linhas 15 a 199 da VGA atualizadas; topo preservado.
- **Como funciona:** passa `HUD_ALT` como primeira linha e `TELA_ALT - HUD_ALT` como altura para `CopiaFaixaVideo`. Sao copiados 59200 bytes, a partir do offset 4800; nenhum byte do HUD e sobrescrito.

### `CopiaFaixaVideo`

- **Funcao:** apresenta uma faixa horizontal pronta do buffer na VGA.
- **Entrada:** `AX` = primeira linha e `DX` = quantidade de linhas; o intervalo deve estar dentro da tela.
- **Saida:** faixa copiada com registradores preservados.
- **Como funciona:** calcula o offset inicial com `CalculaOffset`, aponta `DS:SI` para a faixa do buffer e `ES:DI` para a mesma posicao na VGA. Copia `altura * 160` palavras por `REP MOVSW`. E reutilizada pelo menu (4480 bytes) e pela partida (59200 bytes).

### `AguardaRetraco`

- **Funcao:** sincroniza a apresentacao com o retrace vertical da VGA.
- **Entrada:** nenhuma.
- **Saida:** retorno no inicio de um novo ciclo vertical.
- **Como funciona:** consulta a porta `03DAh` e observa o bit 3. A copia do buffer e iniciada logo depois dessa espera, reduzindo rasgos visuais.

### `CopiaTrechoFaixa`

- **Funcao:** copia um trecho normal ou espelhado de uma linha.
- **Entrada:** `SI` = origem, `DI` = destino, `CX` = pixels; flags `faixa_transparente` e `faixa_invertida`.
- **Saida:** destino avancado e origem avancada ou recuada.
- **Como funciona:** no trecho normal opaco usa `REP MOVSB`. Nas outras variantes, copia pixel por pixel, ignorando zero quando a camada e transparente. No espelho, a origem recua enquanto o destino avanca; a direcao global das instrucoes de string nao e invertida.

### `DesenhaFaixaCenario`

- **Funcao:** apresenta uma janela de 320 pixels de um periodo normal/espelhado.
- **Entrada:** bitmap, largura, altura, Y e fase em `faixa_desloc`.
- **Saida:** faixa desenhada no buffer, sem ler fora de uma linha do bitmap.
- **Como funciona:** percorre a arte normalmente nas fases 0..399 e espelhada nas fases 400..799. Na passagem, a ultima coluna encontra uma copia dela mesma; no fechamento do ciclo, a primeira encontra outra copia da primeira. Divide cada linha em trechos nas mudancas de direcao e chama `CopiaTrechoFaixa`. Isso elimina o degrau entre bordas incompatíveis sem alterar os bytes dos sprites. A repeticao passa a ter 800 pixels e alterna a orientacao horizontal dos detalhes.

### `DesenhaCenario`

- **Funcao:** compoe ceu, montanhas, terreno e solo.
- **Entrada:** `cenario_desloc`.
- **Saida:** fundo completo no buffer.
- **Como funciona:** limpa o buffer, desenha montanhas, preenche a base azul e sobrepoe o bitmap verde com transparencia. O terreno foi elevado de Y=145 para Y=125, sem modificar os pixels da arte. Seu vale mais baixo fica na linha 168, que e a altura maxima do salto do jipe (`183 - 15`). O bitmap termina na linha 172; somente abaixo dele, entre as linhas 173 e 192, a rotina continua a cor verde-claro (`0Ah`) da ultima linha do sprite. Assim, nao existe um retangulo cobrindo o contorno ou os detalhes das montanhas, nem uma lacuna azul junto a pista. Por fim desenha a pista amarela (`0Eh`) a partir da linha 193. Todo esse desenho ocorre no buffer; a apresentacao preserva a area visivel do HUD.

### `IniciaStatus`

- **Funcao:** desenha os elementos fixos do HUD ao iniciar uma partida.
- **Entrada:** VGA limpa, com `segmento_desenho` apontando para video.
- **Saida:** rotulo SCORE, relogio e valores iniciais exibidos.
- **Como funciona:** imprime o rotulo e desenha o relogio uma vez. Inicializa `hud_score`, `hud_vidas` e `hud_tempo` com valores sentinela, diferentes dos valores iniciais, e chama `DesenhaStatus` para preencher os campos.

### `DesenhaStatus`

- **Funcao:** desenha score, vidas e tempo no topo.
- **Entrada:** `score`, `vidas` e `tempo`.
- **Saida:** HUD exibido na VGA.
- **Como funciona:** compara cada valor com o ultimo exibido (`hud_score`, `hud_vidas`, `hud_tempo`). Se nada mudou, nao escreve pixels nem texto. Quando score ou tempo mudam, sobrescreve os digitos de largura fixa com `PrintAt`; quando vidas mudam, limpa apenas o retangulo do coracao e desenha o icone correto (ou nenhum, se zerar). O rotulo e o relogio permanecem intocados. A copia da partida nunca apaga essa area.

## Escolha e desenho de sprites do jogo

### `PegaNaveAtual`

- **Funcao:** seleciona o bitmap da nave do grupo atual.
- **Entrada:** `nave_tipo` entre 0 e 2.
- **Saida:** `AX` recebe o offset de `nave_01`, `nave_02` ou `nave_03`.
- **Como funciona:** compara o tipo e devolve apenas um ponteiro. O desenho continua generico em `DesenhaSprite`.

### `PegaBuracoAtual`

- **Funcao:** seleciona a cratera sorteada.
- **Entrada:** `buraco_tipo` entre 0 e 2.
- **Saida:** `AX` recebe o offset do bitmap correspondente.
- **Como funciona:** escolhe entre `buraco_01`, `buraco_02` e `buraco_03`.

### `PegaPedraAtual`

- **Funcao:** seleciona o bitmap da rocha sorteada.
- **Entrada:** `pedra_tipo` entre 0 e 3.
- **Saida:** `AX` recebe o offset do bitmap.
- **Como funciona:** seleciona uma das tres artes fornecidas. O quarto tipo de comportamento usa visualmente `pedra_03`.

### `DesenhaNaveSeVisivel`

- **Funcao:** impede desenho de nave fora da tela.
- **Entrada:** os parametros do sprite ja estao nos registradores; `AX` contem a coordenada X.
- **Saida:** nave desenhada ou ignorada.
- **Como funciona:** compara a coordenada X com `NAVE_MAX_X`; se ainda houver espaco para o sprite inteiro, chama `DesenhaSprite`.

### `DesenhaNaves`

- **Funcao:** desenha as naves do grupo atual.
- **Entrada:** tipo, quantidade e posicoes das naves.
- **Saida:** uma a tres naves desenhadas.
- **Como funciona:** prepara tamanho e bitmap, desenha a primeira nave e so processa segunda e terceira se `nave_qtd` permitir.

### `DesenhaObstaculos`

- **Funcao:** desenha a cratera e a rocha visiveis.
- **Entrada:** posicoes e tipos dos obstaculos.
- **Saida:** sprites colocados no solo.
- **Como funciona:** verifica se cada objeto ja entrou na tela, escolhe seu bitmap por meio das rotinas `Pega...Atual` e usa `DesenhaSprite`.

### `DesenhaJipe`

- **Funcao:** desenha o jipe na posicao atual.
- **Entrada:** `jipe_x`, `jipe_y` e `dano_frames`.
- **Saida:** veiculo no buffer, ou temporariamente oculto apos dano.
- **Como funciona:** se o contador de dano estiver ativo, retorna sem desenhar. Caso contrario, carrega o bitmap e suas dimensoes em registradores e chama `DesenhaSprite`.

### `AguardaFrame`

- **Funcao:** cria uma pequena pausa de aproximadamente 25 ms.
- **Entrada:** nenhuma.
- **Saida:** execucao suspensa temporariamente.
- **Como funciona:** usa `INT 15h/AH=86h`. Atualmente e usada somente no menu para limitar a velocidade da animacao. Ela nao e usada na partida, para nao atrasar a renderizacao nem afetar o cronometro.

### `TelaGameOver`

- **Funcao:** mostra a tela de fim de jogo e o score final.
- **Entrada:** `score` final.
- **Saida:** retorna quando o jogador pressiona uma tecla.
- **Como funciona:** limpa a tela, imprime a arte ASCII `GAME OVER`, converte e mostra o placar, limpa teclas pendentes e espera uma nova tecla. A instrucao "Qualquer tecla para voltar ao menu" ocupa uma unica linha, na linha 23 (perto da base e abaixo do placar). Sua coluna e calculada por `(TELA_COLUNAS - TXT_ENTER_TAM) / 2`, com o comprimento obtido por `$`, sem contar o terminador zero. Depois o controle volta ao menu principal.

As instrucoes do menu tambem ocupam uma unica linha: "Setas: mover/pular Enter: OK Esc: sair". Sao 38 caracteres em uma tela de 40 colunas, centralizados por `MENU_AJUDA_COL` na linha `MENU_AJUDA_LIN`. As posicoes sao expressas em caracteres, nao em pixels.

## Pontos para apresentar o trabalho

- O desenho de pixels nao usa interrupcao: e feito por escrita indireta em memoria e por instrucoes de string (`STOSB`, `STOSW` e `MOVSW`).
- A BIOS fica restrita ao texto e ao controle de modo de video, como recomendado pelo enunciado.
- O HUD usa uma unica rotina generica de texto, e as artes multilineares ficam em uma unica string separada por `13`.
- O buffer de video e a principal medida contra piscada: a tela visivel nao e apagada enquanto o proximo quadro esta sendo preparado.
- O tempo usa a diferenca entre leituras do relogio do DOS; quadros lentos descontam os segundos acumulados.


## Validacao e pendencia de arte

- Executar `python -m unittest discover -s tasks -p test_logica.py` na raiz do projeto. Os testes interpretam as instrucoes das rotinas de logica do fonte e verificam movimento, colisao, pontuacao, espacamento, cronometro e copia normal/espelhada. Esse interpretador de testes nao substitui o emulador de video.
- A montagem real usa o TASM 4.1 e o Turbo Link instalados com o GUI Turbo Assembler. A pasta `tasks/verifica` guarda a configuracao, o executavel de verificacao e os logs de montagem/ligacao.
- As artes atuais das rochas continuam em 14x14. A equipe optou por redesenha-las em 12x10. Quando forem fornecidas, ajustar `PEDRA_LARG`, `PEDRA_ALT`, as coordenadas derivadas e integrar as quatro artes. Mudar apenas as dimensoes antes disso faria o desenho ler as linhas incorretamente. Essa exigencia visual continua pendente; nao foram gerados nem redimensionados sprites automaticamente.
- Disparos e resistencias das rochas continuam como mecanicas complementares fora desta correcao.
