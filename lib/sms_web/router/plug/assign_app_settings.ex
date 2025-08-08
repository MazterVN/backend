defmodule SmsWeb.Router.Plug.AssignAppSettings do
  alias Sms.Util
  alias Plug.Conn
  @behaviour Plug
  def init(opts), do: opts

  def call(conn, _opts) do
    lang = List.first(Conn.get_req_header(conn, "x-language"))
    tz = List.first(Conn.get_req_header(conn, "x-timezone"))

    cookies =
      if lang && tz do
        %{"_lang" => lang, "_tz" => tz}
      else
        conn.cookies |> Map.take(["_tz", "_lang"])
      end

    context = %{
      language: Util.to_atom!(cookies["_lang"] || "km"),
      tz: URI.decode(cookies["_tz"] || "Asia/Phnom_Penh")
    }

    Gettext.put_locale(Util.to_string!(context.language))

    Util.set_plug_context(conn, context)
  end
end
