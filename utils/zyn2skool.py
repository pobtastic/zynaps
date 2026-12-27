#!/usr/bin/env python3
# Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
import sys
import os
import argparse
import textwrap
from collections import OrderedDict
from math import log2

try:
    from skoolkit.snapshot import get_snapshot
    from skoolkit import tap2sna
except ImportError:
    SKOOLKIT_HOME = os.environ.get('SKOOLKIT_HOME')
    if not SKOOLKIT_HOME:
        sys.stderr.write('SKOOLKIT_HOME is not set; aborting\n')
        sys.exit(1)
    if not os.path.isdir(SKOOLKIT_HOME):
        sys.stderr.write('SKOOLKIT_HOME={}; directory not found\n'.format(SKOOLKIT_HOME))
        sys.exit(1)
    sys.path.insert(0, SKOOLKIT_HOME)
    from skoolkit.snapshot import get_snapshot
    from skoolkit import tap2sna

ZYNAPS_HOME = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BUILD_DIR = '{}/sources'.format(ZYNAPS_HOME)
ZYNAPS_Z80 = '{}/Zynaps.z80'.format(ZYNAPS_HOME)

PATTERN_OFFSETS, PATTERNS, PATTERNS_END = 0x6800, 0x681C, 0x6926
WAVE_OFFSETS, WAVES, WAVE_COUNT = 0x6926, 0x6943, 0x1D
ENEMIES, ENEMY_COUNT = 0x6A65, 0x16
FIRE_TYPES = 0x6B15
LEVELS, LEVEL_COUNT = 0x6B2D, 0x0C
COLOURS = 0x72A9
LAYOUT_POINTERS, LAYOUTS, LAYOUTS_END = 0x72E1, 0x732F, 0x749A
PIECE_POINTERS, PIECES, PIECES_END = 0x749A, 0x7514, 0x7783
BLOCK_POINTERS, BLOCKS, BLOCKS_END = 0x7783, 0x7821, 0x7E5A
SOUNDS = 0x7E5A
OBJECT_ROUTINES = 0x80FA
POINTS = 0x8231
PITCHES = 0xFF01
MUSIC = 0xFF2A

UPSIDE_DOWN = 0x01
MIRRORED = 0x02

# The time taken by each pass of the loop which plays the music.
MUSIC_PASS = 81

DIRECTIONS = (
    'right', 'right and slightly down', 'down and right', 'down and slightly right',
    'down', 'down and slightly left', 'down and left', 'left and slightly down',
    'left', 'left and slightly up', 'up and left', 'up and slightly left',
    'up', 'up and slightly right', 'up and right', 'right and slightly up'
)

# These are chosen by the value of movement command 0x07.
MORE_COMMANDS = {
    0x00: 'Stay with the landscape',
    0x01: 'Stop',
    0x02: 'Move in a random direction',
    0x04: 'Weave up and down',
    0x05: 'Aim at the ship',
    0x06: 'Move left',
    0x07: 'Move',
    0x08: 'Chase the target',
    0x09: 'Circle around the middle',
    0x0A: 'Land on the landscape',
    0x0B: 'Change the speed at random',
    0x0C: 'Bounce off the landscape and the edges',
    0x0D: 'Wait to launch',
    0x0E: 'Fly until it hits something',
    0x0F: 'Wait'
}
REPEAT = 0x03

# These finish by themselves, so they don't need a time limit.
FINISHES = (0x0A, 0x0D)

# The labels for the phrases of the title music.
PHRASES = ('', 'SecondPhrase', 'ThirdPhrase', 'FourthPhrase')

SOUND_EFFECTS = (
    ('an enemy fires', 'enemy-shot', 'EnemyShot'),
    ('the laser fires', 'laser', 'Laser'),
    ('a bomb bounces', 'bomb-bounce', 'BombBounce'),
    ('a power-up appears', 'power-up-appears', 'PowerUpAppears'),
    ('the power-up selection changes', 'select-power-up', 'SelectPowerUp'),
    ('the player gets a power-up', 'get-power-up', 'GetPowerUp')
)

NOTES = ('C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B')


def wrap(text):
    # Continue any line which is too long with a dot and a space.
    return '\n. '.join(textwrap.wrap(text, 78, break_long_words=False, break_on_hyphens=False))


