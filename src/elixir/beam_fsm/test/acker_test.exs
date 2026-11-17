defmodule BeamFsm.AckerTest do
  use ExUnit.Case

  test "tracks children after completing a root" do
    pid = start_supervised!(BeamFsm.Acker)
    root = <<1::128>>
    child = <<2::128>>
    wrong_root =<<3::128>>
    another_child = <<4::128>>
    assert :ok = GenServer.call(pid, {:begin_root, root})
    assert :ok = GenServer.call(pid, {:complete, root, root, [child]})
    assert %{^root => pending} = :sys.get_state(pid)
    assert pending == MapSet.new([child])
    assert {:error, :unknown_error} = GenServer.call(pid, {:complete, wrong_root,another_child , [child]})

  end
end
