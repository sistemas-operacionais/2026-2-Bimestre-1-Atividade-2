# Relatório de implementação de linha de execução em Zig

## Introdução

Este relato faz parte do processo avaliativo da disciplina de sistemas operacionais no curso superior em análise e desenvolvimento de sistemas, ofertado na Diretoria acadêmica de gestão e tecnologia da informação no campus natal-central do instituto federal de educação, ciência e tecnologia do rio grande do norte.

Tem como objetivo principal relatar como implementar linhas de execução na linguagem Zig.

O grupo de trabalho foi formado por Adriel.

## Implementando múltiplas linhas de execução em Zig

### Informações gerais sobre Zig

Zig é uma linguagem de programação de sistemas de propósito geral, de código aberto e multiparadigma (predominantemente imperativa e procedural), projetada com foco em desempenho, simplicidade e controle explícito de memória, sem coletor de lixo (garbage collector) nem fluxo de controle oculto.

A linguagem está disponível para Linux, Windows, macOS e diversos outros sistemas e arquiteturas (x86_64, ARM/AArch64, RISC-V, WebAssembly, etc.), podendo ser instalada via gerenciadores de pacotes, binários oficiais ou executada dentro de contêineres Docker.

### Criando linhas de execução

Em Zig, o suporte a múltiplas linhas de execução faz parte da biblioteca padrão por meio de `std.Thread`, que utiliza diretamente as threads nativas do sistema operacional. Diferentemente do Python, em que se instancia um objeto `threading.Thread` e depois se chama `start()`, em Zig a função `std.Thread.spawn` já cria e inicia a execução da thread imediatamente.

No `thread-1.zig`, criamos a thread passando uma configuração vazia `.{}`, a função `minhaFuncao` e uma tupla vazia de argumentos `.{}`. Em seguida, `thread.join()` bloqueia a thread principal até que a thread secundária termine sua execução (após o `std.time.sleep` de 2 segundos).

Na execução via Docker, a saída confirmou o ciclo esperado: `Thread iniciada!`, seguida por `Thread finalizada!` e, por fim, `Programa principal finalizado!`.

### Passando valores para linhas de execução

Para passar parâmetros em Zig, basta informá-los na tupla final de `std.Thread.spawn`. O compilador verifica em tempo de compilação se os tipos e a quantidade de argumentos correspondem à assinatura da função alvo.

No `thread-2.zig`, a função `saudar` recebe `nome: []const u8` (uma slice de bytes/string) e `vezes: usize`. A chamada `std.Thread.spawn(.{}, saudar, .{ "Maria", 3 })` envia esses valores diretamente para a nova linha de execução, e `thread.join()` garante que todas as mensagens sejam exibidas antes do encerramento do programa (`Olá, Maria! (mensagem 1)` até `(mensagem 3)`).

### Múltiplas linhas de execução

No `thread-3.zig`, criamos um array fixo `var threads: [5]std.Thread = undefined;` e usamos um laço `for` para iniciar 5 threads chamando a função `trabalhador` com seu índice e o tempo de 2 segundos.

Após disparar todas elas em paralelo, um segundo laço `for` chama `t.join()` em cada thread para aguardar a conclusão de todas. Na execução dentro do contêiner Docker, os trabalhadores iniciaram na ordem `0, 1, 3, 2, 4` — evidenciando o escalonamento não determinístico do sistema operacional entre threads concorrentes — e finalizaram com tempo total de **`2.00s`**, em vez dos ~10 segundos que seriam necessários em uma execução sequencial.

## Considerações finais

A implementação em Zig mostrou-se direta e previsível: a API `std.Thread` abstrai a criação de threads do sistema operacional com poucas linhas de código e sem o custo de um runtime pesado. Em comparação ao Python, o principal diferencial foi a checagem de tipos em tempo de compilação nos argumentos passados às threads e a necessidade de lidar explicitamente com tipos numéricos e unidades de tempo (como `ns_per_s` para o `sleep`). Executar todo o processo via Docker facilitou o isolamento do ambiente de compilação sem poluir o sistema host, e os testes comprovaram na prática o ganho de desempenho da execução paralela (`2.00s` contra `~10s`).