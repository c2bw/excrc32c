defmodule Excrc32cTest do
  use ExUnit.Case, async: true
  import Bitwise

  doctest Excrc32c

  test "calculates CRC32C for empty string" do
    assert Excrc32c.crc32c("") == 0x00000000
  end

  test "calculates CRC32C for simple strings" do
    assert Excrc32c.crc32c("123456789") == 0xE3069283
    assert Excrc32c.crc32c("Hello World") == 0x691DAA2F
    assert Excrc32c.crc32c("DYB|O") == 0x00000000
  end

  test "calculates CRC32C for longer text" do
    assert Excrc32c.crc32c("The quick brown fox jumps over the lazy dog") == 0x22620404
  end

  test "matches published CRC32C check vectors" do
    vectors = [
      {"", 0x00000000},
      {"a", 0xC1D04330},
      {"ab", 0xE2A22936},
      {"abc", 0x364B3FB7},
      {"message digest", 0x02BD79D0},
      {"abcdefghijklmnopqrstuvwxyz", 0x9EE6EF25},
      {"ABCDEFGHIJKLMNOPQRSTUVWXYZ", 0x319897CD},
      {"abcdefghijklmnopqrstuvwxyz0123456789", 0xFE84208C},
      {"123456789", 0xE3069283}
    ]

    for {input, expected} <- vectors do
      assert Excrc32c.crc32c(input) == expected
    end
  end

  test "calculates CRC32C for binary data" do
    assert Excrc32c.crc32c(<<0, 1, 2, 3, 4, 5, 255>>) == 0x288559F5
    assert Excrc32c.crc32c(<<255, 254, 253, 252, 0, 1>>) == 0x60CCF0A2
  end

  test "calculates CRC32C for binaries containing NUL bytes" do
    assert Excrc32c.crc32c("abc\0def") == 0x824B373A
    assert Excrc32c.crc32c(<<0, 0, 0, 0>>) == 0x48674BC7
  end

  test "calculates CRC32C for larger binary input" do
    data = :binary.copy("0123456789abcdef", 4096)

    assert Excrc32c.crc32c(data) == 0xC2D0F60A
  end

  test "calculates different CRC32C for different strings" do
    value1 = Excrc32c.crc32c("test1")
    value2 = Excrc32c.crc32c("test2")
    assert value1 != value2
  end

  test "matches a bitwise reference for every length up to 300 bytes" do
    for length <- 0..300 do
      data = :rand.bytes(length)
      assert Excrc32c.crc32c(data) == bitwise_crc32c(data), "mismatch for #{inspect(data)}"
    end
  end

  test "continues from a previous CRC32C at every split point" do
    data = "The quick brown fox jumps over the lazy dog"

    for split <- 0..byte_size(data) do
      <<first::binary-size(^split), second::binary>> = data
      assert Excrc32c.crc32c(Excrc32c.crc32c(first), second) == 0x22620404
    end
  end

  test "raises when the previous CRC32C is not an unsigned 32-bit integer" do
    for crc <- [-1, 0x1_0000_0000, 1.0, nil] do
      assert_raise FunctionClauseError, fn -> Excrc32c.crc32c(opaque(crc), "abc") end
    end
  end

  test "accepts iodata" do
    assert Excrc32c.crc32c([]) == 0x00000000
    assert Excrc32c.crc32c([?1, "23", [["456"], ?7] | "89"]) == 0xE3069283
  end

  test "accepts iodata when continuing from a previous CRC32C" do
    assert Excrc32c.crc32c(Excrc32c.crc32c("1234"), ["56", [?7, "89"]]) == 0xE3069283
  end

  test "raises for lists that are not iodata" do
    assert_raise ArgumentError, fn -> Excrc32c.crc32c(opaque(["abc", :not_iodata])) end
  end

  test "raises for non-binary input" do
    input = Application.get_env(:excrc32c, :non_binary_test_input, :not_a_binary)

    assert_raise FunctionClauseError, fn ->
      Excrc32c.crc32c(input)
    end
  end

  # Bit-at-a-time CRC32C, deliberately independent of the lookup tables.
  defp bitwise_crc32c(data) do
    data
    |> :binary.bin_to_list()
    |> Enum.reduce(0xFFFFFFFF, fn byte, crc ->
      Enum.reduce(1..8, bxor(crc, byte), fn _bit, crc ->
        if (crc &&& 1) == 1, do: bxor(crc >>> 1, 0x82F63B78), else: crc >>> 1
      end)
    end)
    |> bxor(0xFFFFFFFF)
  end

  # Hides a deliberately invalid value from the compiler's type checker.
  defp opaque(value), do: :erlang.binary_to_term(:erlang.term_to_binary(value))
end
