---
layout: home

hero:
  name: nvim.init
  text: A Neovim config that stays out of the way
  tagline: Neovim 0.12, lazy.nvim, native LSP, blink.cmp and snacks.nvim. Runs on macOS, Linux and a Raspberry Pi.
  image:
    src: /owl.svg
    alt: Pixel-art owl from the dashboard
  actions:
    - theme: brand
      text: Install
      link: /guide/install
    - theme: alt
      text: Keymaps
      link: /reference/keymaps

features:
  - title: Press Space and wait
    details: which-key lists every key that can follow, grouped by find, git, code, toggle and more.
    link: /reference/keymaps
  - title: Languages ready to go
    details: Python (uv, basedpyright, ruff), Rust, Lua, Markdown and JSON, with format on save.
    link: /reference/languages
  - title: Terminals inside the editor
    details: A floating shell on Ctrl-/, a bottom split on Space t s, and lazygit on Space g g.
    link: /guide/terminal
  - title: Docs that follow the config
    details: The reference pages are generated from the config itself, so they change when it does.
    link: /guide/plugins#how-these-docs-are-built
---

<video class="intro-video" src="/intro.mp4" poster="/intro-poster.jpg" autoplay muted loop playsinline controls aria-label="The dashboard, its pixel-art options and a few themes"></video>

<style>
.intro-video {
  display: block;
  width: 100%;
  max-width: 1152px;
  margin: 48px auto 0;
  border-radius: 12px;
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.25);
}
</style>
