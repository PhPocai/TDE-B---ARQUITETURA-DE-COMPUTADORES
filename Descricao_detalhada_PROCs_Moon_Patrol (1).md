# Moon Patrol — lógica detalhada das 44 PROCs

Análise estática do arquivo `jogo.asm` enviado nesta conversa. As explicações abaixo descrevem as instruções presentes nesse arquivo; não representam confirmação de execução ou montagem no GUI Turbo Assembler.

## Como ler o programa

`PROC` declara um procedimento e `ENDP` delimita seu fim no código-fonte. `CALL` transfere a execução ao procedimento, guardando o endereço de retorno na pilha. `RET` retorna ao ponto seguinte ao `CALL`. Os rótulos internos, como `DS_Linha` e `LE_Fim`, são destinos de saltos dentro de uma rotina, não novas PROCs.

Os parâmetros são passados por registradores ou variáveis globais. `PUSH` e `POP` preservam valores na pilha; uma rotina só preserva os registradores que efetivamente salva e restaura. `CMP` compara valores atualizando flags, e os saltos condicionais decidem qual caminho executar. `JB`, `JBE`, `JA` e `JAE` fazem comparações sem sinal.

Em coordenadas de tela, aumentar X move para a direita; aumentar Y move para baixo. O endereço de um pixel é calculado por `y * 320 + x`. `DS:SI` normalmente aponta para os dados de origem; `ES:DI`, para o destino gráfico. `segmento_desenho` escolhe entre o buffer oculto e a memória VGA em `A000h`.

As operações de strings pressupõem a flag de direção limpa, para que SI e DI avancem. O fonte não executa `CLD` explicitamente; fazê-lo na inicialização tornaria essa condição explícita.

## Entrada do programa: `inicio`

`inicio` é um rótulo, não uma PROC. Primeiro configura DS com `@data`, permitindo acessar as variáveis e bitmaps. Em seguida chama `MenuPrincipal`. Quando o menu retorna pela opção Sair, chama `ModoTexto` e encerra pelo DOS com `INT 21h`, função `4Ch`. Assim, a chamada ao menu engloba todas as partidas: o programa só termina quando o próprio menu retorna.

## 1. `ModoVideo`

**Função:** preparar o ambiente gráfico. **Entrada:** nenhuma. **Saída:** modo 13h ativo, ES e `segmento_desenho` apontando para `A000h`.

Carrega `0013h` em AX e chama `INT 10h`. Depois carrega `SEG_VIDEO` em AX, transfere esse segmento para ES e registra o mesmo valor em `segmento_desenho`. A interrupção configura o vídeo; as instruções seguintes definem onde as rotinas de pixels devem escrever. Não contém laço nem decisão. É chamada na entrada de `MenuPrincipal`, antes dos ciclos de desenho.

## 2. `ModoTexto`

**Função:** restaurar a tela de texto ao sair. **Entrada:** nenhuma. **Saída:** modo 03h ativo.

Coloca `0003h` em AX e executa `INT 10h`. Depois retorna. Não altera a lógica da partida, apenas a configuração de exibição. Como é chamada depois que `MenuPrincipal` termina, evita encerrar o programa deixando o computador no modo gráfico do jogo.

## 3. `LimpaTela`

**Função:** preencher de preto o destino gráfico selecionado. **Entrada:** `segmento_desenho`. **Saída:** 64.000 bytes zerados nesse segmento.

Preserva AX, CX e DI. Configura ES com o destino, zera DI para começar no offset 0 e zera AX, que passa a fornecer dois bytes pretos por escrita. Define CX como 32.000 e executa `REP STOSW`: cada repetição grava uma palavra de dois bytes em ES:DI, totalizando 64.000 bytes. Depois restaura os três registradores. ES permanece apontando para o destino. Apesar do nome, pode limpar o buffer oculto ou a VGA.

## 4. `CalculaOffset`

**Função:** transformar coordenadas em offset. **Entrada:** AX = Y; BX = X. **Saída:** DI = Y × 320 + X.

Copia Y para DX. Calcula Y × 64 em AX e Y × 256 em DX, soma os resultados e acrescenta X. Como 64 + 256 = 320, obtém a posição linear do pixel. O resultado vai para DI, enquanto AX, BX e DX são restaurados. A rotina calcula endereços, mas não escreve pixels nem verifica se as coordenadas estão dentro da tela. Os deslocamentos de 6 e 8 bits presentes no fonte merecem a conferência de compatibilidade descrita ao final.

## 5. `DesenhaRet`

**Função:** desenhar um retângulo preenchido. **Entrada:** AX = X; BX = Y; CX = largura; DX = altura; SI = cor. **Saída:** pixels escritos no destino.

