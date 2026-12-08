# Shared by every machine where I am the user; not part of the portable profile
{
  programs.git.settings = {
    user = {
      name = "aglorei";
      email = "10876966+aglorei@users.noreply.github.com";
      signingKey = "E9D93DFD65E441AC3F30E71F7C210B28ED8839A2";
    };
    commit.gpgSign = true;
  };
}
