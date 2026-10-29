# Tarefas do Moon Patrol 8086

## Task 1: Criar esqueleto do programa Assembly

**Descricao:** Criar `moon.asm` com segmentos de dados/codigo, inicializacao, finalizacao e estrutura principal de chamadas.

**Acceptance criteria:**
- [ ] O programa monta no GUI Turbo Assembler.
- [ ] O programa inicia e encerra sem travar.
- [ ] As constantes principais ficam agrupadas no inicio.

**Verification:**
- [ ] Montar no GUI Turbo Assembler.
- [ ] Executar e encerrar manualmente.

**Dependencies:** None

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Small: 1 arquivo

## Task 2: Implementar rotinas basicas de video

**Descricao:** Implementar modo 13h, retorno ao modo texto, limpeza de tela, calculo de offset e desenho basico de pixel/retangulo/sprite.

**Acceptance criteria:**
- [ ] A tela entra em 320x200.
- [ ] A limpeza preenche toda a tela.
- [ ] Uma rotina generica desenha um sprite por bitmap.

**Verification:**
- [ ] Testar desenho de um retangulo colorido.
- [ ] Testar desenho de um sprite pequeno.

**Dependencies:** Task 1

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 3: Converter e organizar bitmaps principais

**Descricao:** Desenhar manualmente os sprites em grade e representar em bytes os bitmaps de jipe, naves, vidas, relogio, crateras e rochas, usando as imagens de referencia da pasta apenas como guia visual.

**Acceptance criteria:**
- [ ] Jipe tem 20x10 pixels.
- [ ] Naves tem 14x14 pixels.
- [ ] Crateras, rochas, vidas e relogio respeitam as dimensoes do enunciado.
- [ ] Nenhum sprite foi gerado automaticamente; todos foram desenhados/conferidos pela equipe.

**Verification:**
- [ ] Conferir a grade manual de cada sprite antes de copiar para o codigo.
- [ ] Desenhar cada sprite em uma tela de teste.
- [ ] Conferir visualmente no emulador.

**Dependencies:** Task 2

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 4: Implementar tela inicial e menu

**Descricao:** Criar titulo em ASCII, animacao simples dos elementos e menu Jogar/Sair com navegacao por setas e Enter.

**Acceptance criteria:**
- [ ] Opcao selecionada aparece em vermelho claro.
- [ ] Setas alternam entre Jogar e Sair.
- [ ] Enter executa a opcao selecionada.

**Verification:**
- [ ] Testar navegacao no menu.
- [ ] Testar entrada no jogo e saida do programa.

**Dependencies:** Tasks 1, 2

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 5: Implementar tela de jogo estatica

**Descricao:** Desenhar barra de status, area lunar, superficie, faixa plana amarela e jipe em posicao inicial.

**Acceptance criteria:**
- [ ] Score aparece a esquerda.
- [ ] Vidas aparecem no centro.
- [ ] Tempo aparece a direita.
- [ ] Jipe aparece sobre a faixa plana.

**Verification:**
- [ ] Conferir tela visualmente com a Figura 8 como referencia.

**Dependencies:** Tasks 2, 3

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 6: Implementar tela de Game Over

**Descricao:** Criar tela de fim com mensagem GAME OVER, score final e retorno ao menu apos qualquer tecla.

**Acceptance criteria:**
- [ ] Mensagem aparece centralizada em vermelho.
- [ ] Score final e mostrado.
- [ ] Qualquer tecla retorna ao menu.

**Verification:**
- [ ] Forcar vidas para zero e testar o fluxo.

**Dependencies:** Task 4

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Small: 1 arquivo

## Task 7: Implementar movimento horizontal do jipe

**Descricao:** Ler setas esquerda/direita sem bloquear o loop principal e mover o jipe dentro dos limites.

**Acceptance criteria:**
- [ ] Jipe move para esquerda e direita.
- [ ] Jipe nao passa da coluna 0.
- [ ] Jipe nao ultrapassa metade da largura da tela.

**Verification:**
- [ ] Testar movimento segurando as setas.

**Dependencies:** Task 5

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Small: 1 arquivo

## Task 8: Implementar salto trapezoidal

**Descricao:** Implementar salto com subida de 3 px/frame, topo por 5 px de deslocamento horizontal e descida de 3 px/frame.

**Acceptance criteria:**
- [ ] Seta para cima inicia salto.
- [ ] Jipe sobe ate 15 pixels.
- [ ] Jipe retorna ao solo sem iniciar outro salto no meio.

**Verification:**
- [ ] Testar salto parado e em movimento.

**Dependencies:** Task 7

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 9: Implementar rolagem continua da superficie lunar

**Descricao:** Fazer o terreno andar da direita para a esquerda e recompor a lateral direita sem interrupcao perceptivel.

**Acceptance criteria:**
- [ ] O cenario rola continuamente.
- [ ] O fim do terreno conecta com o inicio.
- [ ] A faixa plana permanece alinhada ao jipe.

**Verification:**
- [ ] Deixar o jogo rodando por pelo menos 1 minuto.

**Dependencies:** Task 5

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 10: Implementar crateras

**Descricao:** Gerar crateras pela direita, mover com o terreno e manter distancia minima de 150 pixels.