Salva os registradores gerais utilizados. Guarda Y em BP e X em BX, configurando ES a partir de `segmento_desenho`. Em `DR_Linha`, testa se ainda há linhas em DX. Para cada linha, coloca seu Y em AX e chama `CalculaOffset`. Salva CX porque `REP STOSB` consome o contador, coloca a cor de SI em AX e preenche a linha com AL. Recupera a largura, incrementa Y, decrementa a altura e repete. No fim restaura os registradores salvos. Não faz recorte de bordas: quem chama deve passar dimensões válidas.

## 6. `DesenhaSprite`

**Função:** desenhar um bitmap com transparência. **Entrada:** SI = bitmap; AX = X; BX = Y; CX = largura; DX = altura. **Saída:** pixels diferentes de zero escritos no destino.

Usa dois laços: `DS_Linha` controla as linhas e `DS_Coluna` percorre os pixels de cada linha. Calcula o endereço inicial da linha, salva sua largura e lê a próxima cor com `LODSB`, que avança SI. Se AL for zero, não grava nada; caso contrário, executa `MOV ES:[DI], AL`. DI avança mesmo no pixel transparente, preservando o alinhamento do desenho. `LOOP` controla as colunas; depois a rotina recupera a largura, avança Y e reduz a altura. Só preserva DI e BP: SI avança, DX termina zerado e outros registradores podem mudar. Cada chamada seguinte precisa preparar novamente seus parâmetros.

## 7. `EscreveTexto`

**Função:** imprimir uma string com múltiplas linhas e cor. **Entrada:** `texto_ptr`, `texto_linha`, `texto_col`, `texto_cor`. **Saída:** texto visível; `texto_linha` avança conforme as quebras.

SI percorre a string e BP marca o início de cada linha. O laço `ET_Conta` conta caracteres em CX até encontrar zero, que encerra o texto, ou 13, que separa linhas. Se há caracteres, configura ES com DS e chama `INT 10h/AH=13h`, informando ES:BP, comprimento, cor e posição em células de texto. Após imprimir, examina o separador: zero encerra; 13 é pulado e um eventual 10 seguinte também é ignorado. Incrementa a linha, mantém a coluna e repete. Linhas vazias não são impressas, mas a quebra ainda avança a posição vertical. Preserva os registradores salvos, incluindo ES, mas não desfaz a atualização da variável `texto_linha`.

## 8. `ConverteNumero`

**Função:** converter um inteiro em cinco algarismos decimais. **Entrada:** AX = número sem sinal. **Saída:** `num_buf` preenchido.

Prepara divisor 10 em BX, contador 5 em CX e DI apontando para o último algarismo do buffer. A cada repetição zera DX e divide DX:AX por 10. AX recebe o quociente; DX recebe o resto, de 0 a 9. Soma `'0'` a DL para obter o caractere ASCII e o grava no buffer. DI recua, pois as divisões produzem primeiro a unidade, depois a dezena, e assim por diante. Repete cinco vezes, produzindo zeros à esquerda: 50 vira `00050`. O terminador zero já declarado após os cinco caracteres permanece intacto. Os registradores usados são restaurados.

## 9. `PrintAt`

**Função:** simplificar a preparação de uma impressão. **Entrada:** SI = string; DH = linha; DL = coluna; BL = cor. **Saída:** texto exibido.

Copia esses quatro parâmetros para as variáveis globais esperadas por `EscreveTexto` e chama essa rotina. Não percorre a string nem interpreta suas quebras. Sua lógica é adaptar uma interface por registradores à interface por variáveis, evitando repetir essa preparação no menu, no HUD e no Game Over. As coordenadas recebidas são células de texto, não coordenadas individuais de pixels.

## 10. `LimpaTeclado`

**Função:** descartar teclas pendentes. **Entrada:** fila de teclado da BIOS. **Saída:** fila vazia.

Em `LT_Loop`, consulta `INT 16h/AH=01h`. Se não houver tecla, ZF fica ativo e `JZ` encerra. Se houver, chama `AH=00h` para consumir a tecla e retorna à consulta. A leitura só acontece depois da confirmação de disponibilidade. Isso impede que uma tecla antiga feche imediatamente a tela de Game Over. Salva e restaura AX.

## 11. `DesenhaDecoracaoMenu`

**Função:** desenhar o grupo decorativo do menu. **Entrada:** `menu_anim_x`. **Saída:** jipe e três tipos de nave desenhados quando couberem na tela.

