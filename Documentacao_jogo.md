# Documentacao didatica do `jogo.asm`

Este documento explica o arquivo `jogo.asm`, uma implementacao em Assembly 8086 do jogo Moon Patrol simplificado, executada no modo grafico `13h` (320 x 200 pixels).

O programa usa tres ideias principais:

1. **Estado do jogo**: variaveis como `jipe_x`, `vidas`, `score` e `tempo` guardam a situacao atual da partida.
2. **Rotinas genericas**: desenho de retangulo, sprite, texto e faixa de cenario sao centralizados em procedimentos reutilizaveis.
3. **Buffer de video**: o cenario e os objetos sao desenhados primeiro em `buffer_video`, fora da tela. Depois o quadro inteiro e copiado para `A000h`. Isso evita que a limpeza da tela fique visivel e reduza a piscada.

## Convencoes importantes

- `AX`, `BX`, `CX` e `DX` sao registradores gerais do 8086.
- `DS` aponta para os dados do jogo: sprites, textos e variaveis.
- `ES` aponta para o destino grafico: buffer oculto ou memoria de video.
- A memoria de video do modo 13h inicia em `A000h` e possui 64000 bytes: `320 x 200` pixels.
- O offset de um pixel `(x, y)` e calculado por `y * 320 + x`.
- Cor `00h` nos sprites representa transparencia: esse pixel nao sobrescreve o fundo.
- `DesenhaRet` e `DesenhaSprite` recebem os dados de desenho diretamente por registradores; assim, nao dependem de variaveis temporarias globais para X, Y, largura, altura e cor.

## Fluxo geral da partida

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
  ├─ DesenhaDecoracaoMenu -> DesenhaSprite
  ├─ AtualizaMenuAnimacao
  ├─ AguardaFrame
  └─ IniciaPartida
       ├─ LeEntrada
       ├─ AtualizaJogo
       │    ├─ AtualizaSalto -> AvancaJipeNoAr
       │    ├─ AtualizaObjetos
       │    │    ├─ ReiniciaBuraco -> GeraAleatorio
       │    │    ├─ ReiniciaPedra -> GeraAleatorio
       │    │    ├─ AtualizaNaves -> GeraGrupoNaves -> GeraAleatorio
       │    │    ├─ VerificaSuperacoes
       │    │    └─ AtualizaTempo
       │    └─ VerificaColisoes -> PerdeVida
       │         ├─ ReiniciaBuraco
       │         └─ ReiniciaPedra
       └─ DesenhaJogo
            ├─ DesenhaCenario -> LimpaTela, DesenhaRet, DesenhaFaixaCenario
            │                    -> CopiaTrechoFaixa, CalculaOffset
            ├─ DesenhaNaves -> PegaNaveAtual, DesenhaNaveSeVisivel, DesenhaSprite
            ├─ DesenhaObstaculos -> PegaBuracoAtual/PegaPedraAtual -> DesenhaSprite
            ├─ DesenhaJipe -> DesenhaSprite
            ├─ AguardaRetraco -> ApresentaBuffer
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
4. `VerificaColisoes` trabalha com as posicoes ja atualizadas. Se o jipe estiver no solo e sobreposto a um obstaculo, chama `PerdeVida`.
5. `DesenhaJogo` transforma o estado final do quadro em pixels: primeiro no buffer, depois na VGA e por fim no HUD.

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
- **Como funciona:** calcula `y * 320` com deslocamentos binarios (`y * 256 + y * 64`) e soma `x`. Assim evita uma multiplicacao mais lenta.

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
- **Como funciona:** aumenta uma unidade por quadro. Ao ultrapassar a largura da tela, retorna o grupo para a margem esquerda.

### `MenuPrincipal`

- **Funcao:** controla a tela inicial e as opcoes Jogar/Sair.
- **Entrada:** `menu_opcao`.
- **Saida:** chama `IniciaPartida` ou retorna para encerrar o programa.
- **Como funciona:** redesenha titulo, decoracao e caixas. Usa leitura nao bloqueante do teclado (`INT 16h/AH=01h`), por isso a animacao continua mesmo sem teclas. Setas alternam a opcao e Enter confirma.

## Rotinas de partida, entrada e salto

### `IniciaPartida`

- **Funcao:** prepara uma nova partida e executa o loop principal.
- **Entrada:** nenhuma.
- **Saida:** retorna ao menu depois de Esc ou Game Over.
- **Como funciona:** restaura vidas, placar, tempo, jipe e marcadores. Inicializa a semente aleatoria, guarda o segundo inicial do DOS e gera os primeiros obstaculos e naves. Em cada volta do loop chama entrada, atualizacao e desenho.

### `LeEntrada`

- **Funcao:** processa uma tecla sem interromper o jogo.
- **Entrada:** buffer de teclado da BIOS.
- **Saida:** pode alterar `jipe_x`, iniciar salto ou ativar `sair_jogo`.
- **Como funciona:** Esc encerra a partida; esquerda e direita movem o jipe somente no solo; cima inicia o salto. O salto condicional depois do movimento para direita e essencial: impede que a seta direita seja interpretada como seta para cima.

