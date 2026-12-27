Zynaps disassembly
==================

A disassembly of the [Spectrum](https://en.wikipedia.org/wiki/ZX_Spectrum)
version of [Zynaps](https://en.wikipedia.org/wiki/Zynaps), created
using [SkoolKit](https://skoolkit.ca).

Decide which number base you prefer and then click the corresponding link below
to browse the latest release:

* [Zynaps disassembly](https://pobtastic.github.io/zynaps/) (hexadecimal; mirror [here](https://skoolkit.arcadegeek.co.uk/zynaps/))
* [Zynaps disassembly](https://pobtastic.github.io/zynaps/dec/) (decimal; mirror [here](https://skoolkit.arcadegeek.co.uk/zynaps/dec/))

To build the current development version of the disassembly, first obtain
[SkoolKit](https://github.com/skoolkid/skoolkit). Then:

    $ skool2html.py -H sources/zyn.skool

This builds the hexadecimal version. For decimal, use `-D` instead of `-H`.

To build an assembly language source file that can be fed to an assembler:

    $ skool2asm.py -H sources/zyn.skool > zyn.asm

Disclaimer
----------

You will need to own the original game in order to disassemble the game code.

1987 [Hewson Consultants Ltd](https://en.wikipedia.org/wiki/Hewson_Consultants)
