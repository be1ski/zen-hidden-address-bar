# Hidden Address Bar

Hide the sidebar address bar in [Zen Browser](https://zen-browser.app/)’s **Single toolbar** layout

<img src="image.png" width="300" alt="Zen sidebar with the mod off and on. The address bar disappears and the navigation buttons stay in place.">

## Install

Copy the **Root Directory** from `about:profiles`, then quit Zen.

```sh
git clone https://github.com/be1ski/zen-hidden-address-bar.git
./zen-hidden-address-bar/install.sh "/path/to/your/Zen/profile"
```

Enable **Hidden Address Bar** in **Settings → Zen Mods**.

Keep the clone in a folder Zen can read. If you move it, quit Zen and rerun the installer from its new location.

<details>
<summary>Installer requirements and CSS-only setup</summary>

The installer uses Bash, `jq` and either `lockf` (macOS) or `flock --fcntl` (Linux).

For CSS only, save [chrome.css](chrome.css) as `chrome/userChrome.css` in your profile. Create the folder if needed. If you already have a stylesheet, save the file beside it as `sidebar-address-bar.css` and add `@import url("sidebar-address-bar.css");` above your existing rules.

In `about:config`, set `toolkit.legacyUserProfileCustomizations.stylesheets` to `true` and restart Zen. To enable hover, also set `mod.sidebar-address-bar.show-on-hover` to `true`.

</details>
