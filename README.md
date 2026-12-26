# excrc32c [![Hex Version](https://img.shields.io/hexpm/v/excrc32c.svg)](https://hex.pm/packages/excrc32c) [![Hex Docs](https://img.shields.io/badge/docs-hexpm-blue.svg)](https://hexdocs.pm/excrc32c/)

A pure Elixir implementation of CRC32C.

**NOTE:** *Use a **NIF** if you need better performance, for example [`crc32cer`](https://hex.pm/packages/crc32cer).*

## Installation

The package can be installed by adding `excrc32c` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:excrc32c, "~> 0.2.1"}
  ]
end
```

### Usage

```elixir
iex> Excrc32c.crc32c("123456789")
3808858755
iex> Excrc32c.crc32c("DYB|O")
0
```

Any iodata is accepted:

```elixir
iex> Excrc32c.crc32c(["1234", [?5, "6789"]])
3808858755
```

Pass a previous checksum to process data in chunks, without loading it all into memory:

```elixir
"large_file.bin"
|> File.stream!(65_536)
|> Enum.reduce(0, fn chunk, crc -> Excrc32c.crc32c(crc, chunk) end)
```

### Performance

Tested using [`benchee`](https://github.com/bencheeorg/benchee):
```
##### With input 16 B #####
Name            ips        average  deviation         median         99th %
0.2.1        4.10 M      243.91 ns  ±1089.34%         166 ns         614 ns
0.2.0        2.93 M      341.62 ns   ±920.58%         257 ns         793 ns

Comparison:
0.2.1        4.10 M
0.2.0        2.93 M - 1.40x slower +97.71 ns

##### With input 1 KB #####
Name            ips        average  deviation         median         99th %
0.2.1      182.10 K        5.49 μs   ±194.56%        5.25 μs       15.58 μs
0.2.0       92.55 K       10.81 μs   ±265.89%        8.55 μs       25.93 μs

Comparison:
0.2.1      182.10 K
0.2.0       92.55 K - 1.97x slower +5.31 μs

##### With input 32 KB #####
Name            ips        average  deviation         median         99th %
0.2.1        6.48 K      154.23 μs    ±28.25%      139.69 μs      232.29 μs
0.2.0        3.31 K      302.42 μs    ±32.42%      283.05 μs      476.38 μs

Comparison:
0.2.1        6.48 K
0.2.0        3.31 K - 1.96x slower +148.19 μs

##### With input 1 MB #####
Name            ips        average  deviation         median         99th %
0.2.1        185.69        5.39 ms    ±17.39%        5.28 ms        7.62 ms
0.2.0         87.58       11.42 ms    ±18.26%       11.44 ms       15.48 ms

Comparison:
0.2.1        185.69
0.2.0         87.58 - 2.12x slower +6.03 ms
```
