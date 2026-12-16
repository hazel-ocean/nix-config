# Settings that Helix and mitos share.
pkgs: {
  languagesToml = ''
    [[language]]
    name = "sql"
    formatter = { command = "sleek", args = ["--indent-spaces=2"] }

    [language-server.nextls]
    command = "nextls"
    args = ["--stdio=true"]

    [language-server.nixd]
    command = "nixd"

    [language-server.nushell]
    command = "nu"
    args = ["--lsp"]

    [language-server.rust-analyzer.config.cargo]
    allFeatures = true

    [[language]]
    name = "nix"
    language-servers = ["nixd"]
    formatter = { command = "nixfmt" }

    [[language]]
    name = "elixir"
    indent = { tab-width = 2, unit = "  " }

    [[language]]
    name = "java"
    language-servers = ["jdtls"]

    [[language]]
    name = "nu"
    language-servers = ["nushell"]
    indent = { tab-width = 2, unit = "  " }

    ## NextLS seems to not work in VSCode or Helix for me :(
    # [[language]]
    # name = "elixir"
    # scope = "source.elixir"
    # language-servers = ["nextls"]
  '';

  extraPackages = with pkgs; [
    alejandra
    buf
    docker-compose-language-service
    gopls
    marksman
    nixd
    # nixfmt
    nixfmt-tree
    vscode-langservers-extracted
    # ruby-lsp          # commented out due to
    # solargraph        # incompatibilty with custom ruby builds
    terraform-ls
    typescript-language-server

    sleek # SQL formatter
  ];

  keys.normal = {
    "A-l" = "goto_next_buffer";
    "A-h" = "goto_previous_buffer";
    "A-backspace" = ":buffer-close";
    "A-w" = ":buffer-close";

    space = {
      "=" = ":format";
      "f" = "file_picker_in_current_directory";
      "F" = "file_picker";
    };
  };
}
