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