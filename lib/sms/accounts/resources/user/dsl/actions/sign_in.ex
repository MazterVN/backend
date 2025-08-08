defmodule AccountApp.Resources.User.Dsl.Actions.SignIn do
  defmodule Changes.WithToken do
    alias Ash.Changeset
    use Ash.Resource.Change
    @placeholder_image Application.compile_env(:sms, :placeholder_image)
    @impl true
    def change(changeset, _opts, _context) do
      access_token = Changeset.get_argument(changeset, :access_token)

      Sms.Supabase.Token.verify_and_validate(access_token)
      |> case do
        {:ok, %{"user_metadata" => %{"sub" => _}} = result} ->
          user_info = to_user_info(result)
          full_name = user_info["full_name"]
          picture = user_info["picture"]

          Changeset.change_attributes(changeset, user_info)
          # Prevent overwriting existing values by using atomic_update *only* for `upsert?(true)`
          |> Changeset.atomic_update(%{
            full_name: expr(if is_nil(full_name), do: ^full_name, else: full_name),
            picture: expr(if is_nil(picture), do: ^picture, else: picture)
          })

        {:error, error} ->
          message = Keyword.get(error, :message)
          Changeset.add_error(changeset, message)

        _ ->
          Changeset.add_error(changeset, "Unknown error")
      end
    end

    defp to_user_info(info) do
      provider = info["app_metadata"]["provider"] || "jwt"
      user_metadata = info["user_metadata"] || %{}
      full_name = user_metadata["full_name"] || "Unknown"
      email_or_phone = user_metadata["email"] || info["phone"] || "Unknown"

      picture = user_metadata["picture"] || @placeholder_image

      %{
        "id" => user_metadata["sub"],
        "provider" => provider,
        "email_or_phone" => email_or_phone,
        "full_name" => full_name,
        "picture" => picture
      }
    end
  end
end
