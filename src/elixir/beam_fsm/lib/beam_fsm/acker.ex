defmodule BeamFsm.Acker do
  use GenServer
  require Logger

  def start_link(_args) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @impl true
  @spec init(:ok) :: {:ok, %{}}
  def init(:ok) do
    {:ok, %{}}
  end

  def begin_root(root_id, msg_id) do
    GenServer.call(__MODULE__, {:begin_root, root_id, msg_id})
  end

  def complete(root_id, msg_id, list) do
    GenServer.call(__MODULE__, {:complete, root_id, msg_id, list})
  end

  @impl true
  def handle_call({:begin_root, rootId, _msgId}, _, state) when is_map_key(state, rootId) do
    # maybe we should treat it as error

    {:reply, {:error, :root_already_exists}, state}
  end

  def handle_call({:begin_root, rootId, msgId}, _, state) when not is_map_key(state, rootId) do
    Logger.info("Acker BEGIN root=#{Base.encode16(rootId)} message=#{Base.encode16(msgId)}")
    new_state = Map.put(state, rootId, MapSet.new([msgId]))
    {:reply, :ok, new_state}
  end

  @impl true
  def handle_call({:complete, rootId, rootId, list}, _, state)
      when is_map_key(state, rootId) and length(list) > 0 do
    new_map_set = MapSet.new(list)
    new_state = Map.put(state, rootId, new_map_set)
    {:reply, :ok, new_state}
  end

  def handle_call({:complete, rootId, completed, list}, _, state) when length(list) > 0 do
    old_map_set = Map.get(state, rootId, nil)

    case old_map_set do
      nil ->
        {:reply, {:error, :unknown_error}, state}

      _ ->
        intermediate_map_set = MapSet.delete(old_map_set, completed)
        new_map_set = Enum.into(list, intermediate_map_set)
        new_state = Map.put(state, rootId, new_map_set)
        {:reply, :ok, new_state}
    end
  end

  def handle_call({:complete, rootId, completed, []}, _, state) do
    old_map_set = Map.get(state, rootId, nil)

    case old_map_set do
      nil ->
        {:reply, {:error, :unknown_error}, state}

      _ ->
        intermediate_map_set = MapSet.delete(old_map_set, completed)

        case MapSet.size(intermediate_map_set) do
          0 ->
            Logger.info("Acker GLOBAL_ACK root=#{Base.encode16(rootId)}")
            new_state = Map.delete(state, rootId)
            {:reply, {:completed, rootId}, new_state}

          _ ->
            new_state = Map.put(state, rootId, intermediate_map_set)
            {:reply, :ok, new_state}
        end
    end
  end
end
