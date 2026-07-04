defmodule Excrc32cTest do
  use ExUnit.Case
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

  test "raises for non-binary input" do
    input = Application.get_env(:excrc32c, :non_binary_test_input, :not_a_binary)

    assert_raise FunctionClauseError, fn ->
      Excrc32c.crc32c(input)
    end
  end
end
