defmodule BeamFsm.HostResourcesTest do
  use ExUnit.Case

  test "captures CPU and memory snapshot at startup" do
    assert {:ok, _} = Application.ensure_all_started(:os_mon)
    pid = start_supervised!(BeamFsm.HostResources)
    assert %{cpu: cpu, total_memory: total, available_memory: available} = :sys.get_state(pid)
    assert cpu > 0
    assert total > 0
    assert available > 0
    assert available <= total
  end
end
