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