O jipe usa X igual a `menu_anim_x`. As naves usam o mesmo deslocamento somado a 45, 90 e 135 pixels, mantendo posições relativas fixas. Para cada sprite, prepara bitmap, X, Y, largura e altura; compara X com o maior valor que permite desenhá-lo inteiro. Se ultrapassou o limite, pula esse desenho e segue ao próximo. A rotina não altera `menu_anim_x`: apenas representa sua posição atual. O recorte não é parcial: o sprite deixa de aparecer assim que não cabe inteiro.

## 12. `AtualizaMenuAnimacao`

**Função:** avançar e reiniciar a animação do menu. **Entrada:** `menu_anim_x`. **Saída:** deslocamento atualizado.

Executa `INC menu_anim_x`, portanto o movimento deste fonte é para a direita. Compara o valor com `MENU_ANIM_MAX_X`, definido como 320. Enquanto for menor ou igual, retorna; quando passa de 320, zera o deslocamento. Assim, o ciclo inclui o valor 320 antes de voltar a zero. A animação resulta da combinação desta atualização com o redesenho de `DesenhaDecoracaoMenu`. Não usa as posições das naves da partida.

## 13. `MenuPrincipal`

**Função:** controlar apresentação, seleção e início de partidas. **Entrada:** estado de `menu_opcao`. **Saída:** chama partidas ou retorna ao programa principal.

Ativa o modo gráfico uma vez e entra em `MP_Ciclo`. Limpa a tela, imprime o título, desenha a decoração e mostra as duas opções. A cor padrão é branca; a opção cujo índice coincide com `menu_opcao` recebe vermelho-claro. Consulta o teclado sem bloquear. Enter escolhe a ação; setas reconhecidas com AL = 0 alternam a seleção por `XOR menu_opcao, 1`, transformando 0 em 1 e 1 em 0. Jogar chama `IniciaPartida` e depois volta ao menu; Sair retorna. Sem confirmação, atualiza a animação, espera o intervalo e redesenha. A seleção permanece guardada entre ciclos.

## 14. `IniciaPartida`

**Função:** inicializar uma partida e manter seu laço principal. **Entrada:** nenhuma. **Saída:** retorno ao menu após Esc ou Game Over.

Restaura vidas, score, tempo, posição e estado do salto, além dos marcadores de obstáculos. Obtém uma semente pelo relógio da BIOS (`INT 1Ah`) e guarda o segundo atual do DOS. Gera cratera, rocha e grupo de naves; zera rolagem e pedido de saída. Em `LoopPartida`, lê entrada e sai imediatamente se Esc foi solicitado. Caso contrário, atualiza a lógica e desenha o quadro. Só depois verifica vidas e tempo: zero leva a `TelaGameOver`; valores restantes repetem o ciclo. Esc retorna sem essa tela. Não chama `AguardaFrame` durante a partida.

## 15. `LeEntrada`

**Função:** interpretar uma tecla por atualização. **Entrada:** fila da BIOS e estado do jipe. **Saída:** movimento, início de salto ou `sair_jogo = 1`.

Consulta disponibilidade antes de ler. Esc ativa o pedido de saída; para as setas, exige AL = 0 e compara AH com os códigos de esquerda, direita e cima. As setas laterais só funcionam com `jump_state = 0`. À esquerda, verifica se X é pelo menos 4 antes de subtrair, evitando que um valor pequeno estoure para 65535; caso contrário, fixa X em zero. À direita, calcula X + 4 antes de gravar e limita a 150. Cima só inicia salto se o jipe estiver no solo, definindo estado 1 e contador zero. Cada caminho termina sem cair no tratamento da tecla seguinte. Espaço não tem tratamento neste fonte.

## 16. `AtualizaJogo`

**Função:** organizar a lógica de um quadro. **Entrada:** estado atual. **Saída:** estado atualizado.

Chama `AtualizaSalto`, `AtualizaObjetos` e `VerificaColisoes`, nessa ordem. Primeiro resolve a posição do jipe; depois move cenário, obstáculos e naves, calcula superações e atualiza o tempo; por último testa colisões. Não desenha e não tem laço próprio: a repetição está em `IniciaPartida`. A ordem é relevante porque os testes usam as posições calculadas para aquele quadro.

## 17. `AtualizaSalto`

**Função:** executar a máquina de estados do salto. **Entrada:** `jump_state`, `jump_count`, `jipe_x`, `jipe_y`. **Saída:** posição e fase atualizadas.

Estado 0 retorna sem ação. Nos demais, chama primeiro `AvancaJipeNoAr` e depois decide a fase pelo estado resultante. No estado 1, subtrai 3 de Y e soma 3 ao contador; ao atingir 15, passa ao estado 2 e zera o contador. No estado 2, mantém Y. No estado 3, soma 3 a Y até alcançar a base 183, então fixa Y na base e zera estado e contador. O Y mínimo normal é 168. Como o avanço pode mudar o estado de 2 para 3, a descida já ocorre nessa mesma chamada. Não há gravidade ou velocidade vertical acumulada: os passos são fixos.

