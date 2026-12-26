defmodule Excrc32c do
  @moduledoc """
  A pure Elixir implementation of the CRC32C algorithm.

  ### Usage

  ```elixir
  iex> Excrc32c.crc32c("123456789")
  3808858755
  iex> Excrc32c.crc32c("DYB|O")
  0
  ```

  """
  import Bitwise

  @crc32c_poly 0x82F63B78
  @uint32_mask 0xFFFFFFFF

  # Slicing-by-4 lookup tables. @table_n holds the CRC of each byte value followed
  # by n zero bytes, which lets the main loop consume four bytes per step.
  table_0 =
    for byte <- 0..255 do
      Enum.reduce(1..8, byte, fn _bit, crc ->
        if (crc &&& 1) == 1 do
          bxor(crc >>> 1, @crc32c_poly)
        else
          crc >>> 1
        end
      end)
    end

  append_zero_byte = fn table ->
    for crc <- table, do: bxor(Enum.at(table_0, crc &&& 0xFF), crc >>> 8)
  end

  table_1 = append_zero_byte.(table_0)
  table_2 = append_zero_byte.(table_1)
  table_3 = append_zero_byte.(table_2)

  @table_0 List.to_tuple(table_0)
  @table_1 List.to_tuple(table_1)
  @table_2 List.to_tuple(table_2)
  @table_3 List.to_tuple(table_3)

  @typedoc "A CRC32C checksum: an unsigned 32-bit integer."
  @type crc32c :: 0..0xFFFFFFFF

  @doc """
  Calculates the CRC32C of the given iodata.

  ## Examples

      iex> Excrc32c.crc32c("123456789")
      3808858755
      iex> Excrc32c.crc32c(["1234", [?5, "6789"]])
      3808858755

  """
  @spec crc32c(iodata()) :: crc32c()
  def crc32c(data), do: crc32c(0, data)

  @doc """
  Continues a CRC32C calculation with more iodata.

  `crc` is the checksum of the data processed so far, or `0` to start. The result
  equals the checksum of all the data concatenated, so large inputs can be
  processed in chunks.

  ## Examples

      iex> crc = Excrc32c.crc32c("1234")
      iex> Excrc32c.crc32c(crc, "56789")
      3808858755

      iex> Enum.reduce(["123", "456", "789"], 0, &Excrc32c.crc32c(&2, &1))
      3808858755

  """
  @spec crc32c(crc32c(), iodata()) :: crc32c()
  def crc32c(crc, data) when crc in 0..@uint32_mask and is_binary(data) do
    crc |> bxor(@uint32_mask) |> update(data) |> bxor(@uint32_mask)
  end

  def crc32c(crc, data) when crc in 0..@uint32_mask and is_list(data) do
    crc32c(crc, IO.iodata_to_binary(data))
  end

  defp update(crc, <<word::little-32, rest::binary>>) do
    word = bxor(crc, word)

    crc =
      elem(@table_3, word &&& 0xFF)
      |> bxor(elem(@table_2, word >>> 8 &&& 0xFF))
      |> bxor(elem(@table_1, word >>> 16 &&& 0xFF))
      |> bxor(elem(@table_0, word >>> 24))

    update(crc, rest)
  end

  defp update(crc, <<byte, rest::binary>>) do
    update(bxor(elem(@table_0, bxor(crc, byte) &&& 0xFF), crc >>> 8), rest)
  end

  defp update(crc, <<>>), do: crc
end
