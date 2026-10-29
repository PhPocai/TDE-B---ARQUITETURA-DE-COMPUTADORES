# Plano de Desenvolvimento: Moon Patrol em Assembly 8086

## Visao Geral
O projeto sera uma versao academica e simplificada de Moon Patrol em Assembly 8086, executada no GUI Turbo Assembler em modo de video 13h (320x200, segmento A000h). A meta principal e entregar primeiro o minimo avaliavel: tela inicial, tela de jogo, barra de status, cenario com rolagem, jipe com movimento e salto, naves em grupos, crateras/rochas, pontuacao, vidas e tela de Game Over. Os disparos e colisoes de projeteis ficam como fase complementar, pois o documento marca esses recursos como opcionais para o minimo entregavel.

## Inventario das Referencias
- `descrição.md`: especificacao principal do trabalho.
- `Figura 2 - Exemplo de Tela Inicial..png`: referencia da tela inicial.
- `Figura 4 - Status do Jogo.png`, `Figura 5...png`, `Figura 6...png`: referencias da barra de status, vidas e relogio.
- `Figura 7 - Bitmap das naves alienígenas.png`: referencia dos tres tipos de naves.
- `Figura 8 - Exemplo de tela do jogo..png`, `Figura 9.1...png`, `Figura 9.2...png`: referencias do cenario lunar.
- `Figura 11 - Exemplos de Bitmap de Crateras.png`, `Figura 12 - Exemplos de Bitmap de Rochas..png`: referencias dos obstaculos.
- `cbd3a0f5-1ce3-4ec9-8ca6-371e2ba55796.png`: imagem do jipe, equivalente a Figura 10 citada no texto.

## Decisoes de Arquitetura
- Usar um unico arquivo principal, por exemplo `moon.asm`, para facilitar apresentacao e explicacao.
- Separar o codigo em secoes comentadas: constantes, dados/bitmaps, inicializacao, desenho, entrada, atualizacao do jogo, colisoes e telas.
- Usar constantes para todas as posicoes, tamanhos, limites e velocidades: largura da tela, linha do status, linha do solo, limite horizontal do jipe, quantidade maxima de naves, velocidades e pontuacoes.
- Desenhar sprites por rotina generica baseada em largura, altura, ponteiro do bitmap e posicao `(x, y)`.
- Os sprites devem ser criados pela equipe. O plano nao preve geracao automatica de sprites; as referencias visuais servem apenas para orientar o desenho manual e a conversao para matrizes de bytes.
- Apagar sprites redesenhando o fundo da regiao ocupada, mantendo a logica simples mesmo que nao seja a mais otimizada.
- Controlar objetos com vetores pequenos e fixos, evitando alocacao dinamica: ate 3 naves, algumas crateras/rochas ativas e poucos projeteis se a fase complementar for feita.
- Comecar com aleatoriedade simples baseada no relogio do sistema ou contador interno, suficiente para trabalho academico.
- Testar sempre no GUI Turbo Assembler, porque a apresentacao sera obrigatoriamente nesse ambiente.

## Estrutura Sugerida do Codigo
- `Constantes`: dimensoes, cores, teclas, limites e velocidades.
- `Dados do jogo`: vidas, score, tempo, estado do menu, estado do jipe, estado das naves e obstaculos.
- `Bitmaps`: jipe, naves, vidas, relogio, crateras, rochas e trechos do terreno.
- `Rotinas de video`: entrar/sair do modo 13h, limpar tela, calcular offset, desenhar pixel, retangulo e sprite.
- `Rotinas de texto`: imprimir titulo ASCII, menu, score e Game Over.
- `Rotinas de entrada`: ler teclado sem bloquear e interpretar setas, Enter, Espaco e Esc.
- `Loop principal`: ler entrada, atualizar objetos, verificar colisoes, redesenhar tela e aguardar intervalo.
- `Telas`: menu inicial, jogo e fim de jogo.

## Escopo Recomendado

### Obrigatorio
- Modo de video 13h.
- Tela inicial com titulo, animacao simples e menu Jogar/Sair.
- Barra de status com score, vidas e tempo.
- Cenario lunar com rolagem continua.
- Jipe com movimento horizontal limitado e salto trapezoidal.
- Geracao e movimento de crateras e rochas.
- Grupos de 1 a 3 naves do mesmo tipo, movendo da direita para a esquerda.
- Pontuacao por superar crateras/rochas e destruir naves se os disparos forem implementados.
- Perda de vidas, reposicionamento do jipe e Game Over.
- Comentarios de cabecalho antes de cada rotina.

### Complementar
- Disparo frontal do jipe contra rochas.
- Disparo vertical do jipe contra naves.
- Disparos das naves contra o jipe.
- Colisoes envolvendo projeteis.
- Pequenas animacoes de explosao ou piscada ao perder vida.