| Estado | Significado | Efeito em Y |
|---|---|---|
| 0 | Solo | Mantém a base |
| 1 | Subida | Subtrai 3 por atualização |
| 2 | Topo | Mantém a altura |
| 3 | Descida | Soma 3 por atualização |

## 18. `AvancaJipeNoAr`

**Função:** avançar automaticamente no salto e controlar a duração do topo. **Entrada:** X, estado e contador do salto. **Saída:** X incrementado e possível início da descida.

Compara X com 150: abaixo do limite, incrementa X em um; no limite, não move. Em seguida verifica se está no estado 2. Apenas nesse estado incrementa `jump_count`; ao atingir 5, muda para estado 3 e zera o contador. Um detalhe importante é que o contador cresce mesmo quando X já não pode aumentar. Portanto, na borda direita, são contadas atualizações no topo, não cinco pixels efetivamente percorridos. Isso garante que a descida aconteça mesmo sem espaço lateral.

## 19. `AtualizaObjetos`

**Função:** mover o mundo e acionar atualizações relacionadas. **Entrada:** posições e deslocamento atuais. **Saída:** posições, score e tempo possivelmente alterados.

Soma 1 a `cenario_desloc`, mantendo o ciclo entre 0 e 399. Subtrai 2 de `buraco_x` e `pedra_x`. Para reconhecer a saída, compara a posição sem sinal com 60000: quando a subtração passa de zero, o valor de 16 bits fica próximo de 65535 e aciona a recriação. Depois chama atualização de naves, superações e tempo. Essa estratégia detecta X negativo por sua representação sem sinal, em vez de usar uma comparação assinada. O cenário move 1 pixel por atualização e os obstáculos movem 2; por isso não permanecem presos ao mesmo ponto visual do terreno.

## 20. `AtualizaTempo`

**Função:** reduzir o contador quando o segundo do relógio muda. **Entrada:** `ultimo_segundo` e `tempo`. **Saída:** contador atualizado sem ficar negativo.

Consulta `INT 21h/AH=2Ch` e compara DH, o segundo atual, com `ultimo_segundo`. Se forem iguais, retorna. Se forem diferentes, grava o novo segundo e decrementa `tempo`, desde que ainda seja maior que zero. Isso evita descontar em cada quadro. Porém, a rotina só detecta que houve mudança: não calcula quantos segundos passaram. Se a execução ficar parada por vários segundos, descontará apenas um ao voltar. Preserva AX e DX, mas o serviço do DOS também retorna valores em CX, que não é preservado por esta PROC.

## 21. `GeraAleatorio`

**Função:** produzir um número pseudoaleatório limitado. **Entrada:** BX = limite exclusivo, maior que zero. **Saída:** AX entre 0 e BX − 1; semente atualizada.

Carrega a semente, multiplica por 25173 e soma 13849 à palavra baixa do resultado. Guarda essa palavra de 16 bits como a próxima semente: na prática, a atualização ocorre módulo 65536. Depois zera DX, divide a semente por BX e devolve o resto em AX. Usar o resto limita o resultado à faixa desejada. A mesma sequência de sementes produz a mesma sequência de resultados; a variação entre partidas vem da semente inicial baseada no relógio. BX zero causaria divisão inválida; os chamadores atuais passam limites positivos.

## 22. `ReiniciaBuraco`

**Função:** preparar uma nova cratera. **Entrada:** semente global. **Saída:** posição, tipo e marcadores reiniciados.

Sorteia um valor de 0 a 80 e soma 340, colocando a cratera entre X = 340 e X = 420, fora da tela. Sorteia outro valor entre 0 e 2 para escolher uma das três imagens. Zera `buraco_saltado` e `buraco_pontuado`, pois o novo obstáculo ainda não foi superado nem premiado. A rotina é reutilizada no início, na saída do obstáculo e na perda de vida. Não cria uma lista de crateras: reutiliza um único objeto.

## 23. `ReiniciaPedra`

**Função:** preparar uma nova rocha. **Entrada:** semente global. **Saída:** posição, tipo e marcadores reiniciados.

Sorteia de 0 a 80 e soma 460, obtendo X entre 460 e 540. Sorteia o tipo entre 0 e 3 e zera os marcadores de salto e pontuação. Apesar do comentário sobre posicionar após a cratera, não lê `buraco_x`: usa uma faixa própria. Quando ambos são reiniciados juntos, a rocha fica à direita da cratera devido às faixas escolhidas. Sortear quatro tipos não implementa resistência a tiros; não há processamento de disparos neste arquivo.

