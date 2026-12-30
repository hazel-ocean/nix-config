# Obsidian MCP server. Inert until a host sets `local.claude.obsidianVault`.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  vault = config.local.claude.obsidianVault;
in
lib.mkIf (vault != null) {
  home.packages = [ pkgs.mcp-obsidian ];

  # Skills scan the vault on disk; the MCP server has no mtime or backlink query.
  home.sessionVariables.OBSIDIAN_VAULT = vault;

  programs.claude-code.mcpServers.obsidian = {
    type = "stdio";
    command = "${pkgs.mcp-obsidian}/bin/mcp-obsidian";
    args = [ vault ];
  };
}
