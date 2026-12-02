defmodule BeamFsm.TcpConnection do
  alias BeamFsm.Acker
  require Logger

  def start do
    spawn(fn -> await_socket() end)
  end

  defp await_socket do
    receive do
      {:socket, socket} ->
        :ok = :inet.setopts(socket, active: :once)
        loop(socket, nil, <<>>)
    end
  end

  defp loop(socket, peer_id, buffer) do
    receive do
      {:tcp, ^socket, bytes} ->
        new_buffer = framer(socket, bytes, peer_id, buffer)
        :ok = :inet.setopts(socket, active: :once)
        loop(socket, peer_id, new_buffer)

      {:peer, pid} ->
        loop(socket, pid, buffer)

      {:data_from_prefix_generator, data} ->
        :gen_tcp.send(socket, data)
        loop(socket, peer_id, buffer)
      {:global_ack, rootId} ->
	:gen_tcp.send(socket, <<"ST",17::16-big,9,rootId::binary-size(16) >>)
	loop(socket, peer_id, buffer)

      {:tcp_closed, ^socket} ->
        :ok

      {:tcp_error, ^socket, reason} ->
        Logger.error("TCP connection error: #{inspect(reason)}")
        :gen_tcp.close(socket)
    end
  end

  defp framer(socket, bytes, peer_id, buffer) do
    Logger.debug("TCP received #{byte_size(bytes)} bytes, buffered #{byte_size(buffer)}")
    extract_frames(socket, peer_id, buffer <> bytes)
  end

  defp extract_frames(socket, peer_id, data) when byte_size(data) < 4 do
    data
  end

  defp extract_frames(socket, peer_id, <<"ST", payload_length::16-big, data::binary>>)
       when byte_size(data) < payload_length do
    Logger.debug("Incomplete TCP frame: expected #{payload_length}, have #{byte_size(data)}")
    <<"ST", payload_length::16-big, data::binary>>
  end

  # here I will check for payload
  defp extract_frames(socket, peer_id, <<"ST", payload_length::16-big, data::binary>>)
       when byte_size(data) == payload_length do
    handle_bytes(socket, <<"ST", payload_length::16-big, data::binary>>, peer_id)
    <<>>
  end

  defp extract_frames(socket, peer_id, <<"ST", payload_length::16-big, data::binary>>)
       when byte_size(data) > payload_length do
    handle_bytes(
      socket,
      <<"ST", payload_length::16-big, binary_part(data, 0, payload_length)::binary>>,
      peer_id
    )

    extract_frames(
      socket,
      peer_id,
      binary_part(data, payload_length, byte_size(data) - payload_length)
    )
  end

  # here i will fail the rest 
  defp extract_frames(socket, peer_id, data) when binary_part(data, 0, 2) != "ST" < 4 do
    handle_bytes(socket, data, peer_id)
  end

  defp handle_bytes(
         socket,
         <<"ST", 5::16-big, 1, topology_id::16-big, node_id::16-big>>,
         _peer_id
       ) do
    Logger.debug("Register node #{node_id} in topology #{topology_id}")

    registered = <<"ST", 1::16-big, 2>>
    :gen_tcp.send(socket, registered)

    send(BeamFsm.TcpServer, {:register, node_id, topology_id, self()})
  end

  defp handle_bytes(
         socket,
         <<"ST", payload_length::16-big, 3, topology_data::binary>>,
         _peer_id
       ) do
    Logger.debug(
      "Forwarding topology payload (#{byte_size(topology_data)} bytes) to orchestrator"
    )

    send(
      BeamFsm.OrchestratorClient,
      {:createTopology, <<"ST", payload_length::16-big, 3, topology_data::binary>>}
    )

    :gen_tcp.send(socket, 0)
  end

  defp handle_bytes(_socket, <<"ST", len::16-big, 4, data::binary>> = frame, peer_id) do
    send(peer_id, {:data_from_prefix_generator, frame})
    :ok
  end

  defp handle_bytes(
         _socket,
         <<"ST", 37::16-big, 7, topology_id::16-big, node_id::16-big, rootId::binary-size(16), msgId::binary-size(16)>>,
         _
  ) do
    send(BeamFsm.TcpServer, {:remember_begin_node, topology_id, node_id, rootId})
    Acker.begin_root(rootId, msgId)

    :ok
  end


  defp handle_bytes(
         _socket,
         <<"ST", 35::16-big, 8, rootId::binary-size(16), msgId::binary-size(16),0,0>>,
        _
  ) do
    case Acker.complete(rootId, msgId, []) do
      {:completed, rootId} -> send(BeamFsm.TcpServer, {:notify_global_ack, rootId})
      :ok
      _  ->   :ok
    end

  end


  
  defp handle_bytes(
         _socket,
         <<"ST", _payload_length::16-big, 8, rootId::binary-size(16), msgId::binary-size(16),count::binary-size(2), children::binary>>,
         _
  ) do
    <<count_int::16-big>> = count
    case count_int * 16 == byte_size(children)  do
      true -> 
	children_list = parse_children(children,[],count_int)
	Acker.complete(rootId, msgId, children_list)
	:ok
      _-> :error 
    end
  end

  

  defp handle_bytes(socket, _bytes, _peer_id) do
    :gen_tcp.send(socket, "ERROR UNKNOWN_REQUEST")
  end

  defp parse_children(<<>>, list, 0)do
    list 
  end

  defp parse_children(<<child::binary-size(16), rest::binary>>, list, count ) when  count > 0  do
    parse_children(rest, [child | list ], count - 1)
  end
end

