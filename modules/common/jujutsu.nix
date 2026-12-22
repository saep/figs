{
  flake.modules.homeManager.common = {
    programs = {
      jujutsu = {
        enable = true;
        settings = {
          user = {
            email = "saep@saep.rocks";
            name = "Sebastian Witte";
            ui-default-command = "log";
          };
          revset-aliases = {
            "immutable_heads()" = "trunk() | tags() | remote_bookmarks()";
          };
        };
      };
      jjui = {
        enable = true;
      };
    };
  };
}
