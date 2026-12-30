# Patches for upstream bugs. Every workaround in this repo carries an
# `# upstream:` tag naming the issue, or the condition that makes it safe to
# delete. `rg '# upstream:'` lists them all.
final: prev:
let
  inherit (prev) lib stdenv;
in
lib.optionalAttrs stdenv.hostPlatform.isDarwin {
  # upstream: none filed; trycmd looks for the binary outside the target dir.
  tokio-console = prev.tokio-console.overrideAttrs (old: {
    checkFlags = (old.checkFlags or [ ]) ++ [ "--skip=cli_tests" ];
  });

  # upstream: none filed; clang 23 rejects the vendored cairo in cairo-sys-rs.
  wezterm = prev.wezterm.overrideAttrs (old: {
    env = (old.env or { }) // {
      NIX_CFLAGS_COMPILE = toString [
        (old.env.NIX_CFLAGS_COMPILE or "")
        "-Wno-error=incompatible-pointer-types"
      ];
    };
  });

  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (_pyfinal: pyprev: {
      # upstream: https://github.com/NixOS/nixpkgs/issues/320196
      # Darwin links the dylib by its @rpath install name without adding one.
      curl-cffi = pyprev.curl-cffi.overrideAttrs (old: {
        postFixup = (old.postFixup or "") + ''
          install_name_tool -add_rpath ${lib.getLib final.curl-impersonate}/lib \
            $out/${pyprev.python.sitePackages}/curl_cffi/_wrapper.abi3.so
        '';
        # upstream: none filed; libcurl sends an unaligned WS frame (curl 43).
        # nixpkgs already disables the sync sibling, but not this one.
        disabledTests = (old.disabledTests or [ ]) ++ [ "test_large_message_echo" ];
      });
    })
  ];
}
// lib.optionalAttrs stdenv.hostPlatform.isLinux {
  # upstream: https://github.com/feschber/lan-mouse/pull/515
  # Rebased onto main. Without it, Plasma asks for input capture at every login.
  lan-mouse = prev.lan-mouse.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./lan-mouse-persist-capture.patch ];
  });
}