## 24. `GeraGrupoNaves`

**Função:** criar um grupo com quantidade, aparência e alturas sorteadas. **Entrada:** semente. **Saída:** `nave_qtd`, `nave_tipo` e coordenadas dos três espaços de nave.

Sorteia 0 a 2 e soma um para obter quantidade de 1 a 3. Sorteia uma única aparência, compartilhada por todo o grupo. Define X fixos em 330, 374 e 418, com 44 pixels entre inícios de sprites; como a largura é 14, ficam 30 pixels livres. Sorteia cada Y entre 15 e 86. Por fim, marca os espaços não utilizados com X = 60000. Assim, a aleatoriedade horizontal mencionada no enunciado não está implementada: variam quantidade, tipo e alturas, mas não os X iniciais.

## 25. `AtualizaNaves`

**Função:** deslocar o grupo e reconhecer seu término. **Entrada:** quantidade e posições. **Saída:** grupo movido ou substituído.

Decrementa X da primeira nave. Só decrementa a segunda se a quantidade for maior que um e a terceira se for maior que dois. Escolhe então o X da última nave do grupo: primeira, segunda ou terceira conforme a quantidade. Como todas mantêm a mesma velocidade e ordem horizontal, quando a última passa de zero, as anteriores também passaram. O valor sem sinal elevado aciona `GeraGrupoNaves`. A velocidade efetiva é 1 pixel por atualização, pois usa `DEC`, independentemente do comentário de `OBJ_VELOC`. Não existe controle de naves destruídas por tiros nesta versão.

## 26. `VerificaSuperacoes`

**Função:** reconhecer passagem por obstáculos e atribuir 50 pontos uma única vez. **Entrada:** intervalos horizontais, estado do salto e marcadores. **Saída:** score e marcadores atualizados.

Se o jipe está no ar, testa sobreposição horizontal com cada obstáculo. Há sobreposição quando a direita do jipe é maior que o X do obstáculo e a direita do obstáculo é maior que o X do jipe. Nesse caso marca o objeto como saltado. Depois, mesmo se o jipe já pousou, verifica se o objeto marcado ficou inteiramente atrás dele: direita do obstáculo menor ou igual ao X do jipe. Se ainda não pontuou, soma 50 e ativa `pontuado`. Os dois marcadores separam ter cruzado no ar de já ter recebido o prêmio, evitando pontuação repetida a cada quadro. Não verifica altura real de passagem.

## 27. `VerificaColisoes`

**Função:** detectar colisões horizontais no solo. **Entrada:** posições e estado do salto. **Saída:** possível chamada de `PerdeVida`.

Se `jump_state` for diferente de zero, retorna imediatamente. No solo, compara o intervalo horizontal do jipe com o da cratera. Se não cruzam, segue para a pedra; se cruzam, perde vida e encerra. A pedra usa o mesmo raciocínio. Encostar exatamente nas extremidades não conta, pois os testes de separação usam menor ou igual. A saída após a colisão com a cratera impede aplicar outra perda na mesma chamada. É um teste simplificado por intervalos em X, não por pixels nem por retângulos completos em X e Y. Durante todo o salto, o jipe fica imune a esses obstáculos.

## 28. `PerdeVida`

**Função:** aplicar a penalidade e reiniciar elementos. **Entrada:** vidas e estado global. **Saída:** uma vida a menos e reposicionamento.

Testa se já há zero vidas; nesse caso retorna, evitando o estouro do byte para 255. Caso contrário, decrementa vidas, coloca o jipe em `JIPE_INICIAL_X`, restaura Y e cancela o salto. Recria cratera e pedra, eliminando a sobreposição que provocou a colisão. Não reinicia score, tempo nem o grupo de naves. Também não abre Game Over diretamente: o laço principal verifica a vida zerada após desenhar. Neste fonte, `JIPE_INICIAL_X = 10`, portanto o reposicionamento não é na coluna 0 exigida no enunciado.

## 29. `DesenhaJogo`

**Função:** compor e apresentar o quadro da partida. **Entrada:** estado já calculado. **Saída:** cena e HUD exibidos.

Seleciona o segmento de `buffer_video` como destino e chama desenho de cenário, naves, obstáculos e jipe, nessa ordem. Objetos desenhados depois podem cobrir pixels anteriores. Espera o retrace e transfere o buffer completo à VGA. Depois muda `segmento_desenho` para `A000h` e desenha o HUD diretamente. O desenho não muda vidas ou posições; transforma o estado em pixels. O buffer reduz a exposição da limpeza da cena, mas o HUD fica fora dele e pode apresentar transientes entre a cópia e sua reimpressão.

