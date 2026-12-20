defmodule Tldr.Repo do
  @moduledoc "The Postgres database. It holds only the cache (`Tldr.Cache`)."

  use Ecto.Repo, otp_app: :tldr, adapter: Ecto.Adapters.Postgres

  @doc """
  The production connection for `url`, used by `config/runtime.exs`.

  The connection always uses TLS and checks the server certificate and its
  host name. A Hetzner host (`*.your-database.de`) is checked against the
  bundled Hetzner CA, any other host against the system CAs. An `ssl`
  parameter in `url` is removed, because Ecto lets `?ssl=false` override
  the `ssl` option.
  """
  def production_config(url) do
    uri = URI.parse(url)

    query =
      case uri.query && uri.query |> URI.decode_query() |> Map.delete("ssl") do
        empty when empty in [nil, %{}] -> nil
        params -> URI.encode_query(params)
      end

    ca =
      if String.ends_with?(uri.host || "", ".your-database.de") do
        [cacertfile: Application.app_dir(:tldr, "priv/certs/hetzner-postgresql-ca.pem")]
      else
        [cacerts: :public_key.cacerts_get()]
      end

    [
      url: URI.to_string(%{uri | query: query}),
      ssl:
        ca ++
          [
            verify: :verify_peer,
            # The Hetzner certificate is a wildcard (`*.your-database.de`),
            # which the default host name check of `:ssl` rejects.
            customize_hostname_check: [
              match_fun: :public_key.pkix_verify_hostname_match_fun(:https)
            ]
          ]
    ]
  end
end
