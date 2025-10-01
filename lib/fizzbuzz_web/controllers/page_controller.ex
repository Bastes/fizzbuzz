defmodule FizzbuzzWeb.PageController do
  use FizzbuzzWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
