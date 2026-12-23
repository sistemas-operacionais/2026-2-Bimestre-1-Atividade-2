# Relatório de implementação de linhas de execução em Scala

## Introdução

Este relato faz parte do processo avaliativo da disciplina de Sistemas Operacionais do curso superior em Análise e Desenvolvimento de Sistemas, ofertado pela Diretoria Acadêmica de Gestão e Tecnologia da Informação do Campus Natal-Central do Instituto Federal de Educação, Ciência e Tecnologia do Rio Grande do Norte.

O objetivo principal é apresentar como implementar linhas de execução, também chamadas de *threads*, **na linguagem Scala**. Para isso, foram desenvolvidos exemplos de criação de threads, passagem de valores para suas tarefas e execução de múltiplas threads.

O grupo de trabalho foi formado por: Loíde Barros Fragoso, Angelo Evaristo Porfirio e Caio Arthur Cardozo da Silva.

## Implementando múltiplas linhas de execução em Scala

### Informações gerais sobre Scala

Scala é uma linguagem de programação de propósito geral que combina os paradigmas de orientação a objetos e programação funcional. Ela permite trabalhar com classes, objetos e funções, sendo utilizada no desenvolvimento de diferentes tipos de aplicações.

A linguagem está disponível em seu site oficial, [scala-lang.org](https://www.scala-lang.org/), e pode ser utilizada em sistemas como Windows, Linux e macOS. Neste trabalho, foi utilizada a versão **Scala 2.13.12**, executada sobre a Máquina Virtual Java (JVM).

**Todos os códigos da atividade foram escritos em Scala.** O Docker foi utilizado para preparar o ambiente de execução, enquanto o SBT (Scala Build Tool) foi responsável pela compilação e execução do projeto.

### Organização do projeto

Os exemplos foram organizados em arquivos separados na pasta `src/main/scala/`:

- `UmaThread.scala`: criação de uma thread;
- `ArgumentosThread.scala`: passagem de argumentos para a função executada pela thread;
- `MultiplasThreads.scala`: execução de cinco threads;
- `Main.scala`: execução dos três exemplos em sequência.

A estrutura do projeto é:

```text
.dockerignore
.gitignore
Dockerfile
build.sbt
project/
    build.properties
src/
    main/
        scala/
            Main.scala
            UmaThread.scala
            ArgumentosThread.scala
            MultiplasThreads.scala
```

### Configuração do ambiente

O arquivo `build.sbt` recebeu a seguinte configuração:

```scala
scalaVersion := "2.13.12"

name := "Projeto"

version := "1.0"

Compile / mainClass := Some("Main")

Compile / run / fork := true
```

A configuração `Compile / mainClass` define `Main` como o objeto principal para o comando `run`. A configuração `Compile / run / fork` permite executar a aplicação em um processo JVM separado do SBT.

No arquivo `project/build.properties`, foi definida a versão do SBT:

```properties
sbt.version=1.9.7
```

O ambiente Docker foi configurado por meio do seguinte `Dockerfile`:

```dockerfile
FROM eclipse-temurin:17-jdk

WORKDIR /app

ADD https://repo.maven.apache.org/maven2/org/scala-sbt/sbt-launch/1.9.7/sbt-launch-1.9.7.jar /opt/sbt-launch.jar

COPY . .

RUN java -Dfile.encoding=UTF-8 -jar /opt/sbt-launch.jar compile

ENTRYPOINT ["java", "-Dfile.encoding=UTF-8", "-Dsbt.log.noformat=true", "-jar", "/opt/sbt-launch.jar"]

CMD ["run"]
```

A imagem base fornece o Java 17. O Dockerfile baixa o inicializador do SBT, copia os arquivos do projeto e compila o código Scala durante a construção da imagem.

O `ENTRYPOINT` configura a execução do SBT. O comando padrão `run` executa o objeto `Main`, mas pode ser substituído por `runMain` para executar cada exemplo individualmente.

O arquivo `.dockerignore` evita copiar arquivos gerados pela compilação e os metadados do Git para a imagem:

```text
target/
project/target/
project/project/
.git/
```

O arquivo `.gitignore` evita adicionar arquivos gerados e configurações de ferramentas ao controle de versão:

```gitignore
target/
project/target/
project/project/
.bsp/
.metals/
```

### Construção e execução

Com o Docker funcionando, os comandos devem ser executados na pasta raiz do projeto, onde está o `Dockerfile`.

Para construir a imagem:

```powershell
docker build -t meu-scala .
```

Para executar o exemplo de criação de uma thread:

```powershell
docker run --rm -it meu-scala "runMain UmaThread"
```

Para executar o exemplo de passagem de argumentos:

```powershell
docker run --rm -it meu-scala "runMain ArgumentosThread"
```

Para executar o exemplo de múltiplas threads:

```powershell
docker run --rm -it meu-scala "runMain MultiplasThreads"
```

Para executar os três exemplos em sequência:

```powershell
docker run --rm -it meu-scala
```

Após modificar os arquivos do projeto, é necessário reconstruir a imagem para executar a versão atualizada.

### Criando linhas de execução

#### Criação de uma thread em Scala

Em Scala, uma thread pode ser criada utilizando `new Thread` e fornecendo uma tarefa por meio da interface `Runnable`. O método `run()` contém o código que será executado pela nova linha de execução.

O arquivo `src/main/scala/UmaThread.scala` contém:

```scala
object UmaThread {
  def minhaFuncao(): Unit = {
    println("Thread iniciada!")
    Thread.sleep(2000)
    println("Thread finalizada!")
  }

  def main(args: Array[String]): Unit = {
    val thread = new Thread(new Runnable {
      override def run(): Unit = {
        minhaFuncao()
      }
    })

    thread.start()
    thread.join()

    println("Programa principal finalizado!")
  }
}
```

Nesse código Scala:

- `object UmaThread` define o objeto que contém o primeiro exemplo;
- `def minhaFuncao(): Unit` define uma função que não retorna um valor útil;
- `new Thread` cria uma nova thread;
- `run()` define a tarefa executada pela thread;
- `start()` inicia a nova linha de execução;
- `Thread.sleep(2000)` pausa a thread atual por aproximadamente dois segundos;
- `join()` faz a thread principal aguardar a conclusão da thread criada.

A saída do programa é:

```text
Thread iniciada!
Thread finalizada!
Programa principal finalizado!
```

O programa possui a thread principal e uma thread adicional. Como a principal chama `join()`, a mensagem de encerramento somente aparece após a conclusão da tarefa.

### Passando valores para linhas de execução

Em Scala, podemos definir uma função com parâmetros e chamá-la dentro do método `run()`, informando os valores que serão utilizados pela thread.

No exemplo abaixo, a função `saudar` recebe um nome e a quantidade de mensagens que devem ser exibidas.

O arquivo `src/main/scala/ArgumentosThread.scala` contém:

```scala
object ArgumentosThread {
  def saudar(nome: String, vezes: Int): Unit = {
    for (i <- 1 to vezes) {
      println(s"Olá, $nome! (mensagem $i)")
    }
  }

  def main(args: Array[String]): Unit = {
    val thread = new Thread(new Runnable {
      override def run(): Unit = {
        saudar("Maria", 3)
      }
    })

    thread.start()
    thread.join()
  }
}
```

Os parâmetros possuem tipos explícitos: `nome` é do tipo `String`, e `vezes` é do tipo `Int`. Na chamada `saudar("Maria", 3)`, esses parâmetros recebem os valores `"Maria"` e `3`.

O laço `for (i <- 1 to vezes)` percorre os números de 1 até a quantidade informada. Já a expressão `s"Olá, $nome! (mensagem $i)"` utiliza a interpolação de strings do Scala para inserir os valores das variáveis na mensagem.

A saída do programa é:

```text
Olá, Maria! (mensagem 1)
Olá, Maria! (mensagem 2)
Olá, Maria! (mensagem 3)
```

Esse exemplo cria uma única thread adicional, que executa a função e imprime três mensagens.

### Múltiplas linhas de execução

Para implementar múltiplas threads em Scala, foi criada uma coleção com cinco objetos `Thread`. Cada thread executa a função `trabalhador`, recebendo um número de identificação entre 0 e 4.

O arquivo `src/main/scala/MultiplasThreads.scala` contém:

```scala
object MultiplasThreads {
  def trabalhador(numero: Int): Unit = {
    println(s"Trabalhador $numero começou")
    Thread.sleep(2000)
    println(s"Trabalhador $numero terminou")
  }

  def main(args: Array[String]): Unit = {
    val threads = (0 until 5).map { i =>
      new Thread(new Runnable {
        override def run(): Unit = {
          trabalhador(i)
        }
      })
    }

    threads.foreach(_.start())

    threads.foreach(_.join())

    println("Todos os trabalhadores terminaram!")
  }
}
```

A expressão `0 until 5` gera os números de 0 a 4. O método `map`, utilizado nas coleções do Scala, transforma cada número em um objeto `Thread`, formando uma coleção com cinco threads.

A instrução:

```scala
threads.foreach(_.start())
```

percorre a coleção e inicia todas as threads. Ela equivale a:

```scala
threads.foreach(thread => thread.start())
```

Depois, a instrução:

```scala
threads.foreach(_.join())
```

faz a thread principal aguardar a conclusão de cada uma das threads criadas. Todas são iniciadas antes dessa espera.

Na execução realizada, as mensagens do programa apareceram nesta ordem:

```text
Trabalhador 1 começou
Trabalhador 0 começou
Trabalhador 4 começou
Trabalhador 3 começou
Trabalhador 2 começou
Trabalhador 1 terminou
Trabalhador 3 terminou
Trabalhador 2 terminou
Trabalhador 0 terminou
Trabalhador 4 terminou
Todos os trabalhadores terminaram!
```

A ordem das mensagens pode variar entre as execuções, pois depende do escalonamento das threads pelo sistema operacional. A mensagem final, entretanto, somente aparece quando todas terminam.

Esse exemplo demonstra a execução concorrente de tarefas em Scala. A execução em paralelo, com tarefas sendo processadas simultaneamente, depende dos recursos disponíveis e do escalonamento do sistema operacional.

### Execução dos três exemplos em sequência

O arquivo `src/main/scala/Main.scala` chama os três exemplos:

```scala
object Main {
  def main(args: Array[String]): Unit = {
    UmaThread.main(Array.empty[String])
    ArgumentosThread.main(Array.empty[String])
    MultiplasThreads.main(Array.empty[String])
  }
}
```

Cada chamada termina antes de a próxima começar, pois os exemplos utilizam `join()` para aguardar a conclusão de suas threads.

## Validação da execução

Os três exemplos foram executados individualmente em contêineres Docker e finalizaram com a indicação `[success]` do SBT.

No primeiro exemplo, a thread principal aguardou a conclusão da thread criada. No segundo, a função recebeu os argumentos `"Maria"` e `3`, exibindo três mensagens. No terceiro, os cinco trabalhadores executaram suas tarefas, e a mensagem final apareceu somente após todos terminarem.

Durante a execução pelo SBT, as mensagens dos programas apareceram acompanhadas do prefixo `[info]`. Esse prefixo foi omitido nos blocos de saída apresentados neste relatório para facilitar a leitura.

## Considerações finais

A atividade apresentou a implementação de linhas de execução **na linguagem Scala**, abordando a criação de uma thread, a passagem de valores para sua tarefa e a execução concorrente de múltiplas threads.

Nos exemplos, foram utilizados recursos da linguagem Scala, como funções declaradas com `def`, objetos definidos com `object`, interpolação de strings e operações sobre coleções com `map` e `foreach`. Para controlar as threads, foram empregados a classe `Thread` e os métodos `start()` e `join()`, acessíveis pela integração do Scala com a JVM.

O Docker forneceu o ambiente necessário para compilar e executar os programas. A lógica de criação, execução e espera das threads foi implementada no código Scala.
