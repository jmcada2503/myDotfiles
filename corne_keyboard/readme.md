# Configure Corne Keyboard

> These are the configuration files to flash the corne keyboard.
>
> The compilation and flash of the keyboard can be made using the [**qmk**](https://docs.qmk.fm/newbs_building_firmware) tool.
>
> ## QMK setup
>
>> The keyboard is a `crkbd/rev1` (Pro Micro). To install everything needed (macOS + Homebrew):
>>
>> ```sh
>> ./install_dependencies.sh
>> ```
>>
>> It installs the qmk CLI, `avr-gcc`, `avrdude` and their libraries, clones `~/qmk_firmware` if missing, symlinks `keymap.c`, `config.h` and `rules.mk` into `~/qmk_firmware/keyboards/crkbd/keymaps/default/` (same links as `scripts/create_symlinks/macos.sh`), sets the qmk defaults and runs `qmk doctor`. It trusts the `qmk/qmk` and `osx-cross/avr` Homebrew taps, which newer Homebrew requires.
>>
>> Then:
>>
>> ```sh
>> qmk compile
>> qmk flash   # press reset when asked; flash each half separately
>> ```
>
> ## Keyboard layout
>
>> This configuration is made to operate with an ISO keyboard on macos.
>>
>> There's a strange configuration with the key codes 0x0035 and 0x0064, they look like they're inverted but they work just fine.
>>
>> Here's the keyboard layout that it's designed for:
>>
>> ![Spanish MacOS Keyboard Layout](./keyboard_layout.png)
