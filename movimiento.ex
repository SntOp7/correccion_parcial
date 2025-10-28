defmodule Movimiento do
  defstruct [:codigo, :tipo, :cantidad, :fecha]

  @type t :: %__MODULE__{
    codigo: String.t(),
    tipo: atom(),
    cantidad: integer(),
    fecha: String.t()
  }
end