def join(items):
    # A comma straight after a number needs the number to be in brackets.
    items = list(items)
    if len(items) == 1:
        return items[0]
    return '{} and {}'.format(', '.join(items[:-1]), items[-1])


def numbers(values):
    values = sorted(values)
    if len(values) > 2 and values[-1] - values[0] == len(values) - 1:
        return f'#N${values[0]:02X} to #N${values[-1]:02X}'
    return join([f'#N(${v:02X})' for v in values[:-2]] + [f'#N${v:02X}' for v in values[-2:]])


def named(name, values):
    return f"{name}{'s' if len(values) > 1 else ''} {numbers(values)}"


def signed(value):
    return f'-#N${0x100 - value:02X}' if value > 0x7F else f'#N${value:02X}'


class Zynaps:
    def __init__(self, snapshot):
        self.snapshot = snapshot
        self.layouts = self.pointers(LAYOUT_POINTERS, LAYOUTS, LAYOUTS_END)
        self.pieces = self.pointers(PIECE_POINTERS, PIECES, PIECES_END)
        self.blocks = self.pointers(BLOCK_POINTERS, BLOCKS, BLOCKS_END)
        self.trace_levels()

    def address(self, addr):
        return self.snapshot[addr] + self.snapshot[addr + 0x01] * 0x100

    def pointers(self, table, start, end):
        # Some of the last pointers are to the end of the data.
        addresses = [self.address(a) for a in range(table, start, 0x02)]
        return [a for a in addresses if a < end]

    def group(self, addresses):
        # More than one number can share the same address.
        groups = OrderedDict()
        for number, addr in sorted(enumerate(addresses), key=lambda x: (x[1], x[0])):
            groups.setdefault(addr, []).append(number)
        return groups

    def trace_levels(self):
        # Find everything which the landscapes use, and the first set of
        # colours that each block is drawn with.
        self.layout_levels = {}
        self.layout_users = {}
        self.used_pieces = set()
        self.block_colours = {}
        for level in range(LEVEL_COUNT):
            layout = self.snapshot[LEVELS + level * 0x08 + 0x06]
            self.layout_levels.setdefault(layout, []).append(level)
            self.colours = 0x00
            self.trace_layout(layout, 0x00)

    def trace_layout(self, number, options):
        addr = self.layouts[number]
        while self.snapshot[addr] != 0xFF:
            value = self.snapshot[addr]
            if value < 0x80:
                self.trace_piece(value, options)
            elif value == 0x80:
                addr += 0x01
                self.layout_users.setdefault(self.snapshot[addr], set()).add(number)
                self.trace_layout(self.snapshot[addr], options)
            elif value & 0x20:
                options = (value & 0x0F) << 4
            else:
                self.colours = value & 0x07
            addr += 0x01

    def trace_piece(self, number, options):
        self.used_pieces.add(number)
        addr = self.pieces[number]
        while self.snapshot[addr] != 0xFF:
            value, second = self.snapshot[addr:addr + 0x02]
            if value & 0x80:
                if (value << 1) & options:
                    self.trace_piece(second, options)
                addr += 0x02
            else:
                if second & options:
                    self.block_colours.setdefault(self.snapshot[addr + 0x02], self.colours)
                addr += 0x03

    def options(self, value):
        # The upper half of the value has a bit for each option.
        chosen = [bit for bit in range(0x04) if value & (0x10 << bit)]
        if len(chosen) == 0x04:
            return ''
        return f", for {named('option', chosen)}"

    def wave_patterns(self):
        patterns = {}
        for wave in range(WAVE_COUNT):
            addr = WAVES + self.snapshot[WAVE_OFFSETS + wave] * 0x02
            pattern = self.snapshot[addr + 0x01]
            if pattern & 0x80:
                pattern = self.snapshot[addr + 0x03]
            patterns.setdefault(pattern, []).append(wave)
        return patterns

    def movement(self, command, timer):
        number, value = command & 0x07, command >> 3 & 0x0F
        if number == 0x00:
            sides = [name for bit, name in enumerate(('right', 'left', 'down', 'up')) if value & 1 << bit]
            text = f"Accelerate {' and '.join(sides)}" if sides else 'Carry on at the same speed'
        elif number == 0x01:
            return f'Set the repeat counter to #N${value:02X}.'
        elif number == 0x02:
            return f'Set the turning delay to #N${value:02X}.'
        elif number == 0x03:
            text = 'Bounce along the landscape'
        elif number == 0x04:
            text = f'Chase the ship, turning by up to #N${value:02X} each time'
        elif number == 0x05:
            return f'Set the direction to {DIRECTIONS[value]}, and move.'
        elif number == 0x06:
            text = f'Follow the leader, turning by up to #N${value:02X} each time'
        else:
            text = MORE_COMMANDS[value]
            if value in FINISHES:
                return f'{text}.'
        if timer is None:
            return f'{text}.'
        if timer == 0x00:
            return f'{text}, without a time limit.'
        return f'{text} for #N${timer:02X} turns.'

    def get_patterns(self):
        start = PATTERNS
        lines = [
            f'b ${start:04X} Movement Patterns',
            f'@ ${start:04X} label=Data_MovementPatterns',
            f'D ${start:04X} The patterns which the enemies follow as they move, run by #R$94CB. A',
            '. byte with bit 7 set is how long to carry on with the next command, where #N$00',
            '. leaves it up to the command. The rest are commands, with the number in bits',
            '. 0-2 and a value for it in bits 3-6. The repeat command is followed by the',
            '. address to go back to.'
        ]
        count = PATTERNS - PATTERN_OFFSETS
        addresses = [start + self.snapshot[PATTERN_OFFSETS + i] * 0x02 for i in range(count)]
        groups = self.group(addresses)
        waves = self.wave_patterns()
        addr = start
        endless = False
        while addr < PATTERNS_END:
            if addr in groups:
                users = sorted(w for n in groups[addr] for w in waves.get(n, ()))
                used = f"used by {named('wave', users)}" if users else 'not used'
                lines.append(wrap(f"N ${addr:04X} {named('Pattern', groups[addr])} ({used})."))
            elif endless:
                # Nothing gets here, as the last command never ends.
                lines.append(wrap(f'  ${addr:04X},$01 Padding, as every pattern starts on a whole word.'))
                addr += 0x01
                endless = False
                continue
            first, timer = addr, None
            while self.snapshot[addr] & 0x80:
                timer = self.snapshot[addr] & 0x7F
                addr += 0x01
            command = self.snapshot[addr]
            addr += 0x01
            extra = command >> 3 & 0x0F if command & 0x07 == 0x07 else None
            endless = timer == 0x00 and extra not in FINISHES
            if extra == REPEAT:
                target = self.address(addr)
                lines.append(wrap(f'M ${first:04X},$03 Decrease the repeat counter and loop back to '
                                  f"#R${target:04X} until it's zero."))
                lines.append(f'  ${first:04X},$01')
                lines.append(f'W ${addr:04X},$02')
                addr += 0x02
            else:
                lines.append(wrap(f'  ${first:04X},${addr - first:02X} {self.movement(command, timer)}'))
        lines.append('')
        return '\n'.join(lines)

    def get_enemies(self):
        start = ENEMIES
        lines = [
            f'b ${start:04X} Enemy Types',
            f'@ ${start:04X} label=Data_EnemyTypes',
            f'D ${start:04X} Eight bytes for each type of enemy.',
            '. #TABLE(default,centre,left)',
            '. { =h Byte | =h Contents }',
            '. { #N$00 | Chance of firing, or #N$00 if it never does }',
            '. { #N$01 | How it fires, which is adjusted by *#R$80E9 }',
            '. { #N$02 | Speed in the upper half, and points award in the lower half }',
            '. { #N$03 | Horizontal acceleration }',
            '. { #N$04 | Vertical acceleration }',
            '. { #N$05 | Object type }',
            '. { #N$06 | Colour, which is in the PAPER as sprites are inverted }',
            ". { #N$07 | Hits needed to destroy it, or #N$FF if it can't be }",
            '. TABLE#',
            '. Bits 2-4 of the second byte choose a way of firing from #R$6B15, and the rest',
            '. are how the shots are aimed.'
        ]
        for enemy in range(ENEMY_COUNT):
            addr = start + enemy * 0x08
            chance, fire, award, across, down, kind, colour, hits = self.snapshot[addr:addr + 0x08]
            large = enemy - 0x13
            anchor = f'large-enemy-{large}' if large > 0 else f'enemy-{enemy}'
            lines.append(f'N ${addr:04X} #LINK(Graphics#{anchor})(Enemy #N${enemy:02X}).')
            if chance:
                lines.append(f'  ${addr:04X},$01 Chance of firing: #N${chance:02X}.')
                way = fire >> 2 & 0x07
                if fire & 0x01:
                    aim = 'roughly at the ship' if fire & 0x02 else 'straight at the ship'
                elif fire & 0x02:
                    aim = 'in a random direction'
                else:
                    # Bits 5-7 choose one of eight directions.
                    aim = f'to the {DIRECTIONS[(fire >> 5) * 2]}'
                lines.append(wrap(f'  ${addr + 0x01:04X},$01 Fires {aim}, using '
                                  f'#R${FIRE_TYPES + way * 0x03:04X}(way #N${way:02X}).'))
            else:
                lines.append(f'  ${addr:04X},$01 This enemy never fires.')
                lines.append(f"  ${addr + 0x01:04X},$01 How it would fire, which isn't used.")
            points = int(bytes(self.snapshot[POINTS + (award & 0x0F) * 0x04:][:0x04]).hex())
            lines.append(f'  ${addr + 0x02:04X},$01 Speed: #N${award >> 4:02X}. Points: {points}.')
            lines.append(f'  ${addr + 0x03:04X},$01 Horizontal acceleration: #N${across:02X}.')
            lines.append(f'  ${addr + 0x04:04X},$01 Vertical acceleration: #N${down:02X}.')
            routine = self.address(OBJECT_ROUTINES + kind * 0x02)
            lines.append(f'  ${addr + 0x05:04X},$01 Object type: #N${kind:02X} (see #R${routine:04X}).')
            ink = colour & 0x40 | colour >> 3 & 0x07
            lines.append(f'  ${addr + 0x06:04X},$01 Colour: #INK${ink:02X}.')
            if hits == 0xFF:
                lines.append(f"  ${addr + 0x07:04X},$01 This enemy can't be destroyed.")
            else:
                lines.append(f'  ${addr + 0x07:04X},$01 Hits needed: #N${hits:02X}.')
        lines.append('')
        return '\n'.join(lines)

    def get_levels(self):
        start = LEVELS
        lines = [
            f'b ${start:04X} Level Data',
            f'@ ${start:04X} label=Data_Levels',
            f'D ${start:04X} The starting state of each of the twelve levels, eight bytes each.',
            ". #R$B062 copies one into the player's data when they start a level, and it ends",
            '. up at #R$81D7.'
        ]
        for level in range(LEVEL_COUNT):
            addr = start + level * 0x08
            script, columns = self.address(addr + 0x01), self.address(addr + 0x04)
            layout, chance = self.snapshot[addr + 0x06:addr + 0x08]
            lines.append(f'N ${addr:04X} Level #N${level:02X}.')
            lines.append(f"  ${addr:04X},$01 This isn't used.")
            lines.append(f'W ${addr + 0x01:04X},$02 Script: #R${script:04X}.')
            lines.append(f'  ${addr + 0x03:04X},$01 The flags for *#R$81DA.')
            lines.append(f'W ${addr + 0x04:04X},$02 Starts at column #N(${columns:04X},$04,$04).')
            lines.append(wrap(f'  ${addr + 0x06:04X},$01 Landscape: '
                              f'#R${self.layouts[layout]:04X}(layout #N${layout:02X}).'))
            lines.append(f'  ${addr + 0x07:04X},$01 Added to the chance of an enemy firing: #N${chance:02X}.')
        lines.append('')
        return '\n'.join(lines)

    def get_layouts(self):
        start = LAYOUTS
        lines = [
            f'b ${start:04X} Landscape Layouts',
            f'@ ${start:04X} label=Data_LandscapeLayouts',
            f'D ${start:04X} The order in which to draw the pieces of each landscape.',
            '. #TABLE(default,centre,left)',
            '. { =h Byte | =h Meaning }',
            '. { #N$00-#N$7F | Draw a piece from #R$7514 }',
            '. { #N$80 | Use the layout in the next byte, then carry on }',
            '. { #N$C0-#N$C7 | Choose a set of colours from #R$72A9 }',
            '. { #N$E0-#N$EF | Choose which optional parts of the pieces to draw }',
            '. { #N$FF | The end of the layout }',
            '. TABLE#',
            '. There are four options for the parts (#N$00 to #N$03), with a bit for each.'
        ]
        groups = self.group(self.layouts)
        for addr, group in groups.items():
            levels = sorted(v for n in group for v in self.layout_levels.get(n, ()))
            users = sorted({v for n in group for v in self.layout_users.get(n, ())})
            used = []
            if levels:
                used.append(named('level', levels))
            if users:
                used.append(named('layout', users))
            used = f"used by {' and '.join(used)}" if used else 'not used'
            lines.append(wrap(f"N ${addr:04X} {named('Layout', group)} ({used})."))
            first = addr
            while self.snapshot[addr] != 0xFF and (addr == first or addr not in groups):
                value, length = self.snapshot[addr], 0x01
                if value < 0x80:
                    while self.snapshot[addr + length] == value and addr + length not in groups:
                        length += 0x01
                    if value < len(self.pieces):
                        text = f'Draw #R${self.pieces[value]:04X}(piece #N${value:02X})'
                    else:
                        text = f"Draw piece #N(${value:02X}), which doesn't exist"
                    if length > 0x01:
                        text += f' #N${length:02X} times'
                elif value == 0x80:
                    length = 0x02
                    layout = self.snapshot[addr + 0x01]
                    text = f'Use #R${self.layouts[layout]:04X}(layout #N${layout:02X})'
                elif value & 0x20:
                    options = [bit for bit in range(0x04) if value & 1 << bit]
                    text = f"Choose {named('option', options)}"
                else:
                    colours = value & 0x07
                    text = f'Choose #R${COLOURS + colours * 0x08:04X}(colour set #N${colours:02X})'
                size = f'${length:02X},$01' if value < 0x80 and length > 0x01 else f'${length:02X}'
                lines.append(wrap(f'  ${addr:04X},{size} {text}.'))
                addr += length
            if self.snapshot[addr] == 0xFF:
                lines.append(f'  ${addr:04X},$01 Terminator.')
            else:
                # The next layout is the end of this one as well.
                lines.append(f'N ${addr:04X} The layout above carries on into this one.')
        lines.append('')
        return '\n'.join(lines)

    def get_pieces(self):
        start = PIECES
        lines = [
            f'b ${start:04X} Landscape Pieces',
            f'@ ${start:04X} label=Data_LandscapePieces',
            f'D ${start:04X} Each piece is a list of blocks from #R$7821, ending with #N$FF. Three',
            '. bytes give the row and any flipping, the column and when to draw it, and the',
            '. block number. A first byte with bit 7 set draws a whole piece instead. Any',
            '. which are only for some of the options depend on what the layout has chosen.'
        ]
        for addr, group in self.group(self.pieces).items():
            text = named('Piece', group)
            if not self.used_pieces.intersection(group):
                text += ' (not used)'
            elif self.snapshot[addr] == 0xFF:
                text += ' (empty)'
            lines.append(wrap(f'N ${addr:04X} {text}.'))
            while self.snapshot[addr] != 0xFF:
                value, second, block = self.snapshot[addr:addr + 0x03]
                if value & 0x80:
                    text = f'#R${self.pieces[second]:04X}(Piece #N${second:02X})'
                    lines.append(wrap(f'  ${addr:04X},$02 {text}{self.options(value << 1)}.'))
                    addr += 0x02
                    continue
                flags = value >> 5
                flips = [name for bit, name in ((MIRRORED, 'mirrored'), (UPSIDE_DOWN, 'upside down')) if flags & bit]
                flipped = f" ({' and '.join(flips)})" if flips else ''
                text = (f'#R${self.blocks[block]:04X}(Block #N${block:02X}) at row #N(${value & 0x1F:02X}), '
                        f'column #N${second & 0x0F:02X}{flipped}')
                # A bracket stops the number from swallowing the comma.
                options = self.options(second)
                if options and not flipped:
                    text = text.replace(f'column #N${second & 0x0F:02X}', f'column #N(${second & 0x0F:02X})')
                lines.append(wrap(f'  ${addr:04X},$03 {text}{options}.'))
                addr += 0x03
            lines.append(f'  ${addr:04X},$01 Terminator.')
        lines.append('')
        return '\n'.join(lines)

    def get_blocks(self):
        start = BLOCKS
        lines = [
            f'b ${start:04X} Landscape Blocks',
            f'@ ${start:04X} label=Data_LandscapeBlocks',
            f'D ${start:04X} The tiles which make up each block. The first byte is the number of',
            '. rows. Each row then has a colour, a byte with a bit set for every tile, and',
            '. the tile numbers from #R$BC00. If bit 0 of the colour is set, bits 1-3 choose',
            '. one from the current set in #R$72A9. The blocks are shown here in the first',
            '. set of colours that each one is used with.'
        ]
        groups = list(self.group(self.blocks).items())
        while groups:
            addr, group = groups.pop(0)
            end = self.block_end(addr)
            if groups and groups[0][0] < end:
                # These overlap the start of a proper block.
                while groups[0][0] < end and self.block_end(groups[0][0]) == self.block_end(groups[1][0]):
                    group = group + groups.pop(0)[1]
                end = groups[0][0]
                lines.append(wrap(f"N ${addr:04X} {named('Block', group)} (not used). They don't have any"
                                  ' tiles of their own.'))
                lines.append(f'  ${addr:04X},${end - addr:02X}')
                continue
            used = [n for n in group if n in self.block_colours]
            colours = self.block_colours[used[0]] if used else 0x00
            text = named('Block', group)
            if not used:
                text += ' (not used)'
            lines.append(wrap(f'N ${addr:04X} {text}.'))
            lines.append(f'N ${addr:04X} #HTML(#CALL(block(${group[0]:02X},${colours:02X},block-{group[0]})))')
            lines.append(f'  ${addr:04X},$01 Number of rows: #N${self.snapshot[addr]:02X}.')
            addr += 0x01
            row = 0x00
            while addr < end:
                colour, tiles = self.snapshot[addr:addr + 0x02]
                count = bin(tiles).count('1')
                if colour & 0x01:
                    text = f'colour #N${colour >> 1 & 0x07:02X} from the set'
                else:
                    text = f'#INK${colour & 0x40 | colour >> 3 & 0x07:02X}'
                lines.append(f'  ${addr:04X},${count + 0x02:02X},$01:b$01:${count:02X} Row #N${row:02X}: {text}.')
                addr += count + 0x02
                row += 0x01
        lines.append('')
        return '\n'.join(lines)

    def block_end(self, addr):
        rows = self.snapshot[addr]
        addr += 0x01
        for _ in range(rows):
            addr += 0x02 + bin(self.snapshot[addr + 0x01]).count('1')
        return addr

    def sound_flags(self, flags):
        text = []
        if flags & 0x80:
            text.append('both pitches are used together')
        elif flags & 0x07 == 0x07:
            text.append('only the first pitch is used')
        else:
            sections = [name for bit, name in ((0x01, 'even'), (0x02, 'odd'), (0x04, 'last')) if flags & bit]
            text.append(f"the first pitch is used for the {' and '.join(sections)} sections"
                        if len(sections) > 1 else f'the first pitch is only used for the {sections[0]} section'
                        + ('' if sections[0] == 'last' else 's'))
        if flags & 0x08:
            text.append('the first change is reversed after each section')
        if flags & 0x10:
            text.append('the second change is reversed after each section')
        if flags & 0x20:
            text.append('the sections get shorter')
        if flags & 0x40:
            text.append('every section starts from the original pitch')
        return join(text)

    def get_sounds(self):
        start = SOUNDS
        lines = [
            f'b ${start:04X} Sound Effects',
            f'@ ${start:04X} label=Data_SoundEffects',
            f'D ${start:04X} Eight bytes for each sound effect, played by #R$B30C.',
            '. #TABLE(default,centre,left)',
            '. { =h Byte | =h Contents }',
            '. { #N$00 | First pitch }',
            '. { #N$01 | Change to the first pitch on every frame }',
            '. { #N$02 | Second pitch }',
            '. { #N$03 | Change to the second pitch on every frame }',
            '. { #N$04 | Added to both changes after each section }',
            '. { #N$05 | Number of sections }',
            '. { #N$06 | Flags }',
            '. { #N$07 | Frames per section, for the first pitch (bits 0-3) and the second }',
            '. TABLE#'
        ]
        for number, (event, wav, include) in enumerate(SOUND_EFFECTS):
            addr = start + number * 0x08
            data = self.snapshot[addr:addr + 0x08]
            lines.append(f'N ${addr:04X} Sound #N${number + 0x01:02X}: {event}.')
            lines.append(f'N ${addr:04X} #HTML(#AUDIO0({wav}.wav)(#INCLUDE({include})))')
            comments = (
                f'First pitch: #N${data[0]:02X}.',
                f'Change to the first pitch: {signed(data[1])}.',
                f'Second pitch: #N${data[2]:02X}.',
                f'Change to the second pitch: {signed(data[3])}.',
                f'Added to both changes: {signed(data[4])}.',
                f'Number of sections: #N${data[5]:02X}.',
                f'Flags: {self.sound_flags(data[6])}.',
                f'Frames per section: #N${data[7] & 0x0F:02X} and #N${data[7] >> 4:02X}.'
            )
            for offset, comment in enumerate(comments):
                lines.append(wrap(f'  ${addr + offset:04X},$01 {comment}'))
        lines.append('')
        return '\n'.join(lines)

    def note_name(self, note):
        # A pitch of #N$00 counts all the way round.
        pitch = self.snapshot[PITCHES + note] or 0x100
        note = round(69 + 12 * log2(3500000 / (MUSIC_PASS * pitch) / 440))
        return f'{NOTES[note % 12]}{note // 12 - 1}'

    def get_music(self):
        start = addr = MUSIC
        lines = [
            f'b ${start:04X} Title Music',
            f'@ ${start:04X} label=Data_TitleMusic',
            f'D ${start:04X} Each byte below #N$C0 is a note from #R$FF01. Anything from #N$C0',
            '. upwards sets the length of the notes which follow. The names are for the',
            '. nearest notes, as the pitches are a little sharp.'
        ]
        for number, label in enumerate(PHRASES, 0x01):
            lines.append(f'N ${addr:04X} Phrase #N${number:02X}.')
            if label:
                lines.append(f'@ ${addr:04X} label=Data_TitleMusic_{label}')
            while self.snapshot[addr] != 0xFF:
                first = addr
                length = self.snapshot[addr] & 0x0F
                addr += 0x01
                notes = []
                while self.snapshot[addr] < 0xC0:
                    notes.append(self.note_name(self.snapshot[addr]))
                    addr += 0x01
                lines.append(wrap(f"  ${first:04X},${addr - first:02X} Length #N${length:02X}: {', '.join(notes)}."))
            lines.append(f'  ${addr:04X},$01 Terminator.')
            addr += 0x01
        lines.append('')
        return '\n'.join(lines)


