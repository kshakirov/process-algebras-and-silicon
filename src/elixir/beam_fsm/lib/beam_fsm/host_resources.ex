defmodule BeamFsm.HostResources do
  use GenServer
  require Logger

  def start_link(_args) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end
  @impl true 
  def init(:ok) do

    state = %{cpu: cpu_stat()}
    {:ok,state}
  end

  defp cpu_stat do
    IO.puts("Collecting CPU info")
    case :os.type() do
      {:unix, :darwin} -> 
	{proc_str, 0} = System.cmd("sysctl", ["-n", "hw.logicalcpu"])
	proc_str |> String.trim() |> String.to_integer()
	
      {:unix, :linux}-> IO.puts("linex")
      0
    end
  end
  
end
