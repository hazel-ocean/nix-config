{ src }:
final: prev: {
  # nixpkgs disables ffmpeg's Vulkan support on Darwin by default.
  ffmpeg-vulkan = prev.ffmpeg_9.override { withVulkan = true; };

  # upstream: none filed; drop when nixpkgs ships a release with these.
  moonlight-qt-latest = prev.moonlight-qt.overrideAttrs (old: {
    pname = "moonlight-qt";
    version = "unstable-${src.lastModifiedDate}-${src.shortRev}";
    inherit src;
    patches = [ ]; # Xcode<14 fix already merged into master
    buildInputs =
      (builtins.filter (p: (p.pname or null) != "ffmpeg") old.buildInputs)
      ++ [
        prev.apple-sdk_15 # master needs simd_make_half* (SDK 15+)
        prev.expat # moonlight-common-c.pro asks pkg-config for expat
        # master needs av_vk_get_optional_device_extensions (lavu 60.20+),
        # which nixpkgs's ffmpeg only builds with Vulkan support enabled.
        final.ffmpeg-vulkan
      ];
  });
}
