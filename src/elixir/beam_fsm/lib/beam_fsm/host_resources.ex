defmodule BeamFsm.HostResources do
  use GenServer

  def start_link(_args) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @impl true
  def init(:ok) do
    {total_memory, available_memory} = memory_stat()

    state = %{
      cpu: cpu_stat(),
      total_memory: total_memory,
      available_memory: available_memory
    }

    {:ok, state}
  end

  defp cpu_stat do
    case :erlang.system_info(:logical_processors) do
      count when is_integer(count) -> count
      :unknown -> System.schedulers_online()
    end
  end

  defp memory_stat do
    memory_data = :memsup.get_system_memory_data()
    available_memory = Keyword.fetch!(memory_data, :available_memory)
    total_memory = Keyword.fetch!(memory_data, :system_total_memory)

    {total_memory, available_memory}
  end
end
