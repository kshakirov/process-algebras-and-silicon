defmodule BeamFsm.OrchestratorClient do
  use GenServer
  require Logger
  @host {127, 0, 0, 1}
  @port 9400
  def start_link(_args) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @impl true
  def init(:ok) do
    state = %{
      host: @host,
      port: @port,
      socket: nil,
      status: :connecting,
      data: <<>>
    }

    {:ok, state, {:continue, :connect}}
  end

  @impl true
  def handle_continue(:connect, state) do
    options = [:binary, packet: :raw, active: false]

    case :gen_tcp.connect(state.host, state.port, options) do
      {:ok, socket} ->
        :ok = :inet.setopts(socket, active: :once)

        new_state = %{
          state
          | socket: socket,
            status: :connected
        }

        {:noreply, new_state}

      {:error, reason} ->
        {:stop, reason, state}
    end
  end

  @impl true
  def handle_info({:tcp, socket, bytes}, state) do
    Logger.debug("Received #{byte_size(bytes)} bytes from Prolog")
    response = handle_prolog_response(socket, state.data <> bytes)

    new_state =
      case response do
        {<<>>, tail} ->
          %{state | data: tail}

        {data, <<>>} ->
          Logger.debug("Complete Prolog response without tail")
          send(BeamFsm.TcpServer, {:topology_map, data})
          %{state | data: <<>>}

        {data, tail} ->
          Logger.debug("Complete Prolog response with tail")
          send(BeamFsm.TcpServer, {:topology_map, data})
          %{state | data: tail}
      end

    :ok = :inet.setopts(socket, active: :once)
    {:noreply, new_state}
  end

  @impl true
  def handle_info({:createTopology, bytes}, state) do
    Logger.debug("Received #{byte_size(bytes)} topology bytes from TCP connection")
    :gen_tcp.send(state.socket, bytes)
    Logger.debug("Topology data sent to Prolog")
    {:noreply, state}
  end

  defp handle_prolog_response(socket, <<"ST", payload_length::16-big, data::binary>>)
       when byte_size(data) < payload_length do
    Logger.debug("Incomplete response from Prolog")
    {<<>>, <<"ST", payload_length::16-big, data::binary>>}
  end

  defp handle_prolog_response(socket, <<"ST", payload_length::16-big, 6, data::binary>>)
       when byte_size(data) >= payload_length - 1 do
    Logger.debug("Decoded response from Prolog")

    {<<"ST", payload_length::16-big, 6, binary_part(data, 0, payload_length - 1)::binary>>,
     binary_part(data, payload_length - 1, byte_size(data) - (payload_length - 1))}
  end
end
