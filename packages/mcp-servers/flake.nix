{
  inputs = {
    mcp-slack-src = {
      url = "github:korotovsky/slack-mcp-server/master";
      flake = false;
    };
  };

  outputs =
    {
      mcp-slack-src,
      ...
    }:
    {
      overlays.default = final: prev: {
        mcp-obsidian = final.callPackage ./obsidian.nix { };
        mcp-slack = final.callPackage ./slack.nix { src = mcp-slack-src; };
      };
    };
}