### `AtualizaJogo`

- **Funcao:** organiza todas as atualizacoes logicas de um quadro.
- **Entrada:** estado atual da partida.
- **Saida:** estado do proximo quadro.
- **Como funciona:** chama, nesta ordem, `AtualizaSalto`, `AtualizaObjetos` e `VerificaColisoes`. Manter a ordem centralizada facilita explicar e depurar o jogo.

### `AtualizaSalto`

- **Funcao:** controla subida, topo e descida do jipe.
- **Entrada:** `jump_state`, `jump_count` e `jipe_y`.
- **Saida:** altura e fase do salto atualizadas.
- **Como funciona:** estado 1 sobe 3 pixels por quadro ate 15 pixels; estado 2 fica no topo; estado 3 desce 3 pixels por quadro. Enquanto qualquer estado de salto estiver ativo, chama `AvancaJipeNoAr`.

### `AvancaJipeNoAr`

- **Funcao:** desloca automaticamente o jipe para a direita durante o salto.
- **Entrada:** `jipe_x`, `jump_state` e `jump_count`.
- **Saida:** `jipe_x` avanca; a descida comeca apos cinco pixels no topo.
- **Como funciona:** aumenta `jipe_x` sem ultrapassar `JIPE_MAX_X`. No estado de topo, conta cinco avancos; entao muda o estado para descida. Isso impede que o jipe fique parado no ar quando o jogador solta as teclas.

## Atualizacao de tempo, objetos e aleatoriedade

### `AtualizaObjetos`

- **Funcao:** movimenta cenario, obstaculos e naves.
- **Entrada:** posicoes atuais dos objetos.
- **Saida:** novas posicoes e possiveis recriacoes de objetos.
- **Como funciona:** avanca o deslocamento circular do fundo, move cratera e rocha para a esquerda, recria objetos que sairam da tela, atualiza naves, confere pontuacao e atualiza o cronometro.

### `AtualizaTempo`

- **Funcao:** diminui o tempo em segundos reais.
- **Entrada:** `ultimo_segundo` e `tempo`.
- **Saida:** `tempo` diminui uma unica vez por segundo.
- **Como funciona:** usa `INT 21h/AH=2Ch`, que retorna o segundo atual em `DH`. Somente quando esse valor muda o contador e reduzido. Assim o tempo nao depende da velocidade de desenho.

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

- **Funcao:** gera uma nova rocha apos a area da cratera.
- **Entrada:** semente aleatoria.
- **Saida:** `pedra_x`, `pedra_tipo`, `pedra_saltada` e `pedra_pontuada` atualizados.
- **Como funciona:** posiciona a rocha mais a direita que a cratera e sorteia um dos quatro comportamentos. O quarto comportamento reutiliza a arte da terceira rocha porque nao existe um quarto bitmap fornecido.

### `GeraGrupoNaves`

- **Funcao:** cria um grupo de uma, duas ou tres naves do mesmo tipo.
- **Entrada:** semente aleatoria.
- **Saida:** quantidade, tipo, coordenadas X e coordenadas Y das naves.
- **Como funciona:** sorteia quantidade e tipo. O valor `3` passado a `GeraAleatorio` representa os tres sprites existentes, portanto o tipo sorteado fica entre `0` e `2`. A rotina usa espacamento horizontal de 44 pixels (30 pixels livres entre sprites de 14 pixels) e sorteia alturas entre as linhas 15 e 86. Naves nao usadas sao mantidas fora da tela.

### `AtualizaNaves`

- **Funcao:** desloca o grupo de naves para a esquerda.
- **Entrada:** `nave_qtd` e coordenadas X.
- **Saida:** grupo deslocado ou recriado.
- **Como funciona:** move apenas os slots ativos. Quando a ultima nave ativa sai pela esquerda, chama `GeraGrupoNaves`, garantindo que um grupo novo so surja apos o anterior terminar.

### `VerificaSuperacoes`

- **Funcao:** entrega pontos ao superar obstaculos pelo salto.
- **Entrada:** posicoes do jipe, cratera e rocha; estado do salto.
- **Saida:** `score` e marcadores de superacao atualizados.
- **Como funciona:** durante o salto, detecta sobreposicao horizontal e marca o obstaculo como saltado. Quando o obstaculo fica inteiramente atras do jipe, soma 50 pontos uma unica vez.

### `VerificaColisoes`

- **Funcao:** detecta choque do jipe no solo com cratera ou rocha.
- **Entrada:** limites horizontais do jipe e obstaculos.
- **Saida:** chama `PerdeVida` se houver sobreposicao.
- **Como funciona:** calcula o lado direito de cada retangulo e testa se os intervalos horizontais se cruzam. Durante salto, a rotina nao aplica colisao.

### `PerdeVida`

- **Funcao:** aplica a penalidade de colisao.
- **Entrada:** `vidas` e estado da partida.
- **Saida:** uma vida a menos; jipe e obstaculos reposicionados.
- **Como funciona:** evita valores negativos, reduz `vidas`, devolve o jipe ao inicio e recria cratera e rocha. O loop principal abre Game Over ao detectar zero vidas.

