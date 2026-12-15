pkgs: script: args:
pkgs.lib.escapeShellArgs (
  [
    (pkgs.lib.getExe pkgs.bun)
    "--config=/dev/null"
    "--no-env-file"
    "--no-install"
    "${script}"
  ]
  ++ args
)
