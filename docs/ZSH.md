# Zsh configuration

## Startup layout

The zshenv file is linked to ~/.zshenv. It defines XDG paths, sets ZDOTDIR=$XDG_CONFIG_HOME/zsh, and discovers the dotfiles checkout. Interactive startup then reads:

1. .zshrc — PATH, history, options, Oh My Zsh and plugin initialization, module loading, Starship, and optional tmux startup.
2. aliases.zsh and completion.zsh — aliases, interactive helpers, completion matching, and cache styles.
3. command-state.zsh — records the last completed command, its status, working directory, and expanded form.
4. failure-classifier.zsh and failure-messages.zsh — conservatively classify failures and render one notice per failed command.
5. command-suggestions.zsh and diagnostics.zsh — offer safe typo candidates and provide why / why --verbose without rerunning the previous command.
6. handlers.zsh — reports each failed command once and runs a typo correction only after explicit confirmation.
7. prompt.zsh — Starship initialization (or a simple fallback prompt when Starship is unavailable).
8. failure-animation.zsh — registers after Starship, reserves the first prompt emoji synchronously, animates it through a persistent no-repeat pool, and renders the single failure-gradient banner above the input.

The framework, plugins, history and completion caches stay outside the Git checkout.

## Runtime framework and plugins

The installer manages these upstream checkouts under XDG_DATA_HOME:

| Component | Runtime path | Purpose |
|---|---|---|
| Oh My Zsh | oh-my-zsh/ | Plugin loader and built-in plugins |
| git | oh-my-zsh/plugins/git/ | Git aliases and completions |
| z | oh-my-zsh/plugins/z/ | Directory-jump history |
| zsh-autosuggestions | oh-my-zsh/plugins/zsh-autosuggestions/ | Fish-like command suggestions |
| fzf-tab | zsh/custom/plugins/fzf-tab/ | Fuzzy completion menus |
| fast-syntax-highlighting | zsh/custom/plugins/fast-syntax-highlighting/ | Syntax highlighting while typing |
| zsh-completions | zsh/custom/plugins/zsh-completions/ | Additional completion definitions |

git, z, and zsh-autosuggestions are shipped within the Oh My Zsh repository. The other three repositories are cloned separately into its custom plugin area.

## Loading order

The order in .zshrc is intentional:

- zsh-completions/src is prepended to fpath before Oh My Zsh initializes completion.
- Oh My Zsh runs compinit and loads git and z.
- fzf-tab is loaded before ZLE widget wrappers.
- zsh-autosuggestions is enabled when present.
- fast-syntax-highlighting is loaded last so it can wrap widgets installed by earlier plugins.

The disabled zsh-manydots-magic experiment is not part of the active setup.

## Failure messages

Ordinary failed commands use one stable message:

