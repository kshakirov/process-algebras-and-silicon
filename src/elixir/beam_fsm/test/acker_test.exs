defmodule BeamFsm.AckerTest do
  use ExUnit.Case

  test "tracks children after completing a root" do
    pid = start_supervised!(BeamFsm.Acker)
    root = <<1::128>>
    child = <<2::128>>
    wrong_root = <<3::128>>
    another_child = <<4::128>>
    assert :ok = BeamFsm.Acker.begin_root(root, root)
    assert :ok = BeamFsm.Acker.complete(root, root, [child])
    assert %{^root => pending} = :sys.get_state(pid)
    assert pending == MapSet.new([child])

    assert {:error, :unknown_error} =
             BeamFsm.Acker.complete(wrong_root, another_child, [child])
  end
end
