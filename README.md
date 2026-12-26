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
0.2.1        5.73 M      174.43 ns   ±944.03%         138 ns         441 ns
0.2.0        4.65 M      214.89 ns   ±796.30%         189 ns         464 ns
0.1.0        3.13 M      319.43 ns   ±933.98%         260 ns         941 ns

Comparison:
0.2.1        5.73 M
0.2.0        4.65 M - 1.23x slower +40.46 ns
0.1.0        3.13 M - 1.83x slower +145.00 ns

##### With input 1 KB #####
Name            ips        average  deviation         median         99th %
0.2.1      235.47 K        4.25 μs    ±96.20%        3.92 μs        9.16 μs
0.2.0      118.62 K        8.43 μs    ±35.37%        8.38 μs       19.28 μs
0.1.0       29.62 K       33.76 μs    ±21.47%       34.06 μs       54.34 μs

Comparison:
0.2.1      235.47 K
0.2.0      118.62 K - 1.99x slower +4.18 μs
0.1.0       29.62 K - 7.95x slower +29.51 μs

##### With input 32 KB #####
Name            ips        average  deviation         median         99th %
0.2.1        7.93 K      126.04 μs    ±15.81%      124.82 μs      191.02 μs
0.2.0        3.42 K      292.45 μs    ±26.48%      267.48 μs      500.66 μs
0.1.0        0.91 K     1093.90 μs     ±8.70%     1092.07 μs     1402.79 μs

Comparison:
0.2.1        7.93 K
0.2.0        3.42 K - 2.32x slower +166.41 μs
0.1.0        0.91 K - 8.68x slower +967.86 μs

##### With input 1 MB #####
Name            ips        average  deviation         median         99th %
0.2.1        251.61        3.97 ms     ±9.06%        3.98 ms        5.77 ms
0.2.0        106.48        9.39 ms    ±12.08%        9.08 ms       13.81 ms
0.1.0         29.09       34.37 ms     ±5.15%       33.99 ms       39.20 ms

Comparison:
0.2.1        251.61
0.2.0        106.48 - 2.36x slower +5.42 ms
0.1.0         29.09 - 8.65x slower +30.40 ms
```