## 30. `ApresentaBuffer`

**Função:** copiar o quadro oculto para a VGA. **Entrada:** buffer completo. **Saída:** seus 64.000 bytes copiados para `A000h:0000`.

Preserva registradores e segmentos usados. Configura DS:SI para a origem `buffer_video` e ES:DI para a VGA, com DI zero. Define 32.000 palavras e executa `REP MOVSW`. Cada repetição copia dois bytes e avança os ponteiros, totalizando a tela inteira. Restaura DS ao final, o que é essencial: sem isso, as próximas referências às variáveis do jogo usariam o segmento do buffer. A rotina só transfere; a espera por retrace é feita pelo chamador.

## 31. `AguardaRetraco`

**Função:** esperar o início de um novo intervalo de retrace vertical. **Entrada:** estado da porta VGA `03DAh`. **Saída:** retorno após detectar o início do retrace.

Lê a porta e testa o bit 3 com `TEST AL, 08h`. O primeiro laço espera sair de um retrace que já esteja em andamento. O segundo espera o bit voltar a 1, indicando um novo retrace. Essa sequência evita apenas entrar no meio de um intervalo existente. Preserva AX e DX. Não escreve pixels e não garante que uma cópia de 64.000 bytes termine inteira dentro do retrace; apenas sincroniza seu início.

## 32. `CopiaTrechoFaixa`

**Função:** copiar parte de uma linha do cenário. **Entrada:** DS:SI = origem; ES:DI = destino; CX = quantidade; `faixa_transparente`. **Saída:** trecho desenhado e ponteiros avançados.

Se a faixa for opaca, executa `REP MOVSB`, copiando todos os bytes, inclusive zeros. Se for transparente, lê cada byte com `LODSB` e só o grava quando não é zero; DI avança em ambos os casos e `LOOP` consome CX. A decisão permite usar a mesma rotina para montanhas opacas e terreno sobreposto. No caminho transparente, pressupõe CX maior que zero, pois o laço entra antes de testar o contador; os cálculos atuais de trechos fornecem quantidades positivas.

## 33. `DesenhaFaixaCenario`

**Função:** desenhar uma janela de 320 pixels de uma faixa circular de 400 pixels. **Entrada:** ponteiro, largura, altura, Y, deslocamento e transparência da faixa. **Saída:** camada desenhada.

BP aponta para o início da linha de origem, `draw_y` indica a linha de destino e DX conta linhas restantes. Em cada linha, calcula o destino com X = 0 e posiciona SI em BP + deslocamento. O primeiro trecho tem tamanho mínimo entre 320 e a largura restante até o fim da origem. BX guarda quantos pixels faltam para completar a tela. Copia o primeiro trecho; se faltar algo, retorna SI ao início da mesma linha e copia o restante. Depois avança BP pela largura completa de 400, incrementa Y e repete. Essa divisão implementa o retorno circular sem ler além da linha. A continuidade visual depende também de os extremos do bitmap combinarem.

Exemplo: com deslocamento 350, copia 50 pixels do final da linha e mais 270 pixels do início. O destino continua recebendo exatamente 320 pixels.

## 34. `DesenhaCenario`

**Função:** compor o fundo em camadas. **Entrada:** `cenario_desloc`. **Saída:** fundo completo no destino selecionado.

Primeiro preenche a tela inteira de preto chamando `DesenhaRet`, não `LimpaTela`. Configura a faixa de montanhas como opaca, de 400 × 48, começando em Y = 105, e a desenha com a rolagem atual. Preenche a base azul abaixo dessa faixa. Depois troca o ponteiro para o terreno, define Y = 145 e transparência, reutilizando largura, altura e deslocamento anteriores. Por último desenha a pista de 320 × 7 em Y = 193, com cor `0Eh`, amarela. Essa última camada cobre o que estiver abaixo dela. O fonte já tem pista amarela, ao contrário da documentação anterior.

## 35. `DesenhaStatus`

**Função:** mostrar score, vidas e tempo. **Entrada:** variáveis correspondentes. **Saída:** HUD visível.

Imprime o rótulo do score, converte seu valor em cinco caracteres e imprime o buffer. Seleciona o bitmap de três corações se vidas = 3, de dois se vidas = 2 e de um nos demais casos. Desenha esse bitmap e o relógio com `DesenhaSprite`. Para o tempo, zera AX antes de carregar o byte em AL, evitando lixo em AH; converte e imprime a partir de `num_buf + 3`, mostrando somente os dois últimos dígitos. A rotina não decrementa tempo nem vidas. Se for chamada com vidas zero, ainda selecionará a imagem de uma vida antes da tela de fim.

