defmodule BeamFsm.HostResourcesTest do
  use ExUnit.Case

  test "tracks cpu and memory info, locally yet for mac only" do
    pid = start_supervised!(BeamFsm.HostResources)
    assert %{cpu: 12} = :sys.get_state(pid)
  end
end
