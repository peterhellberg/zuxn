# zuxn

A mostly complete implementation of most of the components of a complete [Uxntal](https://wiki.xxiivv.com/site/uxntal.html) and [Varvara](https://wiki.xxiivv.com/site/varvara.html) system in a library-first fashion.

`zig build` will compile three binary analogues to the reference implementations of uxnasm, uxncli and uxnemu:

  - uxn-asm: The Uxntal assembler
  - uxn-cli: Runs Uxn ROMs in a headless fashion
  - uxn-sdl: Runs Uxn ROMs with audio and video support in SDL

The tools support different arguments but are pretty basic. (see `--help` for each)

> [!Tip]
> If compiled with `-Denable_jit_assembly`, `uxn-cli` and `uxn-sdl` will accept .tal files,
> assemble them and run the result directly, much like a bytecode interpreter.

All three major components (Uxn core VM, Varvara devices and assembler) are exposed as Zig modules for embedding in other environments. The modules are named as such:

 - `uxn-core`
 - `uxn-varvara`
 - `uxn-asm`

The Varvara audio, video and input devices are independant of external systems for audio and video and can be implemented in a way that makes sense for the embedded application. Generic device intercepts for input and output can be defined in addition to or as replacement for any given device.

> [!Note]
> Until a proper API documentation is available, 
> the three produced binaries shall serve as usage examples.

## Themes

The repository includes a script for generating themes from four-color palettes:

```sh
./scripts/make-theme.sh <color1> <color2> <color3> <color4>
```

Each color is given as a 6-digit hex value (without `#`). The script writes the
resulting theme to the `.theme` file in the repository root.

For best results, use palettes with strong light/dark separation, since the
script quantizes each color and subtle mid-tones can get merged together. The
recommended structure is:

1. A pale tint (used as background)
2. A very dark accent (used as text)
3. A bright saturated accent
4. A very dark color (pure black works, but any near-black will do)

### Tested palettes

These palettes have been verified to survive quantization cleanly:

```sh
# Green
./scripts/make-theme.sh ddffee 004422 66dd88 000000

# Blue
./scripts/make-theme.sh ddeeff 001133 5599ff 000000

# Pink
./scripts/make-theme.sh ffddee 440066 ff7799 000000
```