## 36. `PegaNaveAtual`

**Função:** escolher o endereço da imagem do grupo. **Entrada:** `nave_tipo`. **Saída:** AX = offset do bitmap.

Compara o tipo com 0 e 1 e retorna, respectivamente, `nave_01` ou `nave_02`. Outros valores seguem para `nave_03`; com os sorteios atuais, isso corresponde ao tipo 2. `LEA` devolve o endereço da imagem, não seu conteúdo. A rotina não desenha nem muda coordenadas. Separar escolha de imagem e desenho permite que todas as naves usem `DesenhaSprite`.

## 37. `PegaBuracoAtual`

**Função:** escolher a imagem da cratera. **Entrada:** `buraco_tipo`. **Saída:** AX = offset selecionado.

Tipo 0 retorna `buraco_01`, tipo 1 retorna `buraco_02` e o caminho restante retorna `buraco_03`. São decisões por comparação e salto, sem repetição. O chamador transfere AX para SI e prepara as coordenadas antes do desenho. Não interfere na pontuação ou no posicionamento, apenas transforma o índice lógico em um endereço de bitmap.

## 38. `PegaPedraAtual`

**Função:** escolher a imagem da rocha. **Entrada:** `pedra_tipo`, entre 0 e 3. **Saída:** AX = offset selecionado.

Os tipos 0 e 1 retornam as imagens 1 e 2. O tipo 2 retorna a imagem 3 e o tipo 3 também usa essa imagem. Portanto há quatro índices possíveis, mas apenas três artes. As comparações não tratam dano, resistência ou destruição. Neste fonte não existe outra rotina que implemente os comportamentos de um ou dois tiros mencionados nos comentários e no enunciado.

## 39. `DesenhaNaveSeVisivel`

**Função:** impedir o desenho de uma nave que não cabe na largura da tela. **Entrada:** parâmetros de sprite preparados, especialmente AX = X. **Saída:** desenho ou retorno sem desenho.

Compara X com 306, o maior início possível para uma nave de largura 14 em uma tela de 320. Se X for maior, retorna; caso contrário, chama `DesenhaSprite`. Como a comparação é sem sinal, os valores elevados resultantes de X negativo também são rejeitados. Não recorta uma nave parcialmente visível nem valida Y. A altura segura depende dos valores gerados para as naves.

## 40. `DesenhaNaves`

**Função:** desenhar a quantidade ativa de naves do grupo. **Entrada:** tipo, quantidade e coordenadas. **Saída:** naves visíveis desenhadas.

Seleciona o bitmap comum, prepara a primeira nave e chama a rotina de visibilidade. Se a quantidade for um, termina. Repete a preparação para a segunda e encerra se a quantidade for dois; caso contrário, prepara a terceira. A seleção e os parâmetros são refeitos a cada vez porque `DesenhaSprite` modifica registradores e avança SI. O comentário que fala em grupo de três simplifica demais: a lógica desenha de uma a três naves conforme `nave_qtd`.

## 41. `DesenhaObstaculos`

**Função:** desenhar cratera e rocha quando couberem na tela. **Entrada:** posições e tipos. **Saída:** obstáculos representados.

Compara o X da cratera com seu limite; se ainda está fora, pula diretamente para a pedra. Se cabe, escolhe o bitmap e prepara posição e dimensões antes de chamar `DesenhaSprite`. Faz o mesmo para a rocha. A ausência de desenho não remove o objeto: sua posição continua sendo atualizada pela lógica. Usa dimensões declaradas no fonte: cratera 14 × 7 e pedra 14 × 14, esta última divergindo dos 12 × 10 do enunciado.

## 42. `DesenhaJipe`

**Função:** representar a posição atual do jogador. **Entrada:** `jipe_x` e `jipe_y`. **Saída:** bitmap do jipe no destino.

Coloca o endereço de `jipe` em SI, carrega suas coordenadas em AX e BX e as dimensões 20 × 10 em CX e DX. Chama `DesenhaSprite` e retorna. Não verifica teclas, colisões ou salto. A animação do salto aparece porque outras rotinas mudam `jipe_y` antes desta chamada; o bitmap e suas dimensões permanecem os mesmos.

## 43. `AguardaFrame`

**Função:** solicitar uma pausa entre ciclos do menu. **Entrada:** constante `FRAME_US`. **Saída:** retorno após a espera solicitada, se o serviço for suportado.

Salva AX, CX e DX, configura `AH = 86h`, CX = 0 e DX = 25000, e chama `INT 15h`. O intervalo CX:DX é dado em microssegundos, portanto solicita aproximadamente 25 ms. Depois restaura os registradores. Não verifica a flag de erro do serviço. É chamada no menu; não regula diretamente o laço da partida. Como CX fica fixo em zero, o código atual só representa intervalos que caibam em DX.

