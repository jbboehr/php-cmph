{
  autoreconfHook,
  autoconf,
  automake,
  libtool,
  pkg-config,
  fetchgit,
  stdenv,
  file,
}:

stdenv.mkDerivation {
  pname = "cmph";
  version = "1.0";

  # https://salsa.debian.org/debian/cmph.git
  src = fetchgit {
    url = "https://salsa.debian.org/debian/cmph.git";
    rev = "debian/2.0.2-3.1";
    hash = "sha256-pUuSHKiWnwIyq69JIg2Bmdk+sE2LUnWaoZDcbE8YHDg=";
    fetchLFS = false;
    fetchSubmodules = false;
    deepClone = false;
    leaveDotGit = false;
  };

  outputs = [
    "out"
    "bin"
    "lib"
    "dev"
  ];

  buildInputs = [ ];

  nativeBuildInputs = [
    autoreconfHook
    autoconf
    automake
    libtool
    pkg-config
    file
  ];

  configureFlags = [ ];
}
