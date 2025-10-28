defmodule Pieza do
  defstruct [:codigo, :nombre, :valor, :unidad, :stock]

  @type t :: %__MODULE__{
    codigo: String.t(),
    nombre: String.t(),
    valor: integer(),
    unidad: String.t(),
    stock: integer()
  }
end
