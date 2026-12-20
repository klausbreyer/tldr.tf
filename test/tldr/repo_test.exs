defmodule Tldr.RepoTest do
  use ExUnit.Case, async: true

  test "production talks to Hetzner over verified TLS, even when the URL says ssl=false" do
    config = Tldr.Repo.production_config("ecto://u:p@mvgw.your-database.de/tldrtf?ssl=false")

    assert config[:url] == "ecto://u:p@mvgw.your-database.de/tldrtf"
    ssl = config[:ssl]
    assert ssl[:verify] == :verify_peer
    assert ssl[:cacertfile] == Application.app_dir(:tldr, "priv/certs/hetzner-postgresql-ca.pem")
    assert File.exists?(ssl[:cacertfile])
    assert is_function(ssl[:customize_hostname_check][:match_fun], 2)
  end
end