## Lista de Tarefas

### Fase 1: Base grafica e estrutura
- [ ] Task 1: Criar esqueleto do programa Assembly.
- [ ] Task 2: Implementar rotinas basicas de video.
- [ ] Task 3: Converter e organizar os bitmaps principais.

### Checkpoint: Base
- [ ] Programa monta e executa no GUI Turbo Assembler.
- [ ] Modo 13h abre, limpa a tela e volta corretamente ao modo texto.
- [ ] Pelo menos um sprite e desenhado por rotina generica.

### Fase 2: Telas principais
- [ ] Task 4: Implementar tela inicial e menu.
- [ ] Task 5: Implementar tela de jogo estatica com status, terreno e jipe.
- [ ] Task 6: Implementar tela de Game Over.

### Checkpoint: Navegacao
- [ ] Usuario consegue escolher Jogar e Sair.
- [ ] Jogo abre a tela principal.
- [ ] Game Over mostra score final e retorna ao menu apos tecla.

### Fase 3: Jipe e cenario
- [ ] Task 7: Implementar movimento horizontal do jipe.
- [ ] Task 8: Implementar salto trapezoidal.
- [ ] Task 9: Implementar rolagem continua da superficie lunar.

### Checkpoint: Jogabilidade basica
- [ ] Jipe move para esquerda/direita sem passar da metade da tela.
- [ ] Seta para cima executa salto completo.
- [ ] Terreno rola continuamente sem travar.

### Fase 4: Obstaculos e pontuacao
- [ ] Task 10: Implementar crateras.
- [ ] Task 11: Implementar rochas.
- [ ] Task 12: Implementar colisoes do jipe com obstaculos, vidas e score.

### Checkpoint: Minimo terrestre
- [ ] Crateras e rochas surgem pela direita e acompanham o terreno.
- [ ] Colisoes reduzem vidas e reposicionam o jipe.
- [ ] Superar obstaculos soma pontos uma unica vez.

### Fase 5: Naves
- [ ] Task 13: Implementar grupos de naves.
- [ ] Task 14: Controlar ciclo de grupos de naves.

### Checkpoint: Minimo avaliavel
- [ ] Tres tipos de naves aparecem.
- [ ] Grupos tem 1 a 3 naves do mesmo tipo.
- [ ] Novo grupo nasce apenas depois que o anterior sai ou e removido.

### Fase 6: Complementos de nota
- [ ] Task 15: Implementar disparo frontal do jipe.
- [ ] Task 16: Implementar disparo vertical do jipe.
- [ ] Task 17: Implementar disparos inimigos.
- [ ] Task 18: Integrar colisoes de projeteis e pontuacao extra.

### Checkpoint: Completo
- [ ] Todos os requisitos obrigatorios funcionam no emulador.
- [ ] Recursos complementares nao quebram o minimo avaliavel.
- [ ] Codigo esta comentado e pronto para explicacao.

## Riscos e Mitigacoes
| Risco | Impacto | Mitigacao |
|---|---|---|
| Muitos sprites e colisoes deixarem o codigo confuso | Alto | Implementar primeiro sem projeteis e adicionar tiros apenas depois do minimo estar funcionando |
| Desenho direto na memoria de video gerar calculos repetidos | Medio | Criar uma rotina unica para calcular `offset = y * 320 + x` |
| Apagar objetos deixar rastros na tela | Medio | Redesenhar fundo/terreno antes de redesenhar objetos |
| Aleatoriedade complicada em Assembly | Baixo | Usar contador simples ou hora do sistema como semente |
| Tempo curto para apresentacao | Alto | Priorizar Fases 1 a 5; Fase 6 so depois do minimo validado |

## Ordem de Implementacao Recomendada
1. Fazer aparecer algo na tela em modo 13h.
2. Criar a tela inicial.
3. Desenhar manualmente os sprites em grade e converter cada celula para codigo de cor.
4. Criar a tela de jogo parada.
5. Mover o jipe.
6. Fazer o salto.
7. Rolar o terreno.
8. Adicionar crateras e rochas.
9. Adicionar naves.
10. Fechar vidas, score e Game Over.
11. Adicionar tiros se houver tempo.

## Criterio de Pronto do Projeto
- O programa monta sem erros no GUI Turbo Assembler.
- A apresentacao consegue demonstrar: menu, inicio do jogo, movimento, salto, obstaculos, naves, pontuacao, perda de vida e Game Over.
- Cada rotina importante tem cabecalho com funcao, parametros de entrada e parametros de saida.
- As constantes principais ficam no inicio do arquivo para facilitar ajustes durante os testes.
- Os sprites usados no codigo foram desenhados e convertidos manualmente pela equipe, com explicacao simples da grade de pixels e dos codigos de cor.
