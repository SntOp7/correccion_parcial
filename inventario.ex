defmodule Inventario do
  def leer_piezas(archivo) do   #Punto 1A: leer pieza
    case File.read(archivo) do
      {:ok, contenido} ->
        lineas = String.split(contenido, "\n", trim: true)
        piezas = Enum.map(lineas, &parsear_pieza/1)

        if Enum.any?(piezas, &match?({:error, _}, &1)) do
          {:error, "Datos inválidos en el archivo de piezas"}
        else
          {:ok, Enum.map(piezas, fn {:ok, pieza} -> pieza end)}
        end

      {:error, razon} ->
        {:error, razon}
    end
  end

  defp parsear_pieza(linea) do
    case String.split(linea, ",") do
      [codigo, nombre, valor_str, unidad, stock_str] ->
        with {valor, ""} <- Integer.parse(String.trim(valor_str)),
             {stock, ""} <- Integer.parse(String.trim(stock_str)) do
          {:ok, %Pieza{
            codigo: String.trim(codigo),
            nombre: String.trim(nombre),
            valor: valor,
            unidad: String.trim(unidad),
            stock: stock
          }}
        else
          _ -> {:error, "Formato inválido"}
        end

      _ -> {:error, "Formato inválido"}
    end
  end

  def recursivo_contar_bajo_stock(piezas, limite) do   #Punto 1B: contar stock menor
    contar_bajo_stock(piezas, limite, 0)
  end

  defp contar_bajo_stock([], _limite, contador), do: contador

  defp contar_bajo_stock([pieza | resto], limite, contador) do
    nuevo_contador = if pieza.stock < limite, do: contador + 1, else: contador
    contar_bajo_stock(resto, limite, nuevo_contador)
  end

  def leer_movimientos(archivo) do
    case File.read(archivo) do
      {:ok, contenido} ->
        lineas = String.split(contenido, "\n", trim: true)
        movimientos = Enum.map(lineas, &parsear_movimiento/1)

        if Enum.any?(movimientos, &match?({:error, _}, &1)) do
          {:error, "Datos inválidos en el archivo de movimientos"}
        else
          {:ok, Enum.map(movimientos, fn {:ok, mov} -> mov end)}
        end

      {:error, razon} ->
        {:error, razon}
    end
  end

  defp parsear_movimiento(linea) do
    case String.split(linea, ",") do
      [codigo, tipo_str, cantidad_str, fecha] ->
        tipo = case String.trim(tipo_str) |> String.upcase() do
          "ENTRADA" -> :ENTRADA
          "SALIDA" -> :SALIDA
          _ -> :INVALIDO
        end

        with {cantidad, ""} <- Integer.parse(String.trim(cantidad_str)),
             true <- tipo in [:ENTRADA, :SALIDA],
             true <- cantidad > 0 do
          {:ok, %Movimiento{
            codigo: String.trim(codigo),
            tipo: tipo,
            cantidad: cantidad,
            fecha: String.trim(fecha)
          }}
        else
          _ -> {:error, "Formato inválido"}
        end

      _ -> {:error, "Formato inválido"}
    end
  end

  def aplicar_movimientos(piezas, movimientos) do    #Punto 2A: aplicar movimientos
    Enum.map(piezas, fn pieza ->
      movs_pieza = Enum.filter(movimientos, &(&1.codigo == pieza.codigo))
      nuevo_stock = calcular_nuevo_stock(pieza.stock, movs_pieza)
      %{pieza | stock: nuevo_stock}
    end)
  end

  defp calcular_nuevo_stock(stock_inicial, movimientos) do
    Enum.reduce(movimientos, stock_inicial, fn mov, stock ->
      case mov.tipo do
        :ENTRADA -> stock + mov.cantidad
        :SALIDA -> stock - mov.cantidad
      end
    end)
  end

  def persistir_inventario(piezas, archivo) do   #Punto 2B: escribir mavimientos
    contenido = Enum.map_join(piezas, "\n", fn pieza ->
      "#{pieza.codigo},#{pieza.nombre},#{pieza.valor},#{pieza.unidad},#{pieza.stock}"
    end)

    File.write(archivo, contenido)
  end

  def suma_recursiva_movimientos(movimientos, fecha_ini, fecha_fin) do    #Punto 3: movimientos hechos en rango de tiempo
   suma_recursiva_movimientos_aux(movimientos, fecha_ini, fecha_fin, 0)
  end

  defp suma_recursiva_movimientos_aux([], _ini, _fin, total), do: total

  defp suma_recursiva_movimientos_aux([mov | resto], ini, fin, total) do
    if mov.fecha >= ini and mov.fecha <= fin do
      suma_recursiva_movimientos_aux(resto, ini, fin, total + mov.cantidad)
    else
      suma_recursiva_movimientos_aux(resto, ini, fin, total)
    end
  end

  def eliminar_duplicados_recursivo(piezas) do   #Punto 4: eliminar duplicados
    eliminar_dups(piezas, [])
  end

  defp eliminar_dups([], resultado), do: revertir(resultado, [])

  defp eliminar_dups([pieza | resto], resultado) do
    if existe_codigo?(pieza.codigo, resultado) do
      eliminar_dups(resto, resultado)
    else
      eliminar_dups(resto, [pieza | resultado])
    end
  end

  defp existe_codigo?(_codigo, []), do: false
  defp existe_codigo?(codigo, [p | resto]) do
    if p.codigo == codigo, do: true, else: existe_codigo?(codigo, resto)
  end

  defp revertir([], acc), do: acc
  defp revertir([h | t], acc), do: revertir(t, [h | acc])
end
