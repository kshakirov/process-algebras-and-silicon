defmodule BeamFsm.MixProject do
  use Mix.Project

  def project do
    [
      app: :beam_fsm,
      version: "0.1.0",
      elixir: "~> 1.16",
      start_permanent: Mix.env() == :prod,
      deps: []
    ]
  end

  def application do
    [
      extra_applications: [:logger, :os_mon],
      mod: {BeamFsm.Application, []}
    ]
  end
end
