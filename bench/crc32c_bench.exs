inputs = %{
  "random 1 KB" => :rand.bytes(1024),
  "random 32 KB" => :rand.bytes(1024 * 32),
  "random 1 MB" => :rand.bytes(1024 * 1024)
}

Benchee.run(
  %{
    "excrc32c" => &Excrc32c.crc32c/1
  },
  inputs: inputs,
  time: 3,
  warmup: 1,
  memory_time: 1
)
