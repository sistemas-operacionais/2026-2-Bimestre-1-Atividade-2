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