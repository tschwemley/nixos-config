{
  lib,
  fetchFromGitHub,
  mkYaziPlugin,
  nix-update-script,
}:
mkYaziPlugin {
  pname = "f3d-preview.yazi";
  version = "0-unstable-2026-07-29";

  src = fetchFromGitHub {
    owner = "ruudjhuu";
    repo = "f3d-preview.yazi";
    rev = "33ce345816146461a41c0cdf4892d905fe683c63";
    hash = "sha256-a/8pHs6EfJz066OTgAZ2H4lKuTw9b3MD6olabtiUKpQ=";
  };

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "f3d-preview.yazi";
    homepage = "https://github.com/ruudjhuu/f3d-preview.yazi";
    license = lib.licenses.mit;
  };
}
