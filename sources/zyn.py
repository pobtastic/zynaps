# Copyright 2027 Paul Maddern (paul@arcadegeek.co.uk)
"""HtmlWriter for Zynaps.

This draws the landscapes, and the blocks they're made of, from the game's own
data, in the same way as the routine at $8D7A.
"""

from skoolkit.graphics import Frame, Udg
from skoolkit.skoolhtml import HtmlWriter

LAYOUTS = 0x72E1
PIECES = 0x749A
BLOCKS = 0x7783
COLOURS = 0x72A9
LEVELS = 0x6B2D
TILES = 0xBC00

ROWS = 18
PIECE_WIDTH = 16

UPSIDE_DOWN = 1
MIRRORED = 2


class ZynapsHtmlWriter(HtmlWriter):
    def landscape(self, cwd, level, columns, fname):
        """Draw the landscape for a level, for use with the #CALL macro.

        :param level: The level number.
        :param columns: The number of columns to draw.
        :param fname: The name of the image file.
        """
        self._cells = {}
        self._column = 0
        self._options = 0
        self._colours = COLOURS
        self._draw_layout(self.snapshot[LEVELS + 8 * level + 6])

        udgs = [[self._get_udg(row, column) for column in range(columns)]
                for row in range(ROWS)]
        return self.handle_image(Frame(udgs), fname, cwd,
                                 'Level {} landscape'.format(level))

    def block(self, cwd, number, colours, fname):
        """Draw one of the landscape blocks, for use with the #CALL macro.

        :param number: The block number.
        :param colours: The number of the set of colours to use.
        :param fname: The name of the image file.
        """
        self._cells = {}
        self._column = 0
        self._colours = COLOURS + 8 * colours
        self._draw_block(number, 0, 0, 0)

        rows = max(row for row, column in self._cells) + 1
        columns = max(column for row, column in self._cells) + 1
        udgs = [[self._get_udg(row, column) for column in range(columns)]
                for row in range(rows)]
        return self.handle_image(Frame(udgs, 4), fname, cwd,
                                 'Block {}'.format(number))

    def _word(self, address):
        return self.snapshot[address] + 256 * self.snapshot[address + 1]

    def _draw_layout(self, number):
        address = self._word(LAYOUTS + 2 * number)
        while True:
            value = self.snapshot[address]
            address += 1
            if value == 0xFF:
                return
            if value < 0x80:
                self._draw_piece(value)
                self._column += PIECE_WIDTH
            elif value == 0x80:
                options = self._options
                self._draw_layout(self.snapshot[address])
                self._options = options
                address += 1
            elif value & 0x20:
                self._options = (value & 0x0F) * 16
            else:
                self._colours = COLOURS + 8 * (value & 0x07)

    def _draw_piece(self, number):
        address = self._word(PIECES + 2 * number)
        while True:
            value, options = self.snapshot[address:address + 2]
            if value == 0xFF:
                return
            if value & 0x80:
                if value * 2 & self._options:
                    self._draw_piece(options)
                address += 2
            else:
                if options & self._options:
                    self._draw_block(self.snapshot[address + 2], value & 31,
                                     options & 15, value >> 5)
                address += 3

    def _draw_block(self, number, row, column, flags):
        address = self._word(BLOCKS + 2 * number)
        height = self.snapshot[address]
        address += 1
        rows = range(row, row + height)
        if flags & UPSIDE_DOWN:
            rows = reversed(rows)
        for y in rows:
            if y >= ROWS and not flags & UPSIDE_DOWN:
                return
            colour, tiles = self.snapshot[address:address + 2]
            address += 2
            if colour & 1:
                colour = self.snapshot[self._colours + (colour >> 1 & 7)]
            for i in range(8):
                if tiles & 0x80 >> i:
                    x = self._column + column
                    x += 7 - i if flags & MIRRORED else i
                    self._cells[(y, x)] = (self.snapshot[address],
                                           colour | flags)
                    address += 1

    def _get_udg(self, row, column):
        if (row, column) not in self._cells:
            return Udg(0, [0] * 8)
        tile, colour = self._cells[(row, column)]
        start = TILES + tile
        udg = Udg(colour & 0x40 | colour >> 3 & 7,
                  self.snapshot[start:start + 0x800:0x100])
        if colour & MIRRORED:
            udg.flip(1)
        if colour & UPSIDE_DOWN:
            udg.flip(2)
        return udg
