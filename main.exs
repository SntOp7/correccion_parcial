defmodule Main do
  def main do
    File.write!("piezas.csv", """
    A001,Tornillo,100,unidad,10
    A002,Tuerca,50,unidad,5
    A003,Arandela,20,unidad,2
    A001,Tornillo,100,unidad,10
    """)

    File.write!("movimientos.csv", """
    A001,ENTRADA,5,2025-09-10
    A002,SALIDA,3,2025-09-12
    A003,ENTRADA,10,2025-09-20
    A001,SALIDA,2,2025-10-01
    """)

    IO.puts("1. Leyendo archivo de piezas...")
    case Inventario.leer_piezas("piezas.csv") do
      {:ok, piezas} ->
        IO.puts("#{length(piezas)} piezas cargadas correctamente")

        bajo_stock = Inventario.recursivo_contar_bajo_stock(piezas, 10)
        IO.puts("Piezas con stock < 10: #{bajo_stock}\n")

        IO.puts("2. Leyendo archivo de movimientos...")
        case Inventario.leer_movimientos("movimientos.csv") do
          {:ok, movimientos} ->
            IO.puts("#{length(movimientos)} movimientos cargados correctamente")

            piezas_actualizadas = Inventario.aplicar_movimientos(piezas, movimientos)

            Inventario.persistir_inventario(piezas_actualizadas, "inventario_actual.csv")
            IO.puts("Inventario actualizado guardado en inventario_actual.csv\n")

            IO.puts("3. Calculando total de unidades movidas...")
            total = Inventario.suma_recursiva_movimientos(movimientos, "2025-09-01", "2025-09-30")
            IO.puts("Total de unidades movidas en rango: #{total}\n")

            IO.puts("4. Eliminando duplicados...")
            piezas_sin_dups = Inventario.eliminar_duplicados_recursivo(piezas_actualizadas)
            IO.puts("Piezas únicas: #{length(piezas_sin_dups)}")

          {:error, razon} ->
            IO.puts("Error al leer movimientos: #{razon}")
        end

      {:error, razon} ->
        IO.puts("Error al leer piezas: #{razon}")
    end
  end
end

Main.main()
