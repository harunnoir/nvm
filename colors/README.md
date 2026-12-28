# colors/ — your own colorscheme

Every `colors/<name>.lua` becomes `:colorscheme <name>` and shows up in the picker.

Example in this folder: `paper.lua`, a small light theme with warm colors.

Try it: `:colorscheme paper`. Switch back with `:colorscheme limei` (the default);
other configured themes are `grvmt`, `gruvbox-material`, and `farout`.

To make your own, copy `paper.lua`, change the name and the palette table `c`, and
adjust the groups. `:Inspect` on any text shows which group to change.
