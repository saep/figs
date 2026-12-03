# Single source of truth for the editor's plugins and external tools.
#
# Consumed both by `nvim/package.nix` (the flake package) and by the
# Home Manager module in `../nvim.nix`, so the two never drift apart.
{ pkgs }:
let
  inherit (pkgs) vimPlugins;
in
{
  plugins = with vimPlugins; [
    blink-cmp
    blink-compat
    catppuccin-nvim
    luasnip
    conform-nvim
    fzf-lua
    kulala-nvim
    leap-nvim
    lualine-nvim
    neodev-nvim
    nvim-colorizer-lua
    nvim-dap
    one-small-step-for-vimkind
    nvim-dap-ui
    nvim-lspconfig
    nvim-spider
    nvim-surround
    (nvim-treesitter.withPlugins (_: nvim-treesitter.allGrammars))
    nvim-ts-autotag
    nvim-web-devicons
    oil-nvim
    plenary-nvim
    rainbow-delimiters-nvim
    render-markdown-nvim
    rustaceanvim
    snacks-nvim
    text-case-nvim
    vim-exchange
    vim-dadbod
    vim-dadbod-ui
    vim-dadbod-completion
    vim-fugitive
    vim-repeat
    vim-sexp
    vim-sexp-mappings-for-regular-people
    vim-speeddating
    which-key-nvim
  ];

  # Things dropped onto PATH inside the editor's wrapper.
  extraPackages = with pkgs; [
    curl
    jq
    yq
    fzf
    tree-sitter

    # bash/shell
    bash-language-server

    # html/css/json
    vscode-langservers-extracted

    # typescript
    nodejs
    typescript-language-server

    # markdown
    comrak

    # rust
    evcxr
    lldb

    # nix
    nixd
    nixfmt

    # lua
    lua-language-server
    lua51Packages.jsregexp
    stylua

    # go
    gcc # tests can't be run without it
    go
    gofumpt
    gopls

    # postgresql
    pgformatter

    imagemagick

    # xml
    lemminx
    xmlstarlet
  ];
}
