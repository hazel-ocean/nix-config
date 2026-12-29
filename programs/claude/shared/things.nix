{ ... }:
{
  # Ships inside Things.app (3.26+).
  programs.claude-code.mcpServers.things = {
    type = "stdio";
    command = "/Applications/Things3.app/Contents/MacOS/thingscli";
    args = [ "mcp" ];
  };
}