**Acceptance criteria:**
- [ ] Crateras tem 14x7 pixels.
- [ ] Crateras entram pela direita e saem pela esquerda.
- [ ] Crateras respeitam distancia minima.

**Verification:**
- [ ] Observar varias geracoes durante execucao.

**Dependencies:** Task 9

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 11: Implementar rochas

**Descricao:** Gerar quatro tipos de rochas entre crateras, com dimensoes maximas de 12x10 pixels.

**Acceptance criteria:**
- [ ] Quatro tipos de rochas aparecem.
- [ ] Rochas acompanham o terreno.
- [ ] Rochas ficam na faixa de deslocamento do jipe.

**Verification:**
- [ ] Observar diferentes tipos durante execucao.

**Dependencies:** Tasks 9, 10

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 12: Implementar colisoes do jipe com obstaculos, vidas e score

**Descricao:** Detectar colisao com crateras/rochas, reduzir vidas, reposicionar jipe e pontuar obstaculos superados.

**Acceptance criteria:**
- [ ] Colisao tira uma vida.
- [ ] Jipe volta para a coluna 0 apos colisao.
- [ ] Superar obstaculo soma 50 pontos uma unica vez.
- [ ] Com zero vidas, jogo chama Game Over.

**Verification:**
- [ ] Testar colisao de cratera.
- [ ] Testar colisao de rocha.
- [ ] Testar pontuacao por salto.

**Dependencies:** Tasks 8, 10, 11

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 13: Implementar grupos de naves

**Descricao:** Gerar grupos de 1 a 3 naves do mesmo tipo, dentro das linhas 15 a 100, com distancia horizontal minima de 30 pixels.

**Acceptance criteria:**
- [ ] Os tres tipos de nave podem aparecer.
- [ ] Cada grupo usa apenas um tipo de nave.
- [ ] Naves nao sobrepoem entre si.

**Verification:**
- [ ] Observar varios grupos gerados.

**Dependencies:** Task 3

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 14: Controlar ciclo de grupos de naves

**Descricao:** Mover naves para a esquerda, remover naves que sairem da tela e gerar novo grupo apenas quando o anterior acabar.

**Acceptance criteria:**
- [ ] Naves se movem da direita para esquerda.
- [ ] Naves somem ao atingir o limite esquerdo.
- [ ] Novo grupo so aparece apos o grupo anterior terminar.

**Verification:**
- [ ] Deixar o jogo rodando e acompanhar pelo menos 3 ciclos.

**Dependencies:** Task 13

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 15: Implementar disparo frontal do jipe

**Descricao:** Ao pressionar espaco, criar tiro vermelho 4x2 px que anda ate 50 pixels ou colide com obstaculo.

**Acceptance criteria:**
- [ ] Tiro frontal aparece na frente do jipe.
- [ ] Tiro anda para a direita.
- [ ] Tiro desaparece apos 50 pixels.

**Verification:**
- [ ] Testar disparo parado e em movimento.

**Dependencies:** Task 12

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 16: Implementar disparo vertical do jipe

**Descricao:** Criar tiro amarelo que sai do topo do jipe, sobe ate linha 15 ou atinge nave.

**Acceptance criteria:**
- [ ] Tiro vertical sobe corretamente.
- [ ] Tiro some na linha 15.
- [ ] Nave atingida e removida e soma 100 pontos.

**Verification:**
- [ ] Testar acerto em nave.
- [ ] Testar tiro sem acerto.

**Dependencies:** Tasks 14, 15

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 17: Implementar disparos inimigos

**Descricao:** Fazer naves ativas dispararem projeteis brancos 2x4 px em direcao a superficie.

**Acceptance criteria:**
- [ ] Projeteis inimigos descem.
- [ ] Projeteis somem ao atingir superficie.
- [ ] Projeteis nao invadem area de status.

**Verification:**
- [ ] Observar disparos de diferentes naves.

**Dependencies:** Task 14

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Task 18: Integrar colisoes de projeteis e pontuacao extra

**Descricao:** Detectar tiro inimigo contra jipe, tiro frontal contra rochas e tiro vertical contra naves, atualizando vidas e score.

**Acceptance criteria:**
- [ ] Tiro inimigo tira vida do jipe.
- [ ] Rochas 2 e 3 quebram com 1 tiro.
- [ ] Rocha 4 quebra com 2 tiros consecutivos.
- [ ] Nave destruida soma 100 pontos.

**Verification:**
- [ ] Testar cada tipo de colisao separadamente.
- [ ] Confirmar que Game Over ainda funciona.

**Dependencies:** Tasks 15, 16, 17

**Files likely touched:**
- `moon.asm`

**Estimated scope:** Medium: 1 arquivo

## Checkpoints finais
- [ ] Programa monta no GUI Turbo Assembler.
- [ ] Menu, jogo e Game Over funcionam.
- [ ] Minimo entregavel da especificacao esta demonstravel.
- [ ] Codigo contem cabecalhos de rotina com funcao, entrada e saida.
- [ ] Sprites foram criados manualmente pela equipe e podem ser explicados na apresentacao.
- [ ] A dupla consegue explicar o loop principal, desenho de sprites, movimento, colisoes e pontuacao.
