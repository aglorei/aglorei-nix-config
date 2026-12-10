-- nil only reads flake inputs from /nix/store, but Nix keeps GitHub inputs in
-- its fetcher cache and copies them to the store only when a build needs them.
-- autoArchive lets nil run `nix flake archive` itself instead of prompting.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        nil_ls = {
          settings = {
            ["nil"] = {
              nix = {
                flake = {
                  autoArchive = true,
                },
              },
            },
          },
        },
      },
    },
  },
}