## Desenho da partida e buffer de video

### `DesenhaJogo`

- **Funcao:** monta e apresenta um quadro completo da partida.
- **Entrada:** estado visual atual.
- **Saida:** cenario, objetos e HUD visiveis.
- **Como funciona:** seleciona `buffer_video`, desenha cenario, naves, obstaculos e jipe fora da tela; espera o retrace; copia o buffer; troca o destino para VGA e desenha o HUD por ultimo.

### `ApresentaBuffer`

- **Funcao:** copia o quadro oculto para a tela VGA.
- **Entrada:** `buffer_video` completo.
- **Saida:** memoria `A000h` recebe 64000 pixels.
- **Como funciona:** muda temporariamente `DS` para o segmento do buffer, aponta `ES` para `A000h` e usa `REP MOVSW` para copiar 32000 palavras. Ao terminar, restaura os registradores e `DS`.

### `AguardaRetraco`

- **Funcao:** sincroniza a apresentacao com o retrace vertical da VGA.
- **Entrada:** nenhuma.
- **Saida:** retorno no inicio de um novo ciclo vertical.
- **Como funciona:** consulta a porta `03DAh` e observa o bit 3. A copia do buffer e iniciada logo depois dessa espera, reduzindo rasgos visuais.

### `CopiaTrechoFaixa`

- **Funcao:** copia parte de uma linha do cenario.
- **Entrada:** `SI` origem, `DI` destino, `CX` quantidade e `faixa_transparente`.
- **Saida:** ponteiros avancados e pixels copiados.
- **Como funciona:** para montanhas opacas usa `REP MOVSB`; para o terreno, copia pixel por pixel e ignora a cor preta. Assim o terreno verde pode ficar sobre as montanhas azuis.

### `DesenhaFaixaCenario`

- **Funcao:** mostra uma janela de 320 pixels de uma faixa de cenario maior.
- **Entrada:** `faixa_ptr`, `faixa_w`, `faixa_h`, `faixa_y` e `faixa_desloc`.
- **Saida:** faixa desenhada no destino grafico.
- **Como funciona:** copia do deslocamento atual ate o fim do bitmap; se faltar largura para completar a tela, continua a copia pelo inicio da mesma linha. Essa segunda copia cria a rolagem circular sem salto visual.

### `DesenhaCenario`

- **Funcao:** compoe ceu, montanhas, terreno e solo.
- **Entrada:** `cenario_desloc`.
- **Saida:** fundo completo no buffer.
- **Como funciona:** limpa o destino, desenha montanhas, preenche a base azul, sobrepoe terreno com transparencia e finalmente desenha a faixa verde do solo. A cor do solo foi mantida verde por decisao do projeto.

### `DesenhaStatus`

- **Funcao:** desenha score, vidas e tempo no topo.
- **Entrada:** `score`, `vidas` e `tempo`.
- **Saida:** HUD exibido na VGA.
- **Como funciona:** imprime score e tempo com `PrintAt`, converte numeros com `ConverteNumero` e escolhe o bitmap de coracao correspondente ao numero de vidas. E chamado apos `ApresentaBuffer` para nao desaparecer durante a copia.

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
- **Entrada:** `jipe_x` e `jipe_y`.
- **Saida:** jipe desenhado no buffer.
- **Como funciona:** carrega em registradores o bitmap, a posicao e as dimensoes do jipe, depois chama `DesenhaSprite`.

### `AguardaFrame`

- **Funcao:** cria uma pequena pausa de aproximadamente 25 ms.
- **Entrada:** nenhuma.
- **Saida:** execucao suspensa temporariamente.
- **Como funciona:** usa `INT 15h/AH=86h`. Atualmente e usada somente no menu para limitar a velocidade da animacao. Ela nao e usada na partida, para nao atrasar a renderizacao nem afetar o cronometro.

### `TelaGameOver`

- **Funcao:** mostra a tela de fim de jogo e o score final.
- **Entrada:** `score` final.
- **Saida:** retorna quando o jogador pressiona uma tecla.
- **Como funciona:** limpa a tela, imprime a arte ASCII `GAME OVER`, converte e mostra o placar, limpa teclas pendentes e espera uma nova tecla. Depois o controle volta ao menu principal.

## Pontos para apresentar o trabalho

- O desenho de pixels nao usa interrupcao: e feito por escrita indireta em memoria e por instrucoes de string (`STOSB`, `STOSW` e `MOVSW`).
- A BIOS fica restrita ao texto e ao controle de modo de video, como recomendado pelo enunciado.
- O HUD usa uma unica rotina generica de texto, e as artes multilineares ficam em uma unica string separada por `13`.
- O buffer de video e a principal medida contra piscada: a tela visivel nao e apagada enquanto o proximo quadro esta sendo preparado.
- O tempo usa o relogio do DOS, portanto nao muda quando a velocidade de desenho muda.