def run(subcommand):
    if not os.path.isdir(BUILD_DIR):
        os.mkdir(BUILD_DIR)
    if not os.path.isfile(ZYNAPS_Z80):
        tap2sna.main(('-d', ZYNAPS_HOME, '@{}/zynaps.t2s'.format(ZYNAPS_HOME)))
    zynaps = Zynaps(get_snapshot(ZYNAPS_Z80))
    ctlfile = '{}/{}.ctl'.format(BUILD_DIR, subcommand)
    with open(ctlfile, 'wt') as f:
        f.write(getattr(zynaps, methods[subcommand][0])())


###############################################################################
# Begin
###############################################################################
methods = OrderedDict((
    ('blocks', ('get_blocks', 'Landscape blocks (30753-32345)')),
    ('enemies', ('get_enemies', 'Enemy types (27237-27412)')),
    ('layouts', ('get_layouts', 'Landscape layouts (29487-29849)')),
    ('levels', ('get_levels', 'Level data (27437-27532)')),
    ('music', ('get_music', 'Title music (65322-65491)')),
    ('patterns', ('get_patterns', 'Movement patterns (26652-26917)')),
    ('pieces', ('get_pieces', 'Landscape pieces (29972-30594)')),
    ('sounds', ('get_sounds', 'Sound effects (32346-32393)')),
))
subcommands = '\n'.join('  {} - {}'.format(k, v[1]) for k, v in methods.items())
parser = argparse.ArgumentParser(
    usage='%(prog)s SUBCOMMAND',
    description="Produce a ctl file snippet for \"Zynaps\". SUBCOMMAND must be one of:\n\n{}".format(
        subcommands),
    formatter_class=argparse.RawTextHelpFormatter,
    add_help=False
)
parser.add_argument('subcommand', help=argparse.SUPPRESS, nargs='?')
namespace, unknown_args = parser.parse_known_args()
if unknown_args or namespace.subcommand not in methods:
    parser.exit(2, parser.format_help())
run(namespace.subcommand)
