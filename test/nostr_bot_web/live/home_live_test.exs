defmodule NostrBotWeb.HomeLiveTest do
  use NostrBotWeb.ConnCase, async: true

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "advocacy at scale"
  end
end
