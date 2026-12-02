defmodule BeamFsm.TcpServer do
  alias DialyxirVendored.Warnings.MapUpdate
  use GenServer
  require Logger

  @port 9300

  def start_link(_args) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @impl true
  def init(:ok) do
    options = [
      :binary,
      packet: :raw,
      active: false,
      reuseaddr: true
    ]

    {:ok, listen_socket} = :gen_tcp.listen(@port, options)
    spawn(fn -> accept_loop(listen_socket) end)
    {:ok, %{listen_socket: listen_socket, nodes: %{}, topology_map: %{}, origin_map: %{}}}
    #    {:ok, listen_socket}
  end

  defp accept_loop(listen_socket) do
    {:ok, socket} = :gen_tcp.accept(listen_socket)

    handler = BeamFsm.TcpConnection.start()

    :ok = :gen_tcp.controlling_process(socket, handler)
    send(handler, {:socket, socket})

    accept_loop(listen_socket)
  end

  @impl true
  def handle_info({:register, node_id, topology_id, pid}, state) do
    nodes = Map.put(state.nodes, {node_id, topology_id}, pid)

    case Map.fetch(state.topology_map, topology_id) do
      {:ok, map} -> handle_nodes(nodes, map, topology_id)
      :error -> :nothing
    end

    Logger.debug("Registered nodes: #{inspect(Map.keys(nodes))}")

    {:noreply, %{state | nodes: nodes}}
  end

  def handle_info({:notify_global_ack, rootId}, state) do
    case Map.fetch(state.origin_map, rootId) do
      {:ok, {node_id,topology_id}} ->
	case Map.fetch(state.nodes, {node_id,topology_id}) do
	  {:ok, pid} -> send(pid, {:global_ack, rootId})
	  {:noreply, state}
	  _-> {:noreply, state}
	end
	_->{:noreply, state}
      end
  end
  def handle_info({:remember_begin_node, topology_id,node_id, root_id}, state) do
    origin_new_map = Map.put(state.origin_map, root_id, {node_id,topology_id})
    Logger.debug("Origin map : #{inspect(Map.keys(origin_new_map))}")

    {:noreply, %{state | origin_map: origin_new_map}}
  end
  
  @impl true
  def handle_info(
        {:topology_map, <<"ST", payload_length::16-big, 6, topology_id::16-big, edges::binary>>},
        state
      ) do
    Logger.debug("Received topology map with #{byte_size(edges)} edge bytes")
    map = create_topology_map(topology_id, edges, Map.new())
    handle_nodes(state.nodes, map,topology_id)
    new_topology_map = Map.put(state.topology_map, topology_id, map)
    {:noreply, %{state | topology_map: new_topology_map}}
  end

  def handle_nodes(nodes, topology_map, topology_id) do
    Enum.each(topology_map, fn {from, to} ->
      case {Map.fetch(nodes, {from, topology_id}), Map.fetch(nodes, {to,topology_id})} do
        {{:ok, source}, {:ok, destination}} -> send(source, {:peer, destination})
        _ -> :nothing
      end
    end)
  end

  defp create_topology_map(t_id, edges, map) do
    case edges do
      <<from::16-big, to::16-big>> ->
        new_map = Map.put_new(map, from, to)
        new_map

      <<from::16-big, to::16-big, other::binary>> ->
        new_map = Map.put_new(map, from, to)
        create_topology_map(t_id, other, new_map)
    end
  end
end
