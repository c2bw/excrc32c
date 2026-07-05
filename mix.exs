defmodule Excrc32c.MixProject do
  use Mix.Project

  @version "0.2.0"
  @url "https://github.com/c2bw/excrc32c"

  def project do
    [
      app: :excrc32c,
      version: @version,
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      package: package(),
      docs: docs(),
      description: "Pure Elixir implementation of CRC32C"
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:benchee, "~> 1.5", only: :dev, runtime: false},
      {:ex_doc, "~> 0.37.3", only: :dev, runtime: false}
    ]
  end

  defp package do
    [
      name: "excrc32c",
      source_url: @url,
      files: ["lib", "mix.exs", "README.md", "LICENSE"],
      licenses: ["MIT"],
      links: %{"GitHub" => @url}
    ]
  end

  defp docs do
    [
      main: "readme",
      name: "excrc32c",
      canonical: "https://hexdocs.pm/excrc32c",
      source_url: @url,
      extras: ["README.md", "LICENSE"]
    ]
  end
end
