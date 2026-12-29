# Quacken ZMK Module

A Zephyr module to build your own ZMK firmware for the Quacken:

- common options can be safely defined in `keymaps/settings.h`
- keymap layers can be customized in `keymaps/quacken.keymap`


## Releases

The default configuration implements the [Selenium] keymap:

![Selenium keymap](selenium.png)

Pre-built binaries are proposed in the [releases].
Each zip archive is specific to a host keyboard layout,
and contains 8 `.uf2` files to accommodate:
- the 4 hold-tap flavors: [EZ], [TT], [HRM], [2TK]
- the 2 variants: standard or [Vim variant]

Download the archive for your host layout, [flash it](#flash), you’re done.

[releases]:    https://github.com/Nuclear-Squid/zmk-keyboard-quacken/releases
[Selenium]:    https://github.com/OneDeadKey/selenium
[Vim variant]: https://onedeadkey.github.io/selenium/#vim-variant
[EZ]:          https://onedeadkey.github.io/selenium/#flavor-ez
[TT]:          https://onedeadkey.github.io/selenium/#flavor-tt
[HRM]:         https://onedeadkey.github.io/selenium/#flavor-hrm
[2TK]:         https://onedeadkey.github.io/selenium/#flavor-2tk


## Configuration

### `keymaps/settings.h`

This is where [Selenium] options can be safely selected.
This file should be self-explanatory, but here are the main options:

- `HT_*` selects the hold-tap flavor: [EZ], [TT], [HRM] (default), [2TK].

- `KB_LAYOUT_*` must match the layout used on the host computer.<br>
  If unset, QWERTY is assumed, which **will** result in unexpected symbols or shortcuts
  if a different keyboard layout is used.

- `KB_EMULATION_*` (experimental) activates a layout emulation (none by default).

- `VIM_NAVIGATION` enables the [Vim variant](https://onedeadkey.github.io/selenium/#vim-variant).

### `keymaps/selenium.keymap`

This is where all Selenium layers are defined and can be customized.

See the [customizing ZMK](https://zmk.dev/docs/customization) documentation.


## Build With GitHub Actions (GHA)

This is the recommended method for most users.

### In a Nutshell

- [create a GitHub account](https://github.com/signup) if you don’t already have one
- fork this repository
- modify `keymaps/settings.h` to set your options
- tweak `keymaps/quacken.keymap` if needed (see the [customizing ZMK](https://zmk.dev/docs/customization) documentation)
- save, commit, push

Your firmware will now be built automatically by GitHub’s CI:

- check the `Actions` tab
- wait for the latest action task to complete
- click on this task
- download the `zmk_quacken_{flex,zero}.uf2` artifact matching your keyboard model
- [flash](#flash)

### Using github.com

TODO

### Using GitHub-Desktop

TODO

### Using `zmk-cli`

See <https://zmk.dev/docs/user-setup>.


## Build Locally

Advanced users and developers may prefer to build their firmware locally,
especially for debugging purposes.

### Setup

We need [the Zephyr toolchain][toolchain] and a west workspace with ZMK,
Zephyr and Ækeynox at the versions set in `config/west.yml`.
This requires about 6GB of disk space: 1.5GB for the Zephyr SDK,
4.5GB for ZMK/Zephyr and their dependencies.

First [install all host Zephyr dependencies][dependencies]
— for Ubuntu it’d be:

```bash
sudo apt install --no-install-recommends \
  git cmake ninja-build gperf ccache dfu-util device-tree-compiler wget \
  python3-dev python3-pip python3-setuptools python3-tk python3-wheel \
  xz-utils file make gcc gcc-multilib g++-multilib libsdl2-dev libmagic1
```

[toolchain]: https://zmk.dev/docs/development/local-toolchain/setup/native
[dependencies]: https://docs.zephyrproject.org/latest/develop/getting_started/index.html#install-dependencies

Make sure [uv](https://docs.astral.sh/uv/) is installed,
then install everything else with this command (it takes a while):

```bash
./scripts/workspace.sh
```

This installs the ARM compiler of the Zephyr SDK, the one the Quacken keyboards need.
To reuse the SDK for other keyboards, set `SDK_TOOLCHAINS` to the compilers you want,
or to `all` (about 10GB):

```bash
SDK_TOOLCHAINS="arm-zephyr-eabi riscv64-zephyr-elf" ./scripts/workspace.sh
```

See [`scripts/workspace.sh`](scripts/workspace.sh) for the details.

### Build

Once the ZMK/Zephyr toolchain is set, the Quacken firmware is built as follows:

```bash
./build {flex,zero} [optional_C++_flags]
```

- `flex` or `zero` relates to the Quacken variant in use
- `optional_C++_flags` enables the Ækeynox options defined in `include/aekeynox/settings.h`

Examples:

```bash
# build the default Quacken Zero firmware
./build zero

# build the default Quacken Flex firmware
./build flex

# build a Quacken Flex firmware with thumb-taps instead of homerow-mods
./build flex -DHT_THUMB_TAPS
```

The firmware (`zmk_quacken_{flex,zero}.uf2`) can be found in the current directory and is ready to be [flashed](#flash).

### Debug

To enable USB logging, uncomment the `USB_LOGGING` line in the `build` script:
after flashing, you can track the USB logs for every keypress on a serial monitor (e.g. `/dev/ttyACM0` on Linux).

You may also comment out the `PRISTINE` line in the `build` script to enable incremental builds.

Note: local builds use the versions set in `config/west.yml`, like GitHub Actions:
each build updates the `workspace` folder accordingly.


## Flash

To flash <img src="flash.svg"> your keyboard with a `.uf2` file:
1. hold the bootloader button while plugging the keyboard;
2. your keyboard now appears as a removable storage device: `RPI-UF2`;
3. drag the `.uf2` file onto the `RPI-UF2` drive;
4. the keyboard restarts, the `RPI-UF2` drive is unmounted, done.

More info: <https://zmk.dev/docs/user-setup#flash-uf2-files>.


## Development

### Publishing a release

**Actions → Release → Run workflow**, with:

- `aekeynox_ref`: the Ækeynox version to embed — a tag for a stable or beta release, `main` or a commit for a pre-release;
- `version`: the Quacken tag to create, `vX.Y.Z` or `vX.Y.Z-beta.N`;
- `targets`: the boards to build, `["flex"]` by default, `["flex","zero"]` for both.

The workflow tags a release commit pinning that Ækeynox version, builds every variant and publishes the GitHub Release with `manifest.lock.yml`. On a transient failure (network, runner), once the run is over: **Re-run jobs → Re-run failed jobs**.

The full release process is described in Ækeynox’s [`RELEASING.md`](https://github.com/OneDeadKey/zmk-config-aekeynox/blob/main/RELEASING.md).