\`✖ Command "<command>" failed.\`

An optional diagnostic detail is displayed on the next line. The failure category remains available to diagnostics but does not change the ordinary wording. In automatic mode, two independent rarity tiers can replace that ordinary message: **Legendary** (1% by default) and **Mythic** (0.1% by default). Each tier has one fixed placeholder message. Mythic is checked first; if configured probabilities overlap, it keeps priority and the Legendary range is reduced so the combined probability never exceeds 100%. These rarity rolls are independent of the failure category and the shared prompt-emoji reservation pool.

On an interactive colour-capable terminal, the message is animated with a moving 24-bit gradient that loops continuously while the banner remains on the editable prompt. Legendary uses a metallic-gold sweep; Mythic uses a charcoal-to-silver sweep. The banner occupies its own prompt row above the normal prompt. Each colour sequence is wrapped in Zsh's prompt-aware \`%{...%}\` markers, so ZLE treats it as zero-width instead of printing escape notation or shifting the input cursor. The background worker only sends phase numbers through a private pipe; ZLE alone redraws the prompt and the worker never reads keyboard input.

Typing remains fully responsive while the gradient runs. Submitting a command stops the worker and removes the banner from the next live prompt, while the already-submitted copy remains in scrollback. This prevents frames from accumulating while a foreground command owns the terminal. The animation also stops when the banner is explicitly cleared (for example, with Ctrl+L). The same plain message is used when animation is unavailable, when \`DOTS_FAILURE_ANIMATION=0\`, or when \`NO_COLOR\` is set.

\`DOTS_FAILURE_MESSAGE_CHANCE=0\` suppresses the notice. \`DOTS_FAILURE_GRADIENT_INTERVAL\` controls the delay between failure-gradient frames. \`DOTS_FAILURE_ANIMATION_INTERVAL\` controls the delay between prompt-emoji frames.

Each interactive shell first reserves exactly one final prompt emoji synchronously while loading `failure-animation.zsh`, before the first prompt expansion. This reservation is the only operation that consumes the persisted, lock-protected shuffled bag under `${XDG_STATE_HOME:-~/.local/state}/dots/failure-animation/all.state`. Every prompt style now draws from one shared 16-emoji pool: 👀 😳 ✨ 💀 😂 🤡 🪿 🔥 💔 🫠 😭 🥰 🥺 😏 ❤️ 🐽. Only the broken-heart and ordinary red-heart emojis remain; all other heart variants have been removed. Normal, Sarcastic, Dramatic, Anime, Ecchi, and Rainbow all consume the same no-repeat cycle. The animation runs independently from this full pool, including emojis already reserved by other shells; temporary frames do not change the persistent bag. The last animation frame is always forced to the shell's previously reserved final emoji. Thus terminals may animate through overlapping emoji sequences but settle on distinct final emojis until the shared pool is exhausted. The default animation has 12 frames, including the reserved final frame. Infinite mode repeats the transient animation and returns to the same reserved final emoji at the end of each cycle.

## Environment variables

| Variable | Default | Meaning |
|---|---:|---|
| \`DOTS_FAILURE_MESSAGE_CHANCE\` | \`100\` | Percentage chance (0–100) that a failure notice is shown. |
| \`DOTS_FAILURE_STYLE\` | \`auto\` | Select \`auto\` (rarity rolls), \`normal\` (disable rare rolls), \`legendary\`, or \`mythic\` (force a preview). Unknown legacy styles fall back to Normal. |
| \`DOTS_FAILURE_LEGENDARY_CHANCE\` | \`100\` | Legendary chance in basis points: 100 = 1%. Applies only when style is \`auto\`. |
| \`DOTS_FAILURE_MYTHIC_CHANCE\` | \`10\` | Mythic chance in basis points: 10 = 0.1%. Rolled before Legendary; applies only when style is \`auto\`. |
| \`DOTS_FAILURE_GRADIENT_INTERVAL\` | \`0.08\` | Delay between failure-gradient frames in seconds (valid range: 0.01–1.00). |
| \`DOTS_FAILURE_ANIMATION_INTERVAL\` | \`0.08\` | Delay between prompt-emoji frames in seconds (valid range: 0.01–2.00). |
| \`DOTS_FAILURE_ANIMATION_INFINITE\` | \`0\` | Set to \`1\`, \`true\`, \`yes\`, or \`on\` to loop ordinary emoji animations while the prompt is idle. Takes precedence over the older aliases below. |
| \`DOTS_FAILURE_EMOJI_ANIMATION_INFINITE\` | \`0\` | Compatibility alias for the earlier main-branch name; used only when the newer Infinite variable is unset. |
| \`DOTS_FAILURE_ANIMATION_CONTINUOUS\` | \`0\` | Older compatibility alias for Infinite mode; used only when both newer names are unset. |
| \`DOTS_FAILURE_ANIMATION_PROMPT_MARKER\` | \`❯\` | Prompt character immediately after the ordinary animated emoji. |
| \`DOTS_FAILURE_ANIMATION\` | \`1\` | Set to \`0\` to disable animation while keeping the plain failure notice. |
| \`NO_COLOR\` | unset | Disables ANSI colours and animated gradient output. |

## DeepCool AK620 Digital display

The workstation's Home Manager configuration exposes the DeepCool Digital display daemon as the `deepcool-digital-linux.service` systemd **user** unit. The Zsh helper controls that unit without `sudo`:

~~~sh
temp on       # start live temperature updates
temp off      # stop the display daemon
temp status   # inspect the user service
temp restart  # restart the daemon
~~~

`temp off` stops the updater. Depending on the controller's shutdown behaviour, the LCD may retain its last reading rather than clearing to black.

## Command-not-found suggestions

The command-name candidate cache is built once and reused. It is invalidated when PATH changes or the number of registered shell functions changes. This avoids re-enumerating PATH and Zsh's large function table for every typo.

On NixOS, nix/packages.nix installs the dependency-free Rust dots-suggest helper automatically. The helper reads the cached candidate names from stdin, applies the existing one-edit / two-edit threshold and adjacent-transposition-aware optimal-string-alignment distance, then returns at most five candidates sorted by distance and name. The shell starts one small helper process per unknown command rather than running a Zsh function and dynamic-array edit-distance calculation for every candidate.

On other systems, the same cached candidate set is ranked by a pure-Zsh fallback. The Rust helper can also be built manually with:

~~~
cargo build --release --manifest-path rust/dots-suggest/Cargo.toml
~~~

The optional fzf process is started only after candidates have been prepared and the user is choosing one. A suggested command is never executed without a separate explicit confirmation.

## Installing or repairing

~~~
dots install --no-packages
dots health
~~~

This works even if the zsh executable is not currently installed or is absent from PATH. Git and GitHub connectivity are required. A failed required clone is reported as an error; the installer does not print a successful completion status in that case.

If the framework is missing when a shell starts, .zshrc uses native compinit as a fallback and prints the exact runtime path plus the repair command. It does not try to download code every time a shell opens.

## Updating

Automatic Oh My Zsh updates are disabled at shell startup to keep terminal startup deterministic. Update each runtime checkout explicitly:

~~~
git -C "$XDG_DATA_HOME/oh-my-zsh" pull --ff-only
git -C "$XDG_DATA_HOME/zsh/custom/plugins/fzf-tab" pull --ff-only
git -C "$XDG_DATA_HOME/zsh/custom/plugins/fast-syntax-highlighting" pull --ff-only
git -C "$XDG_DATA_HOME/zsh/custom/plugins/zsh-completions" pull --ff-only
~~~

zsh-autosuggestions is updated with the Oh My Zsh checkout because it is included there.

## Local customization

Do not modify runtime-managed upstream directories to customize the prompt or aliases. Put local configuration in ~/.config/zsh/zprofile.local or use the repository's personal override mechanism:

~~~
~/.config/dots/overrides/zsh/aliases.zsh
~~~

Keep private credentials and machine-specific values out of tracked files.
