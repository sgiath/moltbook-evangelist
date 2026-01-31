defmodule NostrBotWeb.PageController do
  use NostrBotWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