## 44. `TelaGameOver`

**Função:** apresentar o fim da partida e esperar nova tecla. **Entrada:** score final. **Saída:** retorno para o chamador, que depois volta ao menu.

Limpa o destino gráfico e imprime a arte `GAME OVER` em vermelho-claro, começando na linha 5. A arte contém dez linhas de caracteres, agrupando visualmente GAME e OVER. Imprime o rótulo e o score convertido, depois a instrução para voltar. Chama `LimpaTeclado` antes de executar uma leitura bloqueante com `INT 16h/AH=00h`. Assim, teclas acumuladas da partida não satisfazem a espera. Ao receber uma nova tecla, retorna para `IniciaPartida`, que retorna ao menu. Aqui o bloqueio é intencional: a partida já terminou.

## Relações principais para explicar na apresentação

| Parte | Caminho principal | Ideia utilizada |
|---|---|---|
| Menu | `MenuPrincipal` → desenho, entrada, atualização da animação, espera | Repetição sem bloquear a animação |
| Partida | `IniciaPartida` → `LeEntrada` → `AtualizaJogo` → `DesenhaJogo` | Separação entre entrada, estado e imagem |
| Salto | `AtualizaSalto` → `AvancaJipeNoAr` | Máquina de estados e contadores |
| Objetos | `AtualizaObjetos` → atualização, recriação, score, tempo | Reutilização de objetos e atualização por quadro |
| Colisão | `VerificaColisoes` → `PerdeVida` | Sobreposição de intervalos horizontais |
| Pontuação | `VerificaSuperacoes` → marcadores e score | Reconhecimento de evento e bloqueio de repetição |
| Desenho | `DesenhaJogo` → buffer → `ApresentaBuffer` → HUD | Composição fora da tela e cópia para a VGA |
| Cenário | `DesenhaFaixaCenario` → `CopiaTrechoFaixa` | Janela circular dividida em até dois trechos por linha |

## Pontos em que o código precisa ser distinguido dos comentários

1. A pista já é amarela no `.asm`, pela cor `0Eh`. A documentação antiga que fala em pista verde está desatualizada nesse ponto.
2. A animação do menu já incrementa X e soma os deslocamentos das naves. O arquivo enviado move o grupo para a direita. Se o executável observado faz o contrário, é necessário conferir se foi gerado a partir deste mesmo fonte.
3. A posição inicial e após perda de vida é X = 10, não 0.
4. As pedras usam um retângulo de 14 × 14, não os 12 × 10 especificados.
5. O salto bloqueia controles laterais manuais, avança automaticamente e ignora colisões com obstáculos durante todo o período no ar.
6. O contador no topo avança mesmo quando X está no limite; nessas condições, mede atualizações, não deslocamento real.
7. O cenário avança 1 pixel, obstáculos 2 e naves 1 por atualização. O comentário de `OBJ_VELOC` não descreve a velocidade efetiva das naves.
8. Não há PROCs de disparo, dano de rocha ou destruição de nave. Quatro tipos sorteados não equivalem a quatro resistências implementadas.
9. A cópia circular evita ultrapassar o fim de cada linha, mas não comprova, sozinha, que a arte possui uma emenda visual perfeita.
10. `CalculaOffset` usa `SHL AX, 6` e `SHL DX, 8`. Contagens imediatas maiores que 1 não têm codificação nativa no 8086. Para exigir 8086 estrito, é preciso conferir a aceitação/expansão pelo montador ou usar contagem em CL, preservando CX, ou deslocamentos de um bit repetidos. Isso é uma observação estática; a montagem não foi executada nesta análise.

## Onde demonstrar o requisito de acesso direto à memória

| Trecho | Por que demonstra o requisito |
|---|---|
| `LimpaTela`: `REP STOSW` | Preenche o destino gráfico sem chamar uma interrupção para cada pixel |
| `DesenhaRet`: `REP STOSB` | Escreve sequências de pixels diretamente em ES:DI |
| `DesenhaSprite`: `MOV ES:[DI], AL` | Grava a cor no endereço calculado do pixel |
| `CopiaTrechoFaixa`: `REP MOVSB` ou `MOV ES:[DI], AL` | Copia a camada opaca ou aplica transparência por acesso à memória |
| `ApresentaBuffer`: `REP MOVSW` | Transfere o quadro completo para `A000h` |

As interrupções de texto, teclado, relógio, espera e configuração de vídeo têm outras finalidades. O desenho dos bitmaps e retângulos deste fonte usa acesso à memória e instruções de strings.
