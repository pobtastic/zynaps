; Copyright Hewson Consultants Ltd 1987, 2027 ArcadeGeek LTD.
; Label naming is loosely based on Action_ActionName_SubAction e.g.
; Print_HighScore_Loop.

> $4000 @rom
> $4000 @start
> $4000 @expand=#DEF(#COLOUR(id)#LET(ink=$id&$07)#IF({ink}>=$00)(INK:#MAP({ink})(UNKNOWN,$00:BLACK,$01:BLUE,$02:RED,$03:MAGENTA,$04:GREEN,$05:CYAN,$06:YELLOW,$07:WHITE)), #LET(paper=$id>>$03&$07)#IF({paper}>=$00)(PAPER:#MAP({paper})(UNKNOWN,$00:BLACK,$01:BLUE,$02:RED,$03:MAGENTA,$04:GREEN,$05:CYAN,$06:YELLOW,$07:WHITE))#LET(bright=$id&$40)#IF({bright}>$00)( (BRIGHT))#LET(flash=$id&$80)#IF({flash}>$00)( (FLASH: ON)))
> $4000 @expand=#DEF(#INK(id)#LET(bright=$id&$40)#LET(flash=$id&$80)#LET(ink=$id&$07)#IF({ink}>=$00)(#MAP({ink})(UNKNOWN,$00:BLACK,$01:BLUE,$02:RED,$03:MAGENTA,$04:GREEN,$05:CYAN,$06:YELLOW,$07:WHITE))#IF({bright}>$00)( (BRIGHT))#IF({flash}>$00)( (FLASH: ON)))
> $4000 @expand=#DEF1(#SKOOLKID(addr,anchor=0)(name)#HTML(<a rel="noopener nofollow" href="https://skoolkit.ca/disassemblies/rom/#IF({{mode[base]}}==16)(hex/)asm/#IF({{mode[base]}}==16)(#EVAL({addr},16,4),#EVAL({addr})).html#IF({anchor})(#CHR(35)#IF({{mode[base]}}==16)(#EVAL({anchor},16,4),#EVAL({anchor})))">){name}#HTML(</a>))
; Makes a bolder copy of the ROM font at $D000, in the same way as $A321.
> $4000 @expand=#FOR($00,$5F)(nn,#FOR($00,$07)(kk,#LET(vv=#PEEK($3D00+$08*nn+kk+(kk==$00)))#POKES($D000+$08*nn+kk,(kk!=$01)*({vv}|(({vv}*$02)&$F0)))))
> $4000 @set-handle-unsupported-macros=1
> $4000 @expand=#DEF(#POKE()(anchor,text) #LINK(Pokes#$anchor)($text))
b $4000 Loading Screen
@ $4000 org=$4000
@ $4000 label=Loading
D $4000 Shown while the game is loading.
N $4000 #UDGTABLE
. { =h Zynaps Loading Screen. }
. { #SCR$02(loading) }
. UDGTABLE#
  $4000,$1800,$20 Pixels.
  $5800,$0300,$20 Attributes.

c $5B00 Move Game
@ $5B00 label=Move_Game
D $5B00 Moves the game from where it loaded to where it runs, #N$0400 bytes
. higher in memory, then starts it. The loader copies this routine here first,
. as the move overwrites the original.
  $5B00,$0B Copy the #N$9E57 bytes which end at #R$FB00(#N$FBFE), so they end
. at #R$FFE0(#N$FFFE) instead.
  $5B0B,$03 Set the stack pointer to just below #R$61A8.
  $5B0E,$01 Enable interrupts.
  $5B0F,$03 Jump to #R$8000.

i $5B12

g $5C00 Landscape Tile Buffer
@ $5C00 label=LandscapeTileBuffer
D $5C00 Where #R$B6FF puts the landscape tiles from #R$BC00. Until then, the
. first part holds the system variables.
  $5C00,$05A8
N $61A8 The first of the data moved by #R$5B00, although this part is empty.
  $61A8,$0258

g $6400 Enemy Tile Buffer
@ $6400 label=EnemyTileBuffer
D $6400 Where #R$B6FF puts the enemy tiles from #R$C400.
  $6400,$0400

b $6800 Movement Pattern Offsets
@ $6800 label=Table_MovementPatternOffsets
D $6800 Where each movement pattern starts, as a number of words from #R$681C.
  $6800,$1C

b $681C Movement Patterns
@ $681C label=Data_MovementPatterns
D $681C The patterns which the enemies follow as they move, run by #R$94CB. A
. byte with bit 7 set is how long to carry on with the next command, where #N$00
. leaves it up to the command. The rest are commands, with the number in bits
. 0-2 and a value for it in bits 3-6. The repeat command is followed by the
. address to go back to.
N $681C Patterns #N$00 and #N$11 (used by wave #N$00).
  $681C,$01 Change the speed at random.
  $681D,$01 Set the direction to left, and move.
  $681E,$02 Weave up and down, without a time limit.
N $6820 Pattern #N$01 (used by wave #N$01).
  $6820,$02 Land on the landscape.
  $6822,$02 Wait to launch.
  $6824,$02 Fly until it hits something, without a time limit.
N $6826 Pattern #N$02 (used by wave #N$02).
  $6826,$02 Land on the landscape.
  $6828,$02 Stay with the landscape for #N$21 turns.
  $682A,$02 Weave up and down for #N$0A turns.
  $682C,$01 Set the repeat counter to #N$0F.
  $682D,$01 Set the direction to left, and move.
  $682E,$02 Move for #N$10 turns.
  $6830,$01 Set the direction to up, and move.
  $6831,$02 Move for #N$10 turns.
  $6833,$01 Set the direction to right, and move.
  $6834,$02 Move for #N$0C turns.
  $6836,$01 Set the direction to down, and move.
  $6837,$02 Move for #N$08 turns.
  $6839,$01 Set the direction to left, and move.
  $683A,$02 Move for #N$18 turns.
  $683C,$01 Set the direction to down, and move.
  $683D,$02 Move for #N$08 turns.
M $683F,$03 Decrease the repeat counter and loop back to #R$682D until it's
. zero.
  $683F,$01
W $6840,$02
N $6842 Pattern #N$03 (used by waves #N$03 and #N$16).
  $6842,$01 Set the direction to left, and move.
  $6843,$02 Move for #N$0F turns.
  $6845,$01 Aim at the ship.
  $6846,$02 Move for #N$14 turns.
  $6848,$01 Set the direction to left, and move.
  $6849,$02 Move, without a time limit.
  $684B,$01 Padding, as every pattern starts on a whole word.
N $684C Pattern #N$04 (used by wave #N$04).
  $684C,$01 Set the direction to up and slightly right, and move.
  $684D,$02 Move for #N$14 turns.
  $684F,$01 Aim at the ship.
  $6850,$02 Move for #N$1E turns.
  $6852,$01 Set the direction to left, and move.
  $6853,$02 Move, without a time limit.
  $6855,$01 Padding, as every pattern starts on a whole word.
N $6856 Pattern #N$05 (used by wave #N$05).
  $6856,$01 Set the direction to left, and move.
  $6857,$02 Move for #N$2D turns.
  $6859,$02 Circle around the middle for #N$11 turns.
  $685B,$01 Set the direction to right, and move.
  $685C,$02 Move, without a time limit.
N $685E Pattern #N$06 (used by wave #N$06).
  $685E,$01 Set the direction to left, and move.
  $685F,$02 Move for #N$15 turns.
  $6861,$02 Circle around the middle, without a time limit.
  $6863,$01 Padding, as every pattern starts on a whole word.
N $6864 Pattern #N$07 (used by wave #N$07).
  $6864,$01 Set the direction to left, and move.
  $6865,$02 Weave up and down, without a time limit.
  $6867,$01 Padding, as every pattern starts on a whole word.
N $6868 Pattern #N$08 (used by wave #N$08).
  $6868,$01 Change the speed at random.
  $6869,$01 Set the direction to left, and move.
  $686A,$02 Bounce along the landscape, without a time limit.
N $686C Pattern #N$09 (used by wave #N$09).
  $686C,$01 Set the direction to left, and move.
  $686D,$02 Accelerate up for #N$07 turns.
  $686F,$01 Set the repeat counter to #N$0F.
  $6870,$02 Accelerate down for #N$0E turns.
  $6872,$02 Accelerate up for #N$0E turns.
M $6874,$03 Decrease the repeat counter and loop back to #R$6870 until it's
. zero.
  $6874,$01
W $6875,$02
  $6877,$01 Carry on at the same speed.
N $6878 Pattern #N$0A (used by waves #N$0A and #N$11).
  $6878,$01 Set the direction to left, and move.
  $6879,$02 Move for #N$01 turns.
  $687B,$01 Set the turning delay to #N$02.
  $687C,$02 Follow the leader, turning by up to #N$02 each time, without a
. time limit.
N $687E Pattern #N$0B (used by wave #N$0B).
  $687E,$01 Set the direction to left, and move.
  $687F,$01 Change the speed at random.
  $6880,$01 Set the turning delay to #N$01.
  $6881,$01 Chase the ship, turning by up to #N$01 each time.
  $6882,$02 Move, without a time limit.
N $6884 Pattern #N$0C (used by wave #N$0C).
  $6884,$02 Wait to launch.
  $6886,$02 Fly until it hits something, without a time limit.
N $6888 Patterns #N$0D to #N$0F (used by waves #N$0D to #N$0F).
  $6888,$02 Land on the landscape.
  $688A,$02 Stay with the landscape, without a time limit.
N $688C Pattern #N$10 (used by wave #N$10).
  $688C,$01 Set the direction to left, and move.
  $688D,$02 Move for #N$23 turns.
  $688F,$01 Set the repeat counter to #N$0F.
  $6890,$01 Set the direction to right, and move.
  $6891,$02 Move for #N$0A turns.
  $6893,$01 Set the direction to left, and move.
  $6894,$02 Move for #N$0A turns.
M $6896,$03 Decrease the repeat counter and loop back to #R$6890 until it's
. zero.
  $6896,$01
W $6897,$02
  $6899,$02 Move, without a time limit.
  $689B,$01 Padding, as every pattern starts on a whole word.
N $689C Pattern #N$12 (used by wave #N$12).
  $689C,$02 Accelerate left for #N$0E turns.
  $689E,$02 Accelerate right for #N$0E turns.
  $68A0,$01 Set the repeat counter to #N$02.
  $68A1,$02 Weave up and down for #N$64 turns.
M $68A3,$03 Decrease the repeat counter and loop back to #R$68A1 until it's
. zero.
  $68A3,$01
W $68A4,$02
  $68A6,$02 Circle around the middle for #N$7F turns.
  $68A8,$01 Set the direction to left, and move.
  $68A9,$02 Move, without a time limit.
  $68AB,$01 Padding, as every pattern starts on a whole word.
N $68AC Pattern #N$13 (used by wave #N$13).
  $68AC,$02 Accelerate left for #N$0E turns.
  $68AE,$02 Move for #N$0A turns.
  $68B0,$01 Set the repeat counter to #N$08.
  $68B1,$02 Accelerate right and up for #N$0E turns.
  $68B3,$02 Accelerate right and down for #N$0E turns.
  $68B5,$02 Accelerate left and down for #N$0E turns.
  $68B7,$02 Accelerate left and up for #N$0E turns.
M $68B9,$03 Decrease the repeat counter and loop back to #R$68B1 until it's
. zero.
  $68B9,$01
W $68BA,$02
  $68BC,$02 Accelerate right and up for #N$0E turns.
  $68BE,$02 Accelerate left and down for #N$0E turns.
  $68C0,$02 Move, without a time limit.
N $68C2 Pattern #N$14 (used by wave #N$14).
  $68C2,$02 Wait for #N$04 turns.
  $68C4,$02 Accelerate left for #N$0D turns.
  $68C6,$02 Accelerate right for #N$0D turns.
  $68C8,$02 Weave up and down for #N$7F turns.
  $68CA,$02 Weave up and down for #N$7F turns.
  $68CC,$02 Circle around the middle, without a time limit.
N $68CE Pattern #N$15 (used by wave #N$15).
  $68CE,$02 Wait for #N$04 turns.
  $68D0,$02 Accelerate left for #N$0D turns.
  $68D2,$02 Accelerate right for #N$0D turns.
  $68D4,$01 Set the direction to up, and move.
  $68D5,$02 Move for #N$08 turns.
  $68D7,$01 Set the repeat counter to #N$0F.
  $68D8,$01 Set the direction to down, and move.
  $68D9,$02 Move for #N$10 turns.
  $68DB,$02 Wait for #N$0E turns.
  $68DD,$01 Set the direction to up, and move.
  $68DE,$02 Move for #N$10 turns.
  $68E0,$02 Wait for #N$0E turns.
M $68E2,$03 Decrease the repeat counter and loop back to #R$68D8 until it's
. zero.
  $68E2,$01
W $68E3,$02
  $68E5,$02 Accelerate left for #N$0D turns.
  $68E7,$02 Move, without a time limit.
  $68E9,$01 Padding, as every pattern starts on a whole word.
N $68EA Pattern #N$16 (used by wave #N$17).
  $68EA,$01 Set the direction to down and slightly right, and move.
  $68EB,$02 Move for #N$0F turns.
  $68ED,$01 Aim at the ship.
  $68EE,$02 Move for #N$1E turns.
  $68F0,$01 Set the direction to left, and move.
  $68F1,$02 Move, without a time limit.
  $68F3,$01 Padding, as every pattern starts on a whole word.
N $68F4 Pattern #N$17 (used by wave #N$18).
  $68F4,$01 Set the direction to left, and move.
  $68F5,$02 Move for #N$2D turns.
  $68F7,$02 Circle around the middle for #N$12 turns.
  $68F9,$01 Set the direction to right, and move.
  $68FA,$02 Move for #N$1E turns.
  $68FC,$02 Circle around the middle for #N$12 turns.
  $68FE,$01 Set the direction to left, and move.
  $68FF,$02 Move, without a time limit.
  $6901,$01 Padding, as every pattern starts on a whole word.
N $6902 Pattern #N$18 (used by wave #N$19).
  $6902,$01 Set the direction to left, and move.
  $6903,$02 Weave up and down for #N$28 turns.
  $6905,$02 Circle around the middle for #N$10 turns.
  $6907,$02 Weave up and down, without a time limit.
  $6909,$01 Padding, as every pattern starts on a whole word.
N $690A Patterns #N$19 and #N$1A (used by waves #N$1A and #N$1B).
  $690A,$01 Set the direction to left, and move.
  $690B,$02 Move for #N$0C turns.
  $690D,$01 Change the speed at random.
  $690E,$01 Move in a random direction.
  $690F,$02 Bounce off the landscape and the edges, without a time limit.
  $6911,$01 Padding, as every pattern starts on a whole word.
N $6912 Pattern #N$1B (used by wave #N$1C).
  $6912,$02 Wait for #N$04 turns.
  $6914,$01 Set the direction to left, and move.
  $6915,$02 Move for #N$18 turns.
  $6917,$02 Wait for #N$7D turns.
  $6919,$01 Set the repeat counter to #N$0F.
  $691A,$01 Aim at the ship.
  $691B,$02 Move for #N$19 turns.
  $691D,$02 Wait for #N$32 turns.
M $691F,$03 Decrease the repeat counter and loop back to #R$691A until it's
. zero.
  $691F,$01
W $6920,$02
  $6922,$01 Set the direction to left, and move.
  $6923,$02 Move, without a time limit.
  $6925,$01 Padding, as every pattern starts on a whole word.

b $6926 Enemy Wave Offsets
@ $6926 label=Table_EnemyWaveOffsets
D $6926 Where each wave starts, as a number of words from #R$6943.
  $6926,$1D

b $6943 Enemy Waves
@ $6943 label=Data_EnemyWaves
D $6943 The enemies which appear together. Each wave starts with three bytes:
. a bonus for destroying all of it (the points award in bits 0-5, with a
. power-up if either of bits 6-7 is set), the enemy type and the number of
. enemies. If bit 7 of the type is set, the next two bytes choose the movement
. pattern, but only the first is used. Otherwise, the pattern has the same
. number as the type. After that comes the delay between the enemies, followed
. by a pair of bytes for the position of each one.
N $6943 Wave #N$00.
  $6943,$01 Bonus: a power-up.
  $6944,$01 Enemy type: #N$00 (see #R$C400).
  $6945,$01 Number of enemies: #N$01.
  $6946,$01 Delay between enemies: #N$00.
  $6947,$02,$02 Positions.
N $6949 Wave #N$01.
  $6949,$01 Bonus: none.
  $694A,$01 Enemy type: #N$01 (see #R$C420).
  $694B,$01 Number of enemies: #N$03.
  $694C,$01 Delay between enemies: #N$08.
  $694D,$06,$02 Positions.
N $6953 Wave #N$02.
  $6953,$01 Bonus: 500 points.
  $6954,$01 Enemy type: #N$02 (see #R$C440).
  $6955,$01 Number of enemies: #N$03.
  $6956,$01 Delay between enemies: #N$0C.
  $6957,$06,$02 Positions.
N $695D Wave #N$03.
  $695D,$01 Bonus: a power-up.
  $695E,$01 Enemy type: #N$03 (see #R$C460).
  $695F,$01 Number of enemies: #N$04.
  $6960,$01 Delay between enemies: #N$00.
  $6961,$08,$02 Positions.
N $6969 Wave #N$04.
  $6969,$01 Bonus: a power-up.
  $696A,$01 Enemy type: #N$04 (see #R$C480).
  $696B,$01 Number of enemies: #N$03.
  $696C,$01 Delay between enemies: #N$08.
  $696D,$06,$02 Positions.
N $6973 Wave #N$05.
  $6973,$01 Bonus: a power-up.
  $6974,$01 Enemy type: #N$05 (see #R$C4A0).
  $6975,$01 Number of enemies: #N$03.
  $6976,$01 Delay between enemies: #N$00.
  $6977,$06,$02 Positions.
N $697D Wave #N$06.
  $697D,$01 Bonus: a power-up and 500 points.
  $697E,$01 Enemy type: #N$06 (see #R$C4C0).
  $697F,$01 Number of enemies: #N$05.
  $6980,$01 Delay between enemies: #N$08.
  $6981,$0A,$02 Positions.
N $698B Wave #N$07.
  $698B,$01 Bonus: a power-up.
  $698C,$01 Enemy type: #N$07 (see #R$C4E0).
  $698D,$01 Number of enemies: #N$04.
  $698E,$01 Delay between enemies: #N$08.
  $698F,$08,$02 Positions.
N $6997 Wave #N$08.
  $6997,$01 Bonus: a power-up.
  $6998,$01 Enemy type: #N$08 (see #R$C500).
  $6999,$01 Number of enemies: #N$04.
  $699A,$01 Delay between enemies: #N$00.
  $699B,$08,$02 Positions.
N $69A3 Wave #N$09.
  $69A3,$01 Bonus: none.
  $69A4,$01 Enemy type: #N$09 (see #R$C520).
  $69A5,$01 Number of enemies: #N$03.
  $69A6,$01 Delay between enemies: #N$00.
  $69A7,$06,$02 Positions, where #N$FF is a random height.
N $69AD Wave #N$0A.
  $69AD,$01 Bonus: a power-up and 1000 points.
  $69AE,$01 Enemy type: #N$0A (see #R$C540).
  $69AF,$01 Number of enemies: #N$05.
  $69B0,$01 Delay between enemies: #N$06.
  $69B1,$0A,$02 Positions.
N $69BB Wave #N$0B.
  $69BB,$01 Bonus: none.
  $69BC,$01 Enemy type: #N$0B (see #R$C560).
  $69BD,$01 Number of enemies: #N$03.
  $69BE,$01 Delay between enemies: #N$0C.
  $69BF,$06,$02 Positions, where #N$FF is a random height.
N $69C5 Wave #N$0C.
  $69C5,$01 Bonus: none.
  $69C6,$01 Enemy type: #N$0C (see #R$C580).
  $69C7,$01 Number of enemies: #N$02.
  $69C8,$01 Delay between enemies: #N$0C.
  $69C9,$04,$02 Positions, where #N$FF is a random height.
N $69CD Wave #N$0D.
  $69CD,$01 Bonus: a power-up.
  $69CE,$01 Enemy type: #N$0D (see #R$C5A0).
  $69CF,$01 Number of enemies: #N$01.
  $69D0,$01 Delay between enemies: #N$00.
  $69D1,$02,$02 Positions.
N $69D3 Wave #N($0E), which none of the levels use.
  $69D3,$01 Bonus: none.
  $69D4,$01 Enemy type: #N$0E (see #R$C5C0).
  $69D5,$01 Number of enemies: #N$01.
  $69D6,$01 Delay between enemies: #N$00.
  $69D7,$02,$02 Positions.
N $69D9 Wave #N$0F.
  $69D9,$01 Bonus: a power-up.
  $69DA,$01 Enemy type: #N$0F (see #R$C5E0).
  $69DB,$01 Number of enemies: #N$01.
  $69DC,$01 Delay between enemies: #N$00.
  $69DD,$02,$02 Positions.
N $69DF Wave #N$10.
  $69DF,$01 Bonus: a power-up.
  $69E0,$01 Enemy type: #N$10 (see #R$C620).
  $69E1,$01 Number of enemies: #N$04.
  $69E2,$01 Delay between enemies: #N$06.
  $69E3,$08,$02 Positions.
N $69EB Wave #N$11.
  $69EB,$01 Bonus: a power-up.
  $69EC,$01 Enemy type: #N$11 (see #R$C650).
  $69ED,$01 Number of enemies: #N$02.
  $69EE,$02 Movement pattern: #N$0A.
  $69F0,$01 Delay between enemies: #N$18.
  $69F1,$04,$02 Positions.
N $69F5 Wave #N$12.
  $69F5,$01 Bonus: a power-up.
  $69F6,$01 Enemy type: #N$12 (see #R$C680).
  $69F7,$01 Number of enemies: #N$02.
  $69F8,$01 Delay between enemies: #N$0C.
  $69F9,$04,$02 Positions.
N $69FD Wave #N$13.
  $69FD,$01 Bonus: a power-up and 500 points.
  $69FE,$01 Enemy type: #N$13 (see #R$C6B0).
  $69FF,$01 Number of enemies: #N$01.
  $6A00,$01 Delay between enemies: #N$00.
  $6A01,$02,$02 Positions.
N $6A03 Wave #N$14.
  $6A03,$01 Bonus: 2000 points.
  $6A04,$01 Enemy type: #N$14 (see #R$C6E0).
  $6A05,$01 Number of enemies: #N$01.
  $6A06,$01 Delay between enemies: #N$00.
  $6A07,$02,$02 Positions.
N $6A09 Wave #N$15.
  $6A09,$01 Bonus: 2000 points.
  $6A0A,$01 Enemy type: #N$15 (see #R$BC00).
  $6A0B,$01 Number of enemies: #N$01.
  $6A0C,$01 Delay between enemies: #N$00.
  $6A0D,$02,$02 Positions.
N $6A0F Wave #N$16.
  $6A0F,$01 Bonus: a power-up.
  $6A10,$01 Enemy type: #N$03 (see #R$C460).
  $6A11,$01 Number of enemies: #N$04.
  $6A12,$01 Delay between enemies: #N$00.
  $6A13,$08,$02 Positions.
N $6A1B Wave #N$17.
  $6A1B,$01 Bonus: a power-up.
  $6A1C,$01 Enemy type: #N$04 (see #R$C480).
  $6A1D,$01 Number of enemies: #N$03.
  $6A1E,$02 Movement pattern: #N$16.
  $6A20,$01 Delay between enemies: #N$08.
  $6A21,$06,$02 Positions.
N $6A27 Wave #N$18.
  $6A27,$01 Bonus: a power-up.
  $6A28,$01 Enemy type: #N$05 (see #R$C4A0).
  $6A29,$01 Number of enemies: #N$03.
  $6A2A,$02 Movement pattern: #N$17.
  $6A2C,$01 Delay between enemies: #N$00.
  $6A2D,$06,$02 Positions.
N $6A33 Wave #N$19.
  $6A33,$01 Bonus: a power-up.
  $6A34,$01 Enemy type: #N$07 (see #R$C4E0).
  $6A35,$01 Number of enemies: #N$04.
  $6A36,$02 Movement pattern: #N$18.
  $6A38,$01 Delay between enemies: #N$08.
  $6A39,$08,$02 Positions.
N $6A41 Wave #N($1A), which none of the levels use.
  $6A41,$01 Bonus: a power-up.
  $6A42,$01 Enemy type: #N$08 (see #R$C500).
  $6A43,$01 Number of enemies: #N$04.
  $6A44,$02 Movement pattern: #N$19.
  $6A46,$01 Delay between enemies: #N$00.
  $6A47,$08,$02 Positions.
N $6A4F Wave #N$1B.
  $6A4F,$01 Bonus: none.
  $6A50,$01 Enemy type: #N$0C (see #R$C580).
  $6A51,$01 Number of enemies: #N$04.
  $6A52,$02 Movement pattern: #N$1A.
  $6A54,$01 Delay between enemies: #N$04.
  $6A55,$08,$02 Positions.
N $6A5D Wave #N$1C.
  $6A5D,$01 Bonus: a power-up and 1000 points.
  $6A5E,$01 Enemy type: #N$15 (see #R$BC00).
  $6A5F,$01 Number of enemies: #N$01.
  $6A60,$02 Movement pattern: #N$1B.
  $6A62,$01 Delay between enemies: #N$00.
  $6A63,$02,$02 Positions.

b $6A65 Enemy Types
@ $6A65 label=Data_EnemyTypes
D $6A65 Eight bytes for each type of enemy.
. #TABLE(default,centre,left)
. { =h Byte | =h Contents }
. { #N$00 | Chance of firing, or #N$00 if it never does }
. { #N$01 | How it fires, which is adjusted by *#R$80E9 }
. { #N$02 | Speed in the upper half, and points award in the lower half }
. { #N$03 | Horizontal acceleration }
. { #N$04 | Vertical acceleration }
. { #N$05 | Object type }
. { #N$06 | Colour, which is in the PAPER as sprites are inverted }
. { #N$07 | Hits needed to destroy it, or #N$FF if it can't be }
. TABLE#
. Bits 2-4 of the second byte choose a way of firing from #R$6B15, and the rest
. are how the shots are aimed.
N $6A65 #LINK(Graphics#enemy-0)(Enemy #N$00).
  $6A65,$01 Chance of firing: #N$07.
  $6A66,$01 Fires in a random direction, using #R$6B1B(way #N$02).
  $6A67,$01 Speed: #N$02. Points: 25.
  $6A68,$01 Horizontal acceleration: #N$08.
  $6A69,$01 Vertical acceleration: #N$08.
  $6A6A,$01 Object type: #N$02 (see #R$9F88).
  $6A6B,$01 Colour: #INK$05.
  $6A6C,$01 Hits needed: #N$01.
N $6A6D #LINK(Graphics#enemy-1)(Enemy #N$01).
  $6A6D,$01 This enemy never fires.
  $6A6E,$01 How it would fire, which isn't used.
  $6A6F,$01 Speed: #N$04. Points: 50.
  $6A70,$01 Horizontal acceleration: #N$10.
  $6A71,$01 Vertical acceleration: #N$10.
  $6A72,$01 Object type: #N$02 (see #R$9F88).
  $6A73,$01 Colour: #INK$07.
  $6A74,$01 Hits needed: #N$01.
N $6A75 #LINK(Graphics#enemy-2)(Enemy #N$02).
  $6A75,$01 Chance of firing: #N$07.
  $6A76,$01 Fires straight at the ship, using #R$6B15(way #N$00).
  $6A77,$01 Speed: #N$04. Points: 25.
  $6A78,$01 Horizontal acceleration: #N$10.
  $6A79,$01 Vertical acceleration: #N$10.
  $6A7A,$01 Object type: #N$02 (see #R$9F88).
  $6A7B,$01 Colour: #INK$43.
  $6A7C,$01 Hits needed: #N$01.
N $6A7D #LINK(Graphics#enemy-3)(Enemy #N$03).
  $6A7D,$01 Chance of firing: #N$07.
  $6A7E,$01 Fires straight at the ship, using #R$6B21(way #N$04).
  $6A7F,$01 Speed: #N$06. Points: 25.
  $6A80,$01 Horizontal acceleration: #N$10.
  $6A81,$01 Vertical acceleration: #N$10.
  $6A82,$01 Object type: #N$02 (see #R$9F88).
  $6A83,$01 Colour: #INK$42.
  $6A84,$01 Hits needed: #N$01.
N $6A85 #LINK(Graphics#enemy-4)(Enemy #N$04).
  $6A85,$01 Chance of firing: #N$05.
  $6A86,$01 Fires straight at the ship, using #R$6B1B(way #N$02).
  $6A87,$01 Speed: #N$05. Points: 25.
  $6A88,$01 Horizontal acceleration: #N$10.
  $6A89,$01 Vertical acceleration: #N$10.
  $6A8A,$01 Object type: #N$02 (see #R$9F88).
  $6A8B,$01 Colour: #INK$43.
  $6A8C,$01 Hits needed: #N$01.
N $6A8D #LINK(Graphics#enemy-5)(Enemy #N$05).
  $6A8D,$01 Chance of firing: #N$02.
  $6A8E,$01 Fires straight at the ship, using #R$6B15(way #N$00).
  $6A8F,$01 Speed: #N$03. Points: 75.
  $6A90,$01 Horizontal acceleration: #N$10.
  $6A91,$01 Vertical acceleration: #N$10.
  $6A92,$01 Object type: #N$02 (see #R$9F88).
  $6A93,$01 Colour: #INK$05.
  $6A94,$01 Hits needed: #N$01.
N $6A95 #LINK(Graphics#enemy-6)(Enemy #N$06).
  $6A95,$01 Chance of firing: #N$03.
  $6A96,$01 Fires straight at the ship, using #R$6B15(way #N$00).
  $6A97,$01 Speed: #N$04. Points: 50.
  $6A98,$01 Horizontal acceleration: #N$10.
  $6A99,$01 Vertical acceleration: #N$10.
  $6A9A,$01 Object type: #N$02 (see #R$9F88).
  $6A9B,$01 Colour: #INK$42.
  $6A9C,$01 Hits needed: #N$01.
N $6A9D #LINK(Graphics#enemy-7)(Enemy #N$07).
  $6A9D,$01 Chance of firing: #N$01.
  $6A9E,$01 Fires in a random direction, using #R$6B15(way #N$00).
  $6A9F,$01 Speed: #N$03. Points: 25.
  $6AA0,$01 Horizontal acceleration: #N$10.
  $6AA1,$01 Vertical acceleration: #N$10.
  $6AA2,$01 Object type: #N$02 (see #R$9F88).
  $6AA3,$01 Colour: #INK$44.
  $6AA4,$01 Hits needed: #N$01.
N $6AA5 #LINK(Graphics#enemy-8)(Enemy #N$08).
  $6AA5,$01 Chance of firing: #N$03.
  $6AA6,$01 Fires straight at the ship, using #R$6B15(way #N$00).
  $6AA7,$01 Speed: #N$02. Points: 25.
  $6AA8,$01 Horizontal acceleration: #N$10.
  $6AA9,$01 Vertical acceleration: #N$10.
  $6AAA,$01 Object type: #N$02 (see #R$9F88).
  $6AAB,$01 Colour: #INK$43.
  $6AAC,$01 Hits needed: #N$01.
N $6AAD #LINK(Graphics#enemy-9)(Enemy #N$09).
  $6AAD,$01 Chance of firing: #N$07.
  $6AAE,$01 Fires to the right, using #R$6B24(way #N$05).
  $6AAF,$01 Speed: #N$05. Points: 25.
  $6AB0,$01 Horizontal acceleration: #N$10.
  $6AB1,$01 Vertical acceleration: #N$10.
  $6AB2,$01 Object type: #N$02 (see #R$9F88).
  $6AB3,$01 Colour: #INK$07.
  $6AB4,$01 Hits needed: #N$01.
N $6AB5 #LINK(Graphics#enemy-10)(Enemy #N$0A).
  $6AB5,$01 Chance of firing: #N$0A.
  $6AB6,$01 Fires straight at the ship, using #R$6B15(way #N$00).
  $6AB7,$01 Speed: #N$02. Points: 75.
  $6AB8,$01 Horizontal acceleration: #N$10.
  $6AB9,$01 Vertical acceleration: #N$10.
  $6ABA,$01 Object type: #N$08 (see #R$9FC8).
  $6ABB,$01 Colour: #INK$06.
  $6ABC,$01 Hits needed: #N$08.
N $6ABD #LINK(Graphics#enemy-11)(Enemy #N$0B).
  $6ABD,$01 This enemy never fires.
  $6ABE,$01 How it would fire, which isn't used.
  $6ABF,$01 Speed: #N$05. Points: 25.
  $6AC0,$01 Horizontal acceleration: #N$10.
  $6AC1,$01 Vertical acceleration: #N$10.
  $6AC2,$01 Object type: #N$02 (see #R$9F88).
  $6AC3,$01 Colour: #INK$07.
  $6AC4,$01 This enemy can't be destroyed.
N $6AC5 #LINK(Graphics#enemy-12)(Enemy #N$0C).
  $6AC5,$01 This enemy never fires.
  $6AC6,$01 How it would fire, which isn't used.
  $6AC7,$01 Speed: #N$05. Points: 50.
  $6AC8,$01 Horizontal acceleration: #N$40.
  $6AC9,$01 Vertical acceleration: #N$40.
  $6ACA,$01 Object type: #N$02 (see #R$9F88).
  $6ACB,$01 Colour: #INK$06.
  $6ACC,$01 Hits needed: #N$01.
N $6ACD #LINK(Graphics#enemy-13)(Enemy #N$0D).
  $6ACD,$01 Chance of firing: #N$0A.
  $6ACE,$01 Fires straight at the ship, using #R$6B1B(way #N$02).
  $6ACF,$01 Speed: #N$04. Points: 25.
  $6AD0,$01 Horizontal acceleration: #N$10.
  $6AD1,$01 Vertical acceleration: #N$10.
  $6AD2,$01 Object type: #N$0B (see #R$9F88).
  $6AD3,$01 Colour: #INK$07.
  $6AD4,$01 Hits needed: #N$04.
N $6AD5 #LINK(Graphics#enemy-14)(Enemy #N$0E).
  $6AD5,$01 Chance of firing: #N$0A.
  $6AD6,$01 Fires to the left, using #R$6B21(way #N$04).
  $6AD7,$01 Speed: #N$04. Points: 25.
  $6AD8,$01 Horizontal acceleration: #N$10.
  $6AD9,$01 Vertical acceleration: #N$10.
  $6ADA,$01 Object type: #N$0B (see #R$9F88).
  $6ADB,$01 Colour: #INK$06.
  $6ADC,$01 Hits needed: #N$01.
N $6ADD #LINK(Graphics#enemy-15)(Enemy #N$0F).
  $6ADD,$01 Chance of firing: #N$04.
  $6ADE,$01 Fires roughly at the ship, using #R$6B18(way #N$01).
  $6ADF,$01 Speed: #N$02. Points: 50.
  $6AE0,$01 Horizontal acceleration: #N$10.
  $6AE1,$01 Vertical acceleration: #N$10.
  $6AE2,$01 Object type: #N$0B (see #R$9F88).
  $6AE3,$01 Colour: #INK$47.
  $6AE4,$01 Hits needed: #N$02.
N $6AE5 #LINK(Graphics#enemy-16)(Enemy #N$10).
  $6AE5,$01 Chance of firing: #N$3C.
  $6AE6,$01 Fires straight at the ship, using #R$6B27(way #N$06).
  $6AE7,$01 Speed: #N$03. Points: 25.
  $6AE8,$01 Horizontal acceleration: #N$10.
  $6AE9,$01 Vertical acceleration: #N$10.
  $6AEA,$01 Object type: #N$08 (see #R$9FC8).
  $6AEB,$01 Colour: #INK$05.
  $6AEC,$01 Hits needed: #N$0A.
N $6AED #LINK(Graphics#enemy-17)(Enemy #N$11).
  $6AED,$01 Chance of firing: #N$28.
  $6AEE,$01 Fires to the right, using #R$6B1E(way #N$03).
  $6AEF,$01 Speed: #N$02. Points: 25.
  $6AF0,$01 Horizontal acceleration: #N$10.
  $6AF1,$01 Vertical acceleration: #N$10.
  $6AF2,$01 Object type: #N$08 (see #R$9FC8).
  $6AF3,$01 Colour: #INK$42.
  $6AF4,$01 Hits needed: #N$08.
N $6AF5 #LINK(Graphics#enemy-18)(Enemy #N$12).
  $6AF5,$01 Chance of firing: #N$14.
  $6AF6,$01 Fires straight at the ship, using #R$6B1E(way #N$03).
  $6AF7,$01 Speed: #N$04. Points: 25.
  $6AF8,$01 Horizontal acceleration: #N$10.
  $6AF9,$01 Vertical acceleration: #N$10.
  $6AFA,$01 Object type: #N$08 (see #R$9FC8).
  $6AFB,$01 Colour: #INK$43.
  $6AFC,$01 Hits needed: #N$08.
N $6AFD #LINK(Graphics#enemy-19)(Enemy #N$13).
  $6AFD,$01 Chance of firing: #N$0A.
  $6AFE,$01 Fires straight at the ship, using #R$6B1B(way #N$02).
  $6AFF,$01 Speed: #N$04. Points: 100.
  $6B00,$01 Horizontal acceleration: #N$10.
  $6B01,$01 Vertical acceleration: #N$10.
  $6B02,$01 Object type: #N$08 (see #R$9FC8).
  $6B03,$01 Colour: #INK$42.
  $6B04,$01 Hits needed: #N$06.
N $6B05 #LINK(Graphics#large-enemy-1)(Enemy #N$14).
  $6B05,$01 Chance of firing: #N$3C.
  $6B06,$01 Fires straight at the ship, using #R$6B21(way #N$04).
  $6B07,$01 Speed: #N$03. Points: 25.
  $6B08,$01 Horizontal acceleration: #N$10.
  $6B09,$01 Vertical acceleration: #N$10.
  $6B0A,$01 Object type: #N$0C (see #R$A03E).
  $6B0B,$01 Colour: #INK$42.
  $6B0C,$01 Hits needed: #N$30.
N $6B0D #LINK(Graphics#large-enemy-2)(Enemy #N$15).
  $6B0D,$01 Chance of firing: #N$3C.
  $6B0E,$01 Fires straight at the ship, using #R$6B21(way #N$04).
  $6B0F,$01 Speed: #N$03. Points: 25.
  $6B10,$01 Horizontal acceleration: #N$10.
  $6B11,$01 Vertical acceleration: #N$10.
  $6B12,$01 Object type: #N$0C (see #R$A03E).
  $6B13,$01 Colour: #INK$42.
  $6B14,$01 Hits needed: #N$30.

b $6B15 Enemy Fire Types
@ $6B15 label=Data_EnemyFireTypes
D $6B15 Three bytes for each way of firing. The first has the speed of the
. shot in bits 0-2, and how far it can turn each time in the rest. The second is
. how often it can turn, and the third is how long it lasts.
  $6B15,$18,$03

b $6B2D Level Data
@ $6B2D label=Data_Levels
D $6B2D The starting state of each of the twelve levels, eight bytes each.
. #R$B062 copies one into the player's data when they start a level, and it ends
. up at #R$81D7.
N $6B2D Level #N$00.
  $6B2D,$01 This isn't used.
W $6B2E,$02 Script: #R$6B8D.
  $6B30,$01 The flags for *#R$81DA.
W $6B31,$02 Starts at column #N($0040,$04,$04).
  $6B33,$01 Landscape: #R$732F(layout #N$01).
  $6B34,$01 Added to the chance of an enemy firing: #N$00.
N $6B35 Level #N$01.
  $6B35,$01 This isn't used.
W $6B36,$02 Script: #R$6C1A.
  $6B38,$01 The flags for *#R$81DA.
W $6B39,$02 Starts at column #N($0030,$04,$04).
  $6B3B,$01 Landscape: #R$733A(layout #N$02).
  $6B3C,$01 Added to the chance of an enemy firing: #N$00.
N $6B3D Level #N$02.
  $6B3D,$01 This isn't used.
W $6B3E,$02 Script: #R$6C97.
  $6B40,$01 The flags for *#R$81DA.
W $6B41,$02 Starts at column #N($0030,$04,$04).
  $6B43,$01 Landscape: #R$733D(layout #N$03).
  $6B44,$01 Added to the chance of an enemy firing: #N$00.
N $6B45 Level #N$03.
  $6B45,$01 This isn't used.
W $6B46,$02 Script: #R$6D18.
  $6B48,$01 The flags for *#R$81DA.
W $6B49,$02 Starts at column #N($0038,$04,$04).
  $6B4B,$01 Landscape: #R$7351(layout #N$04).
  $6B4C,$01 Added to the chance of an enemy firing: #N$00.
N $6B4D Level #N$04.
  $6B4D,$01 This isn't used.
W $6B4E,$02 Script: #R$6E50.
  $6B50,$01 The flags for *#R$81DA.
W $6B51,$02 Starts at column #N($0030,$04,$04).
  $6B53,$01 Landscape: #R$7364(layout #N$06).
  $6B54,$01 Added to the chance of an enemy firing: #N$03.
N $6B55 Level #N$05.
  $6B55,$01 This isn't used.
W $6B56,$02 Script: #R$6FCA.
  $6B58,$01 The flags for *#R$81DA.
W $6B59,$02 Starts at column #N($0030,$04,$04).
  $6B5B,$01 Landscape: #R$733A(layout #N$09).
  $6B5C,$01 Added to the chance of an enemy firing: #N$0A.
N $6B5D Level #N$06.
  $6B5D,$01 This isn't used.
W $6B5E,$02 Script: #R$7068.
  $6B60,$01 The flags for *#R$81DA.
W $6B61,$02 Starts at column #N($0030,$04,$04).
  $6B63,$01 Landscape: #R$739C(layout #N$0A).
  $6B64,$01 Added to the chance of an enemy firing: #N$14.
N $6B65 Level #N$07.
  $6B65,$01 This isn't used.
W $6B66,$02 Script: #R$70F6.
  $6B68,$01 The flags for *#R$81DA.
W $6B69,$02 Starts at column #N($0040,$04,$04).
  $6B6B,$01 Landscape: #R$73AA(layout #N$0B).
  $6B6C,$01 Added to the chance of an enemy firing: #N$0F.
N $6B6D Level #N$08.
  $6B6D,$01 This isn't used.
W $6B6E,$02 Script: #R$7181.
  $6B70,$01 The flags for *#R$81DA.
W $6B71,$02 Starts at column #N($0010,$04,$04).
  $6B73,$01 Landscape: #R$73BD(layout #N$0C).
  $6B74,$01 Added to the chance of an enemy firing: #N$0F.
N $6B75 Level #N$09.
  $6B75,$01 This isn't used.
W $6B76,$02 Script: #R$6DC0.
  $6B78,$01 The flags for *#R$81DA.
W $6B79,$02 Starts at column #N($0030,$04,$04).
  $6B7B,$01 Landscape: #R$733A(layout #N$02).
  $6B7C,$01 Added to the chance of an enemy firing: #N$0F.
N $6B7D Level #N$0A.
  $6B7D,$01 This isn't used.
W $6B7E,$02 Script: #R$7212.
  $6B80,$01 The flags for *#R$81DA.
W $6B81,$02 Starts at column #N($0030,$04,$04).
  $6B83,$01 Landscape: #R$73CF(layout #N$0E).
  $6B84,$01 Added to the chance of an enemy firing: #N$14.
N $6B85 Level #N$0B.
  $6B85,$01 This isn't used.
W $6B86,$02 Script: #R$6F00.
  $6B88,$01 The flags for *#R$81DA.
W $6B89,$02 Starts at column #N($0030,$04,$04).
  $6B8B,$01 Landscape: #R$7374(layout #N$08).
  $6B8C,$01 Added to the chance of an enemy firing: #N$0F.

b $6B8D Level Scripts
@ $6B8D label=Data_LevelScripts
D $6B8D What happens during each level, run by #R$AD66. Every command starts
. with how long to wait, counted in groups of four interrupts (which is also how
. long the landscape takes to scroll by one column), followed by a byte which
. says what to do.
. #TABLE(default,centre,left)
. { =h Byte | =h Meaning }
. { #N$00-#N$3F | Run a routine from #R$81FF }
. { #N$40-#N$7F | Jump to an address if a condition from #R$8223 is met }
. { #N$80-#N$BF | Create an enemy wave, at the height in the next byte }
. { #N$C0-#N$FF | Call an address if a condition from #R$8223 is met }
. TABLE#
N $6B8D Level #N$00.
  $6B8D,$03 Wait #N($07), then create #R$69D9(wave #N$0F) at height #N$60.
M $6B90,$06 Repeat the next part #N$02 times, using *#R$81E4.
  $6B90,$02
W $6B92,$02
W $6B94,$02
  $6B96,$03 Wait #N($12), then create #R$698B(wave #N$07) at height #N$38.
  $6B99,$03 Wait #N($12), then create #R$698B(wave #N$07) at height #N$30.
  $6B9C,$03 Wait #N($12), then create #R$698B(wave #N$07) at height #N$20.
M $6B9F,$08 Decrease *#R$81E4 and loop back to #R$6B96 until it's zero.
  $6B9F,$02
W $6BA1,$02
  $6BA3,$02
W $6BA5,$02
  $6BA7,$03 Wait #N($0D), then create #R$6953(wave #N$02) at height #N$60.
  $6BAA,$03 Wait #N($02), then create #R$698B(wave #N$07) at height #N$30.
  $6BAD,$03 Wait #N($10), then create #R$6973(wave #N$05) at height #N$00.
  $6BB0,$03 Wait #N($11), then create #R$69D9(wave #N$0F) at height #N$60.
  $6BB3,$03 Wait #N($01), then create #R$698B(wave #N$07) at height #N$30.
  $6BB6,$03 Wait #N($10), then create #R$698B(wave #N$07) at height #N$20.
  $6BB9,$03 Wait #N($14), then create #R$698B(wave #N$07) at height #N$18.
  $6BBC,$03 Wait #N($13), then create #R$69D9(wave #N$0F) at height #N$48.
  $6BBF,$03 Wait #N($07), then create #R$69D9(wave #N$0F) at height #N$48.
  $6BC2,$02 Save a restart point.
M $6BC4,$06 Repeat the next part #N$03 times, using *#R$81E4.
  $6BC4,$02
W $6BC6,$02
W $6BC8,$02
  $6BCA,$03 Wait #N($10), then create #R$698B(wave #N$07) at height #N$30.
  $6BCD,$03 Wait #N($10), then create #R$698B(wave #N$07) at height #N$1E.
M $6BD0,$08 Decrease *#R$81E4 and loop back to #R$6BCA until it's zero.
  $6BD0,$02
W $6BD2,$02
  $6BD4,$02
W $6BD6,$02
  $6BD8,$03 Wait #N($1E), then create #R$6953(wave #N$02) at height #N$48.
M $6BDB,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $6BDB,$02
W $6BDD,$02
W $6BDF,$02
  $6BE1,$03 Wait #N($11), then create #R$6973(wave #N$05) at height #N$00.
M $6BE4,$08 Decrease *#R$81E4 and loop back to #R$6BE1 until it's zero.
  $6BE4,$02
W $6BE6,$02
  $6BE8,$02
W $6BEA,$02
  $6BEC,$03 Wait #N($0C), then create #R$69D9(wave #N$0F) at height #N$48.
  $6BEF,$03 Wait #N($08), then create #R$69D9(wave #N$0F) at height #N$48.
  $6BF2,$03 Wait #N($08), then create #R$69D9(wave #N$0F) at height #N$48.
  $6BF5,$02 Wait #N($1F), then stop the landscape scrolling.
  $6BF7,$02 Wait #N($01), then freeze the landscape.
  $6BF9,$03 Create #R$69FD(wave #N$13) at height #N$78.
N $6BFC Wait for the enemies to go, but not for ever.
M $6BFC,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $6BFC,$02
W $6BFE,$02
W $6C00,$02
  $6C02,$02 Wait #N($05), then test if there are any enemies left.
M $6C04,$04 Jump to #R$6C0E if there are.
  $6C04,$02
W $6C06,$02
M $6C08,$06 There aren't any, so make this the last attempt.
  $6C08,$02
W $6C0A,$02
W $6C0C,$02
M $6C0E,$08 Decrease *#R$81E4 and loop back to #R$6C02 until it's zero.
  $6C0E,$02
W $6C10,$02
  $6C12,$02
W $6C14,$02
  $6C16,$02 Wait #N($06), then complete the level.
  $6C18,$02 Do nothing else while the level finishes.
N $6C1A Level #N$01.
M $6C1A,$06 Repeat the next part #N$10 times, using *#R$81E4.
  $6C1A,$02
W $6C1C,$02
W $6C1E,$02
  $6C20,$03 Wait #N($04), then create #R$69BB(wave #N$0B) at random heights.
M $6C23,$08 Decrease *#R$81E4 and loop back to #R$6C20 until it's zero.
  $6C23,$02
W $6C25,$02
  $6C27,$02
W $6C29,$02
  $6C2B,$03 Wait #N($10), then create #R$697D(wave #N$06) at height #N$50.
  $6C2E,$03 Wait #N($10), then create #R$697D(wave #N$06) at height #N$60.
M $6C31,$06 Repeat the next part #N$10 times, using *#R$81E4.
  $6C31,$02
W $6C33,$02
W $6C35,$02
  $6C37,$03 Wait #N($04), then create #R$69BB(wave #N$0B) at random heights.
  $6C3A,$03 Wait #N($04), then create #R$69BB(wave #N$0B) at random heights.
  $6C3D,$03 Wait #N($04), then create #R$69BB(wave #N$0B) at random heights.
  $6C40,$03 Wait #N($02), then create #R$6973(wave #N$05) at height #N$00.
M $6C43,$08 Decrease *#R$81E4 and loop back to #R$6C37 until it's zero.
  $6C43,$02
W $6C45,$02
  $6C47,$02
W $6C49,$02
  $6C4B,$02 Wait #N($08), then save a restart point.
M $6C4D,$06 Repeat the next part #N$03 times, using *#R$81E4.
  $6C4D,$02
W $6C4F,$02
W $6C51,$02
  $6C53,$03 Wait #N($04), then create #R$6973(wave #N$05) at height #N$00.
  $6C56,$03 Wait #N($0C), then create #R$697D(wave #N$06) at height #N$48.
  $6C59,$03 Wait #N($10), then create #R$697D(wave #N$06) at height #N$5A.
  $6C5C,$03 Wait #N($10), then create #R$69A3(wave #N$09) at random heights.
  $6C5F,$03 Wait #N($08), then create #R$6973(wave #N$05) at height #N$00.
  $6C62,$03 Wait #N($04), then create #R$6973(wave #N$05) at height #N$00.
  $6C65,$03 Wait #N($10), then create #R$698B(wave #N$07) at height #N$20.
  $6C68,$03 Wait #N($10), then create #R$69BB(wave #N$0B) at random heights.
  $6C6B,$03 Wait #N($04), then create #R$69BB(wave #N$0B) at random heights.
M $6C6E,$08 Decrease *#R$81E4 and loop back to #R$6C53 until it's zero.
  $6C6E,$02
W $6C70,$02
  $6C72,$02
W $6C74,$02
  $6C76,$03 Wait #N($20), then create #R$69F5(wave #N$12) at height #N$6C.
N $6C79 Wait for the enemies to go, but not for ever.
M $6C79,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $6C79,$02
W $6C7B,$02
W $6C7D,$02
  $6C7F,$02 Wait #N($05), then test if there are any enemies left.
M $6C81,$04 Jump to #R$6C8B if there are.
  $6C81,$02
W $6C83,$02
M $6C85,$06 There aren't any, so make this the last attempt.
  $6C85,$02
W $6C87,$02
W $6C89,$02
M $6C8B,$08 Decrease *#R$81E4 and loop back to #R$6C7F until it's zero.
  $6C8B,$02
W $6C8D,$02
  $6C8F,$02
W $6C91,$02
  $6C93,$02 Wait #N($06), then complete the level.
  $6C95,$02 Do nothing else while the level finishes.
N $6C97 Level #N$02.
  $6C97,$03 Wait #N($04), then create #R$698B(wave #N$07) at height #N$20.
  $6C9A,$03 Wait #N($10), then create #R$698B(wave #N$07) at height #N$10.
M $6C9D,$06 Repeat the next part #N$0C times, using *#R$81E4.
  $6C9D,$02
W $6C9F,$02
W $6CA1,$02
  $6CA3,$03 Wait #N($0E), then create #R$6973(wave #N$05) at height #N$00.
M $6CA6,$08 Decrease *#R$81E4 and loop back to #R$6CA3 until it's zero.
  $6CA6,$02
W $6CA8,$02
  $6CAA,$02
W $6CAC,$02
  $6CAE,$03 Wait #N($08), then create #R$6997(wave #N$08) at height #N$30.
  $6CB1,$03 Wait #N($10), then create #R$698B(wave #N$07) at height #N$20.
  $6CB4,$03 Wait #N($10), then create #R$698B(wave #N$07) at height #N$10.
  $6CB7,$03 Wait #N($0C), then create #R$6997(wave #N$08) at height #N$18.
  $6CBA,$03 Wait #N($10), then create #R$698B(wave #N$07) at height #N$18.
  $6CBD,$03 Wait #N($10), then create #R$6997(wave #N$08) at height #N$18.
  $6CC0,$02 Save a restart point.
M $6CC2,$06 Repeat the next part #N$05 times, using *#R$81E4.
  $6CC2,$02
W $6CC4,$02
W $6CC6,$02
  $6CC8,$03 Wait #N($0C), then create #R$6997(wave #N$08) at height #N$18.
  $6CCB,$03 Wait #N($0C), then create #R$6997(wave #N$08) at height #N$30.
M $6CCE,$08 Decrease *#R$81E4 and loop back to #R$6CC8 until it's zero.
  $6CCE,$02
W $6CD0,$02
  $6CD2,$02
W $6CD4,$02
  $6CD6,$03 Wait #N($10), then create #R$6973(wave #N$05) at height #N$00.
M $6CD9,$06 Repeat the next part #N$03 times, using *#R$81E4.
  $6CD9,$02
W $6CDB,$02
W $6CDD,$02
  $6CDF,$03 Wait #N($0A), then create #R$6997(wave #N$08) at height #N$18.
  $6CE2,$03 Wait #N($0A), then create #R$6997(wave #N$08) at height #N$20.
M $6CE5,$08 Decrease *#R$81E4 and loop back to #R$6CDF until it's zero.
  $6CE5,$02
W $6CE7,$02
  $6CE9,$02
W $6CEB,$02
  $6CED,$03 Wait #N($14), then create #R$6A33(wave #N$19) at height #N$30.
  $6CF0,$03 Wait #N($10), then create #R$6A33(wave #N$19) at height #N$28.
  $6CF3,$02 Wait #N($10), then stop the landscape scrolling.
  $6CF5,$02 Wait #N($01), then freeze the landscape.
  $6CF7,$03 Wait #N($03), then create #R$6A09(wave #N$15) at height #N$30.
N $6CFA Wait for the enemies to go, but not for ever.
M $6CFA,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $6CFA,$02
W $6CFC,$02
W $6CFE,$02
  $6D00,$02 Wait #N($05), then test if there are any enemies left.
M $6D02,$04 Jump to #R$6D0C if there are.
  $6D02,$02
W $6D04,$02
M $6D06,$06 There aren't any, so make this the last attempt.
  $6D06,$02
W $6D08,$02
W $6D0A,$02
M $6D0C,$08 Decrease *#R$81E4 and loop back to #R$6D00 until it's zero.
  $6D0C,$02
W $6D0E,$02
  $6D10,$02
W $6D12,$02
  $6D14,$02 Wait #N($06), then complete the level.
  $6D16,$02 Do nothing else while the level finishes.
N $6D18 Level #N$03.
  $6D18,$03 Wait #N($08), then create #R$6943(wave #N$00) at height #N$00.
M $6D1B,$06 Repeat the next part #N$03 times, using *#R$81E4.
  $6D1B,$02
W $6D1D,$02
W $6D1F,$02
  $6D21,$03 Wait #N($08), then create #R$6973(wave #N$05) at height #N$00.
M $6D24,$08 Decrease *#R$81E4 and loop back to #R$6D21 until it's zero.
  $6D24,$02
W $6D26,$02
  $6D28,$02
W $6D2A,$02
M $6D2C,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $6D2C,$02
W $6D2E,$02
W $6D30,$02
  $6D32,$03 Wait #N($08), then create #R$6943(wave #N$00) at height #N$00.
M $6D35,$08 Decrease *#R$81E4 and loop back to #R$6D32 until it's zero.
  $6D35,$02
W $6D37,$02
  $6D39,$02
W $6D3B,$02
M $6D3D,$06 Repeat the next part #N$08 times, using *#R$81E4.
  $6D3D,$02
W $6D3F,$02
W $6D41,$02
  $6D43,$03 Wait #N($04), then create #R$69C5(wave #N$0C) at random heights.
  $6D46,$03 Wait #N($04), then create #R$69C5(wave #N$0C) at random heights.
  $6D49,$03 Wait #N($04), then create #R$6943(wave #N$00) at height #N$30.
  $6D4C,$03 Wait #N($04), then create #R$69C5(wave #N$0C) at random heights.
  $6D4F,$03 Wait #N($04), then create #R$69C5(wave #N$0C) at random heights.
  $6D52,$03 Wait #N($04), then create #R$6943(wave #N$00) at height #N$08.
M $6D55,$08 Decrease *#R$81E4 and loop back to #R$6D43 until it's zero.
  $6D55,$02
W $6D57,$02
  $6D59,$02
W $6D5B,$02
  $6D5D,$03 Wait #N($16), then create #R$69BB(wave #N$0B) at random heights.
  $6D60,$02 Wait #N$08.
  $6D62,$02 Save a restart point.
M $6D64,$06 Repeat the next part #N$03 times, using *#R$81E4.
  $6D64,$02
W $6D66,$02
W $6D68,$02
  $6D6A,$03 Wait #N($0C), then create #R$6943(wave #N$00) at height #N$30.
  $6D6D,$03 Wait #N($04), then create #R$69C5(wave #N$0C) at random heights.
  $6D70,$03 Wait #N($04), then create #R$69A3(wave #N$09) at random heights.
M $6D73,$08 Decrease *#R$81E4 and loop back to #R$6D6A until it's zero.
  $6D73,$02
W $6D75,$02
  $6D77,$02
W $6D79,$02
M $6D7B,$06 Repeat the next part #N$08 times, using *#R$81E4.
  $6D7B,$02
W $6D7D,$02
W $6D7F,$02
  $6D81,$03 Wait #N($04), then create #R$69C5(wave #N$0C) at random heights.
M $6D84,$08 Decrease *#R$81E4 and loop back to #R$6D81 until it's zero.
  $6D84,$02
W $6D86,$02
  $6D88,$02
W $6D8A,$02
M $6D8C,$06 Repeat the next part #N$06 times, using *#R$81E4.
  $6D8C,$02
W $6D8E,$02
W $6D90,$02
  $6D92,$03 Wait #N($0A), then create #R$6943(wave #N$00) at height #N$00.
M $6D95,$08 Decrease *#R$81E4 and loop back to #R$6D92 until it's zero.
  $6D95,$02
W $6D97,$02
  $6D99,$02
W $6D9B,$02
  $6D9D,$02 Wait #N($10), then stop the landscape scrolling.
  $6D9F,$03 Wait #N($04), then create #R$69F5(wave #N$12) at height #N$6C.
N $6DA2 Wait for the enemies to go, but not for ever.
M $6DA2,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $6DA2,$02
W $6DA4,$02
W $6DA6,$02
  $6DA8,$02 Wait #N($05), then test if there are any enemies left.
M $6DAA,$04 Jump to #R$6DB4 if there are.
  $6DAA,$02
W $6DAC,$02
M $6DAE,$06 There aren't any, so make this the last attempt.
  $6DAE,$02
W $6DB0,$02
W $6DB2,$02
M $6DB4,$08 Decrease *#R$81E4 and loop back to #R$6DA8 until it's zero.
  $6DB4,$02
W $6DB6,$02
  $6DB8,$02
W $6DBA,$02
  $6DBC,$02 Wait #N($06), then complete the level.
  $6DBE,$02 Do nothing else while the level finishes.
N $6DC0 Level #N$09.
  $6DC0,$03 Wait #N($04), then create #R$698B(wave #N$07) at height #N$20.
  $6DC3,$03 Wait #N($10), then create #R$6A33(wave #N$19) at height #N$10.
  $6DC6,$03 Wait #N($0C), then create #R$6A33(wave #N$19) at height #N$18.
M $6DC9,$06 Repeat the next part #N$0A times, using *#R$81E4.
  $6DC9,$02
W $6DCB,$02
W $6DCD,$02
  $6DCF,$03 Wait #N($0C), then create #R$69A3(wave #N$09) at random heights.
M $6DD2,$08 Decrease *#R$81E4 and loop back to #R$6DCF until it's zero.
  $6DD2,$02
W $6DD4,$02
  $6DD6,$02
W $6DD8,$02
  $6DDA,$03 Wait #N($12), then create #R$6A33(wave #N$19) at height #N$18.
  $6DDD,$03 Wait #N($0E), then create #R$6A33(wave #N$19) at height #N$20.
  $6DE0,$03 Wait #N($0C), then create #R$69BB(wave #N$0B) at random heights.
  $6DE3,$03 Wait #N($08), then create #R$69BB(wave #N$0B) at random heights.
  $6DE6,$03 Wait #N($08), then create #R$69A3(wave #N$09) at random heights.
M $6DE9,$06 Repeat the next part #N$06 times, using *#R$81E4.
  $6DE9,$02
W $6DEB,$02
W $6DED,$02
  $6DEF,$03 Wait #N($08), then create #R$695D(wave #N$03) at height #N$00.
M $6DF2,$08 Decrease *#R$81E4 and loop back to #R$6DEF until it's zero.
  $6DF2,$02
W $6DF4,$02
  $6DF6,$02
W $6DF8,$02
  $6DFA,$02 Wait #N$0E.
  $6DFC,$02 Save a restart point.
  $6DFE,$03 Wait #N($01), then create #R$6A33(wave #N$19) at height #N$18.
  $6E01,$03 Wait #N($0D), then create #R$6A33(wave #N$19) at height #N$20.
M $6E04,$06 Repeat the next part #N$05 times, using *#R$81E4.
  $6E04,$02
W $6E06,$02
W $6E08,$02
  $6E0A,$03 Wait #N($08), then create #R$69BB(wave #N$0B) at random heights.
  $6E0D,$03 Wait #N($08), then create #R$695D(wave #N$03) at height #N$00.
M $6E10,$08 Decrease *#R$81E4 and loop back to #R$6E0A until it's zero.
  $6E10,$02
W $6E12,$02
  $6E14,$02
W $6E16,$02
  $6E18,$03 Wait #N($08), then create #R$6A33(wave #N$19) at height #N$20.
M $6E1B,$06 Repeat the next part #N$06 times, using *#R$81E4.
  $6E1B,$02
W $6E1D,$02
W $6E1F,$02
  $6E21,$03 Wait #N($0C), then create #R$69A3(wave #N$09) at random heights.
  $6E24,$03 Wait #N($0A), then create #R$695D(wave #N$03) at height #N$00.
M $6E27,$08 Decrease *#R$81E4 and loop back to #R$6E21 until it's zero.
  $6E27,$02
W $6E29,$02
  $6E2B,$02
W $6E2D,$02
  $6E2F,$03 Wait #N($10), then create #R$69DF(wave #N$10) at height #N$20.
N $6E32 Wait for the enemies to go, but not for ever.
M $6E32,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $6E32,$02
W $6E34,$02
W $6E36,$02
  $6E38,$02 Wait #N($05), then test if there are any enemies left.
M $6E3A,$04 Jump to #R$6E44 if there are.
  $6E3A,$02
W $6E3C,$02
M $6E3E,$06 There aren't any, so make this the last attempt.
  $6E3E,$02
W $6E40,$02
W $6E42,$02
M $6E44,$08 Decrease *#R$81E4 and loop back to #R$6E38 until it's zero.
  $6E44,$02
W $6E46,$02
  $6E48,$02
W $6E4A,$02
  $6E4C,$02 Wait #N($06), then complete the level.
  $6E4E,$02 Do nothing else while the level finishes.
N $6E50 Level #N$04.
  $6E50,$03 Wait #N($01), then create #R$6A27(wave #N$18) at height #N$00.
M $6E53,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $6E53,$02
W $6E55,$02
W $6E57,$02
  $6E59,$03 Wait #N($10), then create #R$6A27(wave #N$18) at height #N$00.
M $6E5C,$08 Decrease *#R$81E4 and loop back to #R$6E59 until it's zero.
  $6E5C,$02
W $6E5E,$02
  $6E60,$02
W $6E62,$02
M $6E64,$06 Repeat the next part #N$07 times, using *#R$81E4.
  $6E64,$02
W $6E66,$02
W $6E68,$02
  $6E6A,$03 Wait #N($08), then create #R$6A27(wave #N$18) at height #N$00.
  $6E6D,$03 Wait #N($04), then create #R$6949(wave #N$01) at height #N$00.
  $6E70,$03 Wait #N($04), then create #R$6949(wave #N$01) at height #N$00.
M $6E73,$08 Decrease *#R$81E4 and loop back to #R$6E6A until it's zero.
  $6E73,$02
W $6E75,$02
  $6E77,$02
W $6E79,$02
M $6E7B,$06 Repeat the next part #N$05 times, using *#R$81E4.
  $6E7B,$02
W $6E7D,$02
W $6E7F,$02
  $6E81,$03 Wait #N($0C), then create #R$6953(wave #N$02) at height #N$00.
M $6E84,$08 Decrease *#R$81E4 and loop back to #R$6E81 until it's zero.
  $6E84,$02
W $6E86,$02
  $6E88,$02
W $6E8A,$02
  $6E8C,$02 Save a restart point.
M $6E8E,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $6E8E,$02
W $6E90,$02
W $6E92,$02
  $6E94,$03 Wait #N($10), then create #R$697D(wave #N$06) at height #N$20.
  $6E97,$03 Wait #N($04), then create #R$6949(wave #N$01) at height #N$00.
  $6E9A,$03 Wait #N($10), then create #R$697D(wave #N$06) at height #N$78.
  $6E9D,$03 Wait #N($04), then create #R$6949(wave #N$01) at height #N$00.
M $6EA0,$08 Decrease *#R$81E4 and loop back to #R$6E94 until it's zero.
  $6EA0,$02
W $6EA2,$02
  $6EA4,$02
W $6EA6,$02
M $6EA8,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $6EA8,$02
W $6EAA,$02
W $6EAC,$02
  $6EAE,$03 Wait #N($0A), then create #R$69A3(wave #N$09) at random heights.
  $6EB1,$03 Wait #N($04), then create #R$69D9(wave #N$0F) at height #N$00.
  $6EB4,$03 Wait #N($06), then create #R$6949(wave #N$01) at height #N$00.
  $6EB7,$03 Wait #N($08), then create #R$69D9(wave #N$0F) at height #N$00.
M $6EBA,$08 Decrease *#R$81E4 and loop back to #R$6EAE until it's zero.
  $6EBA,$02
W $6EBC,$02
  $6EBE,$02
W $6EC0,$02
M $6EC2,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $6EC2,$02
W $6EC4,$02
W $6EC6,$02
  $6EC8,$03 Wait #N($04), then create #R$6943(wave #N$00) at height #N$18.
  $6ECB,$03 Wait #N($0C), then create #R$6953(wave #N$02) at height #N$00.
  $6ECE,$03 Wait #N($06), then create #R$69D9(wave #N$0F) at height #N$00.
M $6ED1,$08 Decrease *#R$81E4 and loop back to #R$6EC8 until it's zero.
  $6ED1,$02
W $6ED3,$02
  $6ED5,$02
W $6ED7,$02
  $6ED9,$02 Wait #N($13), then stop the landscape scrolling.
  $6EDB,$02 Wait #N($01), then freeze the landscape.
  $6EDD,$02 Remove the first enemy.
  $6EDF,$03 Wait #N($07), then create #R$6A5D(wave #N$1C) at height #N$00.
N $6EE2 Wait for the enemies to go, but not for ever.
M $6EE2,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $6EE2,$02
W $6EE4,$02
W $6EE6,$02
  $6EE8,$02 Wait #N($05), then test if there are any enemies left.
M $6EEA,$04 Jump to #R$6EF4 if there are.
  $6EEA,$02
W $6EEC,$02
M $6EEE,$06 There aren't any, so make this the last attempt.
  $6EEE,$02
W $6EF0,$02
W $6EF2,$02
M $6EF4,$08 Decrease *#R$81E4 and loop back to #R$6EE8 until it's zero.
  $6EF4,$02
W $6EF6,$02
  $6EF8,$02
W $6EFA,$02
  $6EFC,$02 Wait #N($06), then complete the level.
  $6EFE,$02 Do nothing else while the level finishes.
N $6F00 Level #N$0B.
M $6F00,$06 Repeat the next part #N$03 times, using *#R$81E4.
  $6F00,$02
W $6F02,$02
W $6F04,$02
  $6F06,$03 Wait #N($04), then create #R$69A3(wave #N$09) at random heights.
M $6F09,$08 Decrease *#R$81E4 and loop back to #R$6F06 until it's zero.
  $6F09,$02
W $6F0B,$02
  $6F0D,$02
W $6F0F,$02
M $6F11,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $6F11,$02
W $6F13,$02
W $6F15,$02
  $6F17,$03 Wait #N($10), then create #R$6A33(wave #N$19) at height #N$30.
M $6F1A,$08 Decrease *#R$81E4 and loop back to #R$6F17 until it's zero.
  $6F1A,$02
W $6F1C,$02
  $6F1E,$02
W $6F20,$02
  $6F22,$03 Wait #N($0A), then create #R$69CD(wave #N$0D) at height #N$40.
M $6F25,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $6F25,$02
W $6F27,$02
W $6F29,$02
  $6F2B,$03 Wait #N($08), then create #R$69CD(wave #N$0D) at height #N$40.
  $6F2E,$03 Wait #N($10), then create #R$6A4F(wave #N$1B) at height #N$40.
  $6F31,$03 Wait #N($08), then create #R$6969(wave #N$04) at height #N$80.
  $6F34,$03 Wait #N($04), then create #R$6A1B(wave #N$17) at height #N$00.
  $6F37,$03 Wait #N($04), then create #R$69A3(wave #N$09) at random heights.
  $6F3A,$03 Wait #N($08), then create #R$695D(wave #N$03) at height #N$00.
  $6F3D,$03 Wait #N($08), then create #R$6A4F(wave #N$1B) at height #N$40.
  $6F40,$03 Wait #N($08), then create #R$69CD(wave #N$0D) at height #N$40.
  $6F43,$03 Wait #N($0C), then create #R$6A1B(wave #N$17) at height #N$00.
  $6F46,$03 Wait #N($04), then create #R$6969(wave #N$04) at height #N$80.
  $6F49,$03 Wait #N($08), then create #R$69CD(wave #N$0D) at height #N$40.
M $6F4C,$08 Decrease *#R$81E4 and loop back to #R$6F2B until it's zero.
  $6F4C,$02
W $6F4E,$02
  $6F50,$02
W $6F52,$02
  $6F54,$03 Wait #N($0A), then create #R$695D(wave #N$03) at height #N$00.
  $6F57,$03 Wait #N($10), then create #R$695D(wave #N$03) at height #N$00.
  $6F5A,$03 Wait #N($14), then create #R$69CD(wave #N$0D) at height #N$40.
  $6F5D,$03 Wait #N($08), then create #R$69CD(wave #N$0D) at height #N$40.
  $6F60,$02 Wait #N($34), then stop the landscape scrolling.
  $6F62,$02 Wait #N($01), then freeze the landscape.
M $6F64,$06 Repeat the next part #N$08 times, using *#R$81E4.
  $6F64,$02
W $6F66,$02
W $6F68,$02
  $6F6A,$03 Wait #N($04), then create #R$6A4F(wave #N$1B) at height #N$40.
M $6F6D,$08 Decrease *#R$81E4 and loop back to #R$6F6A until it's zero.
  $6F6D,$02
W $6F6F,$02
  $6F71,$02
W $6F73,$02
N $6F75 Wait for the enemies to go, but not for ever.
M $6F75,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $6F75,$02
W $6F77,$02
W $6F79,$02
  $6F7B,$02 Wait #N($05), then test if there are any enemies left.
M $6F7D,$04 Jump to #R$6F87 if there are.
  $6F7D,$02
W $6F7F,$02
M $6F81,$06 There aren't any, so make this the last attempt.
  $6F81,$02
W $6F83,$02
W $6F85,$02
M $6F87,$08 Decrease *#R$81E4 and loop back to #R$6F7B until it's zero.
  $6F87,$02
W $6F89,$02
  $6F8B,$02
W $6F8D,$02
N $6F8F Wait for the enemies to go, but not for ever.
M $6F8F,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $6F8F,$02
W $6F91,$02
W $6F93,$02
  $6F95,$02 Wait #N($05), then test if there are any enemies left.
M $6F97,$04 Jump to #R$6FA1 if there are.
  $6F97,$02
W $6F99,$02
M $6F9B,$06 There aren't any, so make this the last attempt.
  $6F9B,$02
W $6F9D,$02
W $6F9F,$02
M $6FA1,$08 Decrease *#R$81E4 and loop back to #R$6F95 until it's zero.
  $6FA1,$02
W $6FA3,$02
  $6FA5,$02
W $6FA7,$02
  $6FA9,$03 Wait #N($01), then create #R$69AD(wave #N$0A) at height #N$00.
N $6FAC Wait for the enemies to go, but not for ever.
M $6FAC,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $6FAC,$02
W $6FAE,$02
W $6FB0,$02
  $6FB2,$02 Wait #N($05), then test if there are any enemies left.
M $6FB4,$04 Jump to #R$6FBE if there are.
  $6FB4,$02
W $6FB6,$02
M $6FB8,$06 There aren't any, so make this the last attempt.
  $6FB8,$02
W $6FBA,$02
W $6FBC,$02
M $6FBE,$08 Decrease *#R$81E4 and loop back to #R$6FB2 until it's zero.
  $6FBE,$02
W $6FC0,$02
  $6FC2,$02
W $6FC4,$02
  $6FC6,$02 Wait #N($06), then complete the level.
  $6FC8,$02 Do nothing else while the level finishes.
N $6FCA Level #N$05.
  $6FCA,$03 Wait #N($04), then create #R$69BB(wave #N$0B) at random heights.
M $6FCD,$06 Repeat the next part #N$03 times, using *#R$81E4.
  $6FCD,$02
W $6FCF,$02
W $6FD1,$02
  $6FD3,$03 Wait #N($0C), then create #R$6A33(wave #N$19) at height #N$18.
  $6FD6,$03 Wait #N($10), then create #R$69A3(wave #N$09) at random heights.
  $6FD9,$03 Wait #N($0C), then create #R$6A33(wave #N$19) at height #N$68.
  $6FDC,$03 Wait #N($10), then create #R$69A3(wave #N$09) at random heights.
M $6FDF,$08 Decrease *#R$81E4 and loop back to #R$6FD3 until it's zero.
  $6FDF,$02
W $6FE1,$02
  $6FE3,$02
W $6FE5,$02
M $6FE7,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $6FE7,$02
W $6FE9,$02
W $6FEB,$02
  $6FED,$03 Wait #N($08), then create #R$69BB(wave #N$0B) at random heights.
  $6FF0,$03 Wait #N($08), then create #R$69A3(wave #N$09) at random heights.
M $6FF3,$08 Decrease *#R$81E4 and loop back to #R$6FED until it's zero.
  $6FF3,$02
W $6FF5,$02
  $6FF7,$02
W $6FF9,$02
  $6FFB,$02 Save a restart point.
M $6FFD,$06 Repeat the next part #N$06 times, using *#R$81E4.
  $6FFD,$02
W $6FFF,$02
W $7001,$02
  $7003,$03 Wait #N($10), then create #R$6973(wave #N$05) at height #N$00.
  $7006,$03 Wait #N($10), then create #R$6A0F(wave #N$16) at height #N$00.
  $7009,$03 Wait #N($0C), then create #R$695D(wave #N$03) at height #N$00.
M $700C,$08 Decrease *#R$81E4 and loop back to #R$7003 until it's zero.
  $700C,$02
W $700E,$02
  $7010,$02
W $7012,$02
M $7014,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $7014,$02
W $7016,$02
W $7018,$02
  $701A,$03 Wait #N($0C), then create #R$6A4F(wave #N$1B) at height #N$68.
  $701D,$03 Wait #N($0C), then create #R$69BB(wave #N$0B) at random heights.
M $7020,$08 Decrease *#R$81E4 and loop back to #R$701A until it's zero.
  $7020,$02
W $7022,$02
  $7024,$02
W $7026,$02
N $7028 Wait for the enemies to go, but not for ever.
M $7028,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $7028,$02
W $702A,$02
W $702C,$02
  $702E,$02 Wait #N($05), then test if there are any enemies left.
M $7030,$04 Jump to #R$703A if there are.
  $7030,$02
W $7032,$02
M $7034,$06 There aren't any, so make this the last attempt.
  $7034,$02
W $7036,$02
W $7038,$02
M $703A,$08 Decrease *#R$81E4 and loop back to #R$702E until it's zero.
  $703A,$02
W $703C,$02
  $703E,$02
W $7040,$02
  $7042,$03 Wait #N($04), then create #R$69A3(wave #N$09) at random heights.
  $7045,$02 Wait #N($0C), then remove the first enemy.
  $7047,$03 Wait #N($01), then create #R$69EB(wave #N$11) at height #N$40.
N $704A Wait for the enemies to go, but not for ever.
M $704A,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $704A,$02
W $704C,$02
W $704E,$02
  $7050,$02 Wait #N($05), then test if there are any enemies left.
M $7052,$04 Jump to #R$705C if there are.
  $7052,$02
W $7054,$02
M $7056,$06 There aren't any, so make this the last attempt.
  $7056,$02
W $7058,$02
W $705A,$02
M $705C,$08 Decrease *#R$81E4 and loop back to #R$7050 until it's zero.
  $705C,$02
W $705E,$02
  $7060,$02
W $7062,$02
  $7064,$02 Wait #N($06), then complete the level.
  $7066,$02 Do nothing else while the level finishes.
N $7068 Level #N$06.
  $7068,$03 Wait #N($01), then create #R$6A33(wave #N$19) at height #N$18.
M $706B,$06 Repeat the next part #N$03 times, using *#R$81E4.
  $706B,$02
W $706D,$02
W $706F,$02
  $7071,$03 Wait #N($10), then create #R$6A33(wave #N$19) at height #N$20.
  $7074,$03 Wait #N($10), then create #R$698B(wave #N$07) at height #N$28.
M $7077,$08 Decrease *#R$81E4 and loop back to #R$7071 until it's zero.
  $7077,$02
W $7079,$02
  $707B,$02
W $707D,$02
M $707F,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $707F,$02
W $7081,$02
W $7083,$02
  $7085,$03 Wait #N($04), then create #R$6943(wave #N$00) at height #N$08.
M $7088,$08 Decrease *#R$81E4 and loop back to #R$7085 until it's zero.
  $7088,$02
W $708A,$02
  $708C,$02
W $708E,$02
M $7090,$06 Repeat the next part #N$0A times, using *#R$81E4.
  $7090,$02
W $7092,$02
W $7094,$02
  $7096,$03 Wait #N($0C), then create #R$6969(wave #N$04) at height #N$80.
  $7099,$03 Wait #N($04), then create #R$6943(wave #N$00) at height #N$10.
  $709C,$03 Wait #N($02), then create #R$6943(wave #N$00) at height #N$08.
M $709F,$08 Decrease *#R$81E4 and loop back to #R$7096 until it's zero.
  $709F,$02
W $70A1,$02
  $70A3,$02
W $70A5,$02
  $70A7,$02 Save a restart point.
M $70A9,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $70A9,$02
W $70AB,$02
W $70AD,$02
  $70AF,$03 Wait #N($10), then create #R$697D(wave #N$06) at height #N$10.
  $70B2,$03 Wait #N($10), then create #R$6997(wave #N$08) at height #N$18.
  $70B5,$03 Wait #N($0C), then create #R$6997(wave #N$08) at height #N$08.
M $70B8,$08 Decrease *#R$81E4 and loop back to #R$70AF until it's zero.
  $70B8,$02
W $70BA,$02
  $70BC,$02
W $70BE,$02
M $70C0,$06 Repeat the next part #N$06 times, using *#R$81E4.
  $70C0,$02
W $70C2,$02
W $70C4,$02
  $70C6,$03 Wait #N($04), then create #R$6A4F(wave #N$1B) at height #N$30.
M $70C9,$08 Decrease *#R$81E4 and loop back to #R$70C6 until it's zero.
  $70C9,$02
W $70CB,$02
  $70CD,$02
W $70CF,$02
  $70D1,$02 Wait #N($17), then stop the landscape scrolling.
  $70D3,$02 Wait #N($01), then freeze the landscape.
  $70D5,$03 Wait #N($07), then create #R$6A03(wave #N$14) at height #N$20.
N $70D8 Wait for the enemies to go, but not for ever.
M $70D8,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $70D8,$02
W $70DA,$02
W $70DC,$02
  $70DE,$02 Wait #N($05), then test if there are any enemies left.
M $70E0,$04 Jump to #R$70EA if there are.
  $70E0,$02
W $70E2,$02
M $70E4,$06 There aren't any, so make this the last attempt.
  $70E4,$02
W $70E6,$02
W $70E8,$02
M $70EA,$08 Decrease *#R$81E4 and loop back to #R$70DE until it's zero.
  $70EA,$02
W $70EC,$02
  $70EE,$02
W $70F0,$02
  $70F2,$02 Wait #N($06), then complete the level.
  $70F4,$02 Do nothing else while the level finishes.
N $70F6 Level #N$07.
  $70F6,$03 Wait #N($04), then create #R$6A0F(wave #N$16) at height #N$00.
M $70F9,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $70F9,$02
W $70FB,$02
W $70FD,$02
  $70FF,$03 Wait #N($08), then create #R$6A4F(wave #N$1B) at height #N$58.
  $7102,$03 Wait #N($0C), then create #R$6969(wave #N$04) at height #N$80.
M $7105,$08 Decrease *#R$81E4 and loop back to #R$70FF until it's zero.
  $7105,$02
W $7107,$02
  $7109,$02
W $710B,$02
M $710D,$06 Repeat the next part #N$02 times, using *#R$81E4.
  $710D,$02
W $710F,$02
W $7111,$02
  $7113,$03 Wait #N($08), then create #R$69A3(wave #N$09) at random heights.
  $7116,$03 Wait #N($0C), then create #R$6A33(wave #N$19) at height #N$78.
  $7119,$03 Wait #N($0C), then create #R$6A33(wave #N$19) at height #N$10.
M $711C,$08 Decrease *#R$81E4 and loop back to #R$7113 until it's zero.
  $711C,$02
W $711E,$02
  $7120,$02
W $7122,$02
  $7124,$02 Save a restart point.
M $7126,$06 Repeat the next part #N$06 times, using *#R$81E4.
  $7126,$02
W $7128,$02
W $712A,$02
  $712C,$03 Wait #N($10), then create #R$6953(wave #N$02) at height #N$40.
  $712F,$03 Wait #N($10), then create #R$6A33(wave #N$19) at height #N$30.
  $7132,$03 Wait #N($0C), then create #R$69A3(wave #N$09) at random heights.
  $7135,$03 Wait #N($0C), then create #R$698B(wave #N$07) at height #N$20.
M $7138,$08 Decrease *#R$81E4 and loop back to #R$712C until it's zero.
  $7138,$02
W $713A,$02
  $713C,$02
W $713E,$02
M $7140,$06 Repeat the next part #N$03 times, using *#R$81E4.
  $7140,$02
W $7142,$02
W $7144,$02
  $7146,$03 Wait #N($0E), then create #R$6A27(wave #N$18) at height #N$00.
  $7149,$03 Wait #N($08), then create #R$6949(wave #N$01) at height #N$00.
  $714C,$03 Wait #N($07), then create #R$6A33(wave #N$19) at height #N$00.
M $714F,$08 Decrease *#R$81E4 and loop back to #R$7146 until it's zero.
  $714F,$02
W $7151,$02
  $7153,$02
W $7155,$02
  $7157,$03 Wait #N($15), then create #R$695D(wave #N$03) at height #N$00.
  $715A,$02 Wait #N($01), then stop the landscape scrolling.
  $715C,$02 Wait #N($01), then freeze the landscape.
  $715E,$02 Wait #N($08), then remove the first enemy.
  $7160,$03 Wait #N($01), then create #R$6A09(wave #N$15) at height #N$30.
N $7163 Wait for the enemies to go, but not for ever.
M $7163,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $7163,$02
W $7165,$02
W $7167,$02
  $7169,$02 Wait #N($05), then test if there are any enemies left.
M $716B,$04 Jump to #R$7175 if there are.
  $716B,$02
W $716D,$02
M $716F,$06 There aren't any, so make this the last attempt.
  $716F,$02
W $7171,$02
W $7173,$02
M $7175,$08 Decrease *#R$81E4 and loop back to #R$7169 until it's zero.
  $7175,$02
W $7177,$02
  $7179,$02
W $717B,$02
  $717D,$02 Wait #N($06), then complete the level.
  $717F,$02 Do nothing else while the level finishes.
N $7181 Level #N$08.
  $7181,$03 Wait #N($04), then create #R$697D(wave #N$06) at height #N$60.
M $7184,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $7184,$02
W $7186,$02
W $7188,$02
  $718A,$03 Wait #N($08), then create #R$69A3(wave #N$09) at random heights.
  $718D,$03 Wait #N($0C), then create #R$6969(wave #N$04) at height #N$80.
M $7190,$08 Decrease *#R$81E4 and loop back to #R$718A until it's zero.
  $7190,$02
W $7192,$02
  $7194,$02
W $7196,$02
M $7198,$06 Repeat the next part #N$02 times, using *#R$81E4.
  $7198,$02
W $719A,$02
W $719C,$02
  $719E,$03 Wait #N($08), then create #R$69A3(wave #N$09) at random heights.
  $71A1,$03 Wait #N($0C), then create #R$6997(wave #N$08) at height #N$0C.
  $71A4,$03 Wait #N($0C), then create #R$6997(wave #N$08) at height #N$20.
M $71A7,$08 Decrease *#R$81E4 and loop back to #R$719E until it's zero.
  $71A7,$02
W $71A9,$02
  $71AB,$02
W $71AD,$02
M $71AF,$06 Repeat the next part #N$06 times, using *#R$81E4.
  $71AF,$02
W $71B1,$02
W $71B3,$02
  $71B5,$03 Wait #N($10), then create #R$6997(wave #N$08) at height #N$08.
  $71B8,$02 Save a restart point.
  $71BA,$03 Wait #N($10), then create #R$6A33(wave #N$19) at height #N$58.
  $71BD,$03 Wait #N($06), then create #R$6943(wave #N$00) at height #N$20.
  $71C0,$03 Wait #N($06), then create #R$6943(wave #N$00) at height #N$18.
  $71C3,$03 Wait #N($0C), then create #R$6997(wave #N$08) at height #N$20.
M $71C6,$08 Decrease *#R$81E4 and loop back to #R$71B5 until it's zero.
  $71C6,$02
W $71C8,$02
  $71CA,$02
W $71CC,$02
  $71CE,$03 Wait #N($10), then create #R$697D(wave #N$06) at height #N$48.
M $71D1,$06 Repeat the next part #N$03 times, using *#R$81E4.
  $71D1,$02
W $71D3,$02
W $71D5,$02
  $71D7,$03 Wait #N($07), then create #R$6949(wave #N$01) at height #N$00.
  $71DA,$03 Wait #N($07), then create #R$6949(wave #N$01) at height #N$00.
  $71DD,$03 Wait #N($07), then create #R$6949(wave #N$01) at height #N$00.
  $71E0,$03 Wait #N($08), then create #R$6A0F(wave #N$16) at height #N$00.
M $71E3,$08 Decrease *#R$81E4 and loop back to #R$71D7 until it's zero.
  $71E3,$02
W $71E5,$02
  $71E7,$02
W $71E9,$02
  $71EB,$02 Wait #N($0D), then stop the landscape scrolling.
  $71ED,$02 Wait #N($01), then freeze the landscape.
  $71EF,$02 Wait #N($06), then remove the first enemy.
  $71F1,$03 Wait #N($01), then create #R$6A03(wave #N$14) at height #N$10.
N $71F4 Wait for the enemies to go, but not for ever.
M $71F4,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $71F4,$02
W $71F6,$02
W $71F8,$02
  $71FA,$02 Wait #N($05), then test if there are any enemies left.
M $71FC,$04 Jump to #R$7206 if there are.
  $71FC,$02
W $71FE,$02
M $7200,$06 There aren't any, so make this the last attempt.
  $7200,$02
W $7202,$02
W $7204,$02
M $7206,$08 Decrease *#R$81E4 and loop back to #R$71FA until it's zero.
  $7206,$02
W $7208,$02
  $720A,$02
W $720C,$02
  $720E,$02 Wait #N($06), then complete the level.
  $7210,$02 Do nothing else while the level finishes.
N $7212 Level #N$0A.
  $7212,$03 Wait #N($04), then create #R$6943(wave #N$00) at height #N$30.
M $7215,$06 Repeat the next part #N$02 times, using *#R$81E4.
  $7215,$02
W $7217,$02
W $7219,$02
  $721B,$03 Wait #N($08), then create #R$6A27(wave #N$18) at height #N$00.
  $721E,$03 Wait #N($10), then create #R$6953(wave #N$02) at height #N$00.
M $7221,$08 Decrease *#R$81E4 and loop back to #R$721B until it's zero.
  $7221,$02
W $7223,$02
  $7225,$02
W $7227,$02
M $7229,$06 Repeat the next part #N$06 times, using *#R$81E4.
  $7229,$02
W $722B,$02
W $722D,$02
  $722F,$03 Wait #N($04), then create #R$6949(wave #N$01) at height #N$00.
  $7232,$03 Wait #N($08), then create #R$6A1B(wave #N$17) at height #N$00.
  $7235,$03 Wait #N($04), then create #R$6949(wave #N$01) at height #N$00.
  $7238,$03 Wait #N($08), then create #R$6969(wave #N$04) at height #N$80.
M $723B,$08 Decrease *#R$81E4 and loop back to #R$722F until it's zero.
  $723B,$02
W $723D,$02
  $723F,$02
W $7241,$02
M $7243,$06 Repeat the next part #N$04 times, using *#R$81E4.
  $7243,$02
W $7245,$02
W $7247,$02
  $7249,$03 Wait #N($04), then create #R$6949(wave #N$01) at height #N$00.
  $724C,$03 Wait #N($04), then create #R$6A4F(wave #N$1B) at height #N$30.
  $724F,$03 Wait #N($04), then create #R$69A3(wave #N$09) at random heights.
M $7252,$08 Decrease *#R$81E4 and loop back to #R$7249 until it's zero.
  $7252,$02
W $7254,$02
  $7256,$02
W $7258,$02
  $725A,$02 Save a restart point.
M $725C,$06 Repeat the next part #N$08 times, using *#R$81E4.
  $725C,$02
W $725E,$02
W $7260,$02
  $7262,$03 Wait #N($08), then create #R$6A1B(wave #N$17) at height #N$00.
  $7265,$03 Wait #N($08), then create #R$6A4F(wave #N$1B) at height #N$48.
  $7268,$03 Wait #N($08), then create #R$6997(wave #N$08) at height #N$30.
  $726B,$03 Wait #N($08), then create #R$69A3(wave #N$09) at random heights.
  $726E,$03 Wait #N($08), then create #R$6997(wave #N$08) at height #N$20.
M $7271,$08 Decrease *#R$81E4 and loop back to #R$7262 until it's zero.
  $7271,$02
W $7273,$02
  $7275,$02
W $7277,$02
  $7279,$02 Wait #N($10), then stop the landscape scrolling.
  $727B,$02 Wait #N($01), then freeze the landscape.
  $727D,$03 Wait #N($01), then create #R$69A3(wave #N$09) at random heights.
  $7280,$03 Wait #N($08), then create #R$6A1B(wave #N$17) at height #N$00.
  $7283,$02 Wait #N($08), then remove the first enemy.
  $7285,$03 Wait #N($02), then create #R$6A03(wave #N$14) at height #N$20.
  $7288,$03 Wait #N($06), then create #R$6A4F(wave #N$1B) at height #N$40.
N $728B Wait for the enemies to go, but not for ever.
M $728B,$06 Allow up to #N$3C attempts for the enemies to be cleared from the
. screen, using *#R$81E4.
  $728B,$02
W $728D,$02
W $728F,$02
  $7291,$02 Wait #N($05), then test if there are any enemies left.
M $7293,$04 Jump to #R$729D if there are.
  $7293,$02
W $7295,$02
M $7297,$06 There aren't any, so make this the last attempt.
  $7297,$02
W $7299,$02
W $729B,$02
M $729D,$08 Decrease *#R$81E4 and loop back to #R$7291 until it's zero.
  $729D,$02
W $729F,$02
  $72A1,$02
W $72A3,$02
  $72A5,$02 Wait #N($06), then complete the level.
  $72A7,$02 Do nothing else while the level finishes.

b $72A9 Landscape Colours
@ $72A9 label=Data_LandscapeColours
D $72A9 Seven sets of eight colours for the landscape. The colour is in the
. PAPER bits, and is moved to the INK when it's drawn.
  $72A9,$38,$08

b $72E1 Landscape Layout Pointers
@ $72E1 label=Table_LandscapeLayouts
D $72E1 The address of each layout in #R$732F.
W $72E1,$4E,$02

b $732F Landscape Layouts
@ $732F label=Data_LandscapeLayouts
D $732F The order in which to draw the pieces of each landscape.
. #TABLE(default,centre,left)
. { =h Byte | =h Meaning }
. { #N$00-#N$7F | Draw a piece from #R$7514 }
. { #N$80 | Use the layout in the next byte, then carry on }
. { #N$C0-#N$C7 | Choose a set of colours from #R$72A9 }
. { #N$E0-#N$EF | Choose which optional parts of the pieces to draw }
. { #N$FF | The end of the layout }
. TABLE#
. There are four options for the parts (#N$00 to #N$03), with a bit for each.
N $732F Layouts #N$00 and #N$01 (used by level #N$00).
  $732F,$01 Choose #R$72B9(colour set #N$02).
  $7330,$01 Choose option #N$00.
  $7331,$02 Use #R$745B(layout #N$20).
  $7333,$02 Use #R$7464(layout #N$21).
  $7335,$01 Choose option #N$01.
  $7336,$02 Use #R$745B(layout #N$20).
  $7338,$02 Use #R$746D(layout #N$22).
N $733A The layout above carries on into this one.
N $733A Layouts #N($02), #N($05), #N$09 and #N$0D (used by levels #N($01),
. #N$05 and #N$09).
  $733A,$02,$01 Draw #R$7514(piece #N$00) #N$02 times.
  $733C,$01 Terminator.
N $733D Layout #N$03 (used by level #N$02).
  $733D,$01 Choose option #N$00.
  $733E,$01 Choose #R$72A9(colour set #N$00).
  $733F,$02 Use #R$7401(layout #N$11).
  $7341,$01 Choose option #N$01.
  $7342,$02 Use #R$740A(layout #N$12).
  $7344,$02 Use #R$741C(layout #N$14).
  $7346,$02 Use #R$740A(layout #N$12).
  $7348,$02 Use #R$7413(layout #N$13).
  $734A,$02 Use #R$740A(layout #N$12).
  $734C,$02 Use #R$741C(layout #N$14).
  $734E,$02 Use #R$7413(layout #N$13).
  $7350,$01 Terminator.
N $7351 Layout #N$04 (used by level #N$03).
  $7351,$01 Choose #R$72B1(colour set #N$01).
  $7352,$01 Choose option #N$00.
  $7353,$02 Use #R$7440(layout #N$18).
  $7355,$02 Use #R$7449(layout #N$19).
  $7357,$02 Use #R$7452(layout #N$1A).
  $7359,$02 Use #R$7449(layout #N$19).
  $735B,$02 Use #R$7452(layout #N$1A).
  $735D,$02 Use #R$7440(layout #N$18).
  $735F,$02 Use #R$7452(layout #N$1A).
  $7361,$02 Use #R$7449(layout #N$19).
  $7363,$01 Terminator.
N $7364 Layout #N$06 (used by level #N$04).
  $7364,$01 Choose #R$72B1(colour set #N$01).
  $7365,$01 Draw #R$7514(piece #N$00).
  $7366,$01 Choose option #N$00.
  $7367,$02 Use #R$742E(layout #N$16).
  $7369,$02 Use #R$7437(layout #N$17).
  $736B,$01 Choose option #N$01.
  $736C,$02 Use #R$7437(layout #N$17).
  $736E,$01 Choose option #N$02.
  $736F,$02 Use #R$742E(layout #N$16).
  $7371,$02 Use #R$7437(layout #N$17).
  $7373,$01 Terminator.
N $7374 Layouts #N$07 and #N$08 (used by level #N$0B).
  $7374,$01 Choose option #N$00.
  $7375,$01 Choose #R$72D9(colour set #N$06).
  $7376,$03,$01 Draw #R$7514(piece #N$00) #N$03 times.
  $7379,$01 Draw #R$7729(piece #N$33).
  $737A,$01 Draw #R$7746(piece #N$35).
  $737B,$01 Draw #R$7729(piece #N$33).
  $737C,$02,$01 Draw #R$7739(piece #N$34) #N$02 times.
  $737E,$01 Draw #R$7746(piece #N$35).
  $737F,$01 Draw #R$7773(piece #N$3A).
  $7380,$01 Draw #R$7766(piece #N$39).
  $7381,$01 Draw #R$7753(piece #N$38).
  $7382,$01 Draw #R$7766(piece #N$39).
  $7383,$03,$01 Draw #R$7773(piece #N$3A) #N$03 times.
  $7386,$01 Draw #R$7766(piece #N$39).
  $7387,$01 Draw #R$7729(piece #N$33).
  $7388,$01 Draw #R$7739(piece #N$34).
  $7389,$01 Draw #R$7746(piece #N$35).
  $738A,$01 Draw #R$7753(piece #N$38).
  $738B,$01 Draw #R$7766(piece #N$39).
  $738C,$01 Draw #R$7753(piece #N$38).
  $738D,$01 Draw #R$7766(piece #N$39).
  $738E,$01 Draw #R$7753(piece #N$38).
  $738F,$02,$01 Draw #R$7773(piece #N$3A) #N$02 times.
  $7391,$01 Draw #R$7766(piece #N$39).
  $7392,$01 Draw #R$7729(piece #N$33).
  $7393,$01 Draw #R$7746(piece #N$35).
  $7394,$01 Draw #R$7766(piece #N$39).
  $7395,$01 Draw #R$7729(piece #N$33).
  $7396,$02,$01 Draw #R$7739(piece #N$34) #N$02 times.
  $7398,$01 Draw #R$7746(piece #N$35).
  $7399,$01 Choose option #N$03.
  $739A,$01 Draw #R$7729(piece #N$33).
  $739B,$01 Terminator.
N $739C Layout #N$0A (used by level #N$06).
  $739C,$01 Choose option #N$00.
  $739D,$01 Choose #R$72C9(colour set #N$04).
  $739E,$01 Draw #R$7514(piece #N$00).
  $739F,$02 Use #R$7476(layout #N$23).
  $73A1,$02 Use #R$7491(layout #N$26).
  $73A3,$02 Use #R$747F(layout #N$24).
  $73A5,$02 Use #R$7488(layout #N$25).
  $73A7,$02 Use #R$7476(layout #N$23).
  $73A9,$01 Terminator.
N $73AA Layout #N$0B (used by level #N$07).
  $73AA,$01 Choose option #N$03.
  $73AB,$01 Choose #R$72C1(colour set #N$03).
  $73AC,$02 Use #R$741C(layout #N$14).
  $73AE,$02 Use #R$7413(layout #N$13).
  $73B0,$01 Choose #R$72B9(colour set #N$02).
  $73B1,$01 Choose option #N$02.
  $73B2,$02 Use #R$746D(layout #N$22).
  $73B4,$01 Choose #R$72C1(colour set #N$03).
  $73B5,$01 Choose option #N$01.
  $73B6,$02 Use #R$741C(layout #N$14).
  $73B8,$01 Choose #R$72B9(colour set #N$02).
  $73B9,$01 Choose option #N$03.
  $73BA,$02 Use #R$745B(layout #N$20).
  $73BC,$01 Terminator.
N $73BD Layout #N$0C (used by level #N$08).
  $73BD,$01 Choose option #N$03.
  $73BE,$01 Choose #R$72C1(colour set #N$03).
  $73BF,$02 Use #R$741C(layout #N$14).
  $73C1,$02 Use #R$7413(layout #N$13).
  $73C3,$01 Choose #R$72B1(colour set #N$01).
  $73C4,$01 Choose option #N$01.
  $73C5,$02 Use #R$742E(layout #N$16).
  $73C7,$01 Choose #R$72C1(colour set #N$03).
  $73C8,$02 Use #R$741C(layout #N$14).
  $73CA,$01 Choose #R$72B1(colour set #N$01).
  $73CB,$01 Choose option #N$02.
  $73CC,$02 Use #R$7437(layout #N$17).
  $73CE,$01 Terminator.
N $73CF Layout #N$0E (used by level #N$0A).
  $73CF,$01 Choose option #N$01.
  $73D0,$01 Choose #R$72B1(colour set #N$01).
  $73D1,$01 Draw #R$7514(piece #N$00).
  $73D2,$02 Use #R$747F(layout #N$24).
  $73D4,$02 Use #R$7488(layout #N$25).
  $73D6,$02 Use #R$7476(layout #N$23).
  $73D8,$02 Use #R$7488(layout #N$25).
  $73DA,$02 Use #R$7491(layout #N$26).
  $73DC,$01 Terminator.
N $73DD Layout #N$0F (not used).
  $73DD,$01 Choose option #N$00.
  $73DE,$01 Choose #R$72D1(colour set #N$05).
  $73DF,$01 Draw #R$7514(piece #N$00).
  $73E0,$01 Draw #R$7729(piece #N$2D).
  $73E1,$01 Draw #R$7729(piece #N$2E).
  $73E2,$01 Draw #R$7729(piece #N$2F).
  $73E3,$01 Draw #R$7729(piece #N$30).
  $73E4,$01 Draw #R$7729(piece #N$31).
  $73E5,$01 Draw #R$7729(piece #N$32).
  $73E6,$01 Draw #R$7729(piece #N$33).
  $73E7,$01 Draw #R$7739(piece #N$34).
  $73E8,$01 Draw #R$7746(piece #N$35).
  $73E9,$01 Draw #R$7729(piece #N$2D).
  $73EA,$01 Draw #R$7753(piece #N$36).
  $73EB,$01 Draw #R$7753(piece #N$37).
  $73EC,$01 Draw #R$7729(piece #N$2F).
  $73ED,$01 Draw #R$7729(piece #N$33).
  $73EE,$01 Draw #R$7746(piece #N$35).
  $73EF,$02,$01 Draw #R$7753(piece #N$38) #N$02 times.
  $73F1,$01 Draw #R$7766(piece #N$39).
  $73F2,$01 Draw #R$7773(piece #N$3A).
  $73F3,$01 Draw #R$7729(piece #N$33).
  $73F4,$01 Draw #R$7746(piece #N$35).
  $73F5,$01 Draw piece #N($3B), which doesn't exist.
  $73F6,$01 Draw piece #N($3C), which doesn't exist.
  $73F7,$01 Terminator.
N $73F8 Layout #N$10 (not used).
  $73F8,$08,$01 Draw #R$7514(piece #N$00) #N$08 times.
  $7400,$01 Terminator.
N $7401 Layout #N$11 (used by layout #N$03).
  $7401,$01 Draw #R$7514(piece #N$00).
  $7402,$01 Draw #R$751C(piece #N$02).
  $7403,$01 Draw #R$7514(piece #N$00).
  $7404,$01 Draw #R$752A(piece #N$04).
  $7405,$02,$01 Draw #R$7514(piece #N$00) #N$02 times.
  $7407,$01 Draw #R$7531(piece #N$05).
  $7408,$01 Draw #R$7541(piece #N$06).
  $7409,$01 Terminator.
N $740A Layout #N$12 (used by layout #N$03).
  $740A,$01 Draw #R$7531(piece #N$05).
  $740B,$01 Draw #R$754B(piece #N$07).
  $740C,$02,$01 Draw #R$755B(piece #N$08) #N$02 times.
  $740E,$01 Draw #R$754B(piece #N$07).
  $740F,$01 Draw #R$755B(piece #N$08).
  $7410,$01 Draw #R$7541(piece #N$06).
  $7411,$01 Draw #R$7523(piece #N$03).
  $7412,$01 Terminator.
N $7413 Layout #N$13 (used by layouts #N($03), #N$0B and #N$0C).
  $7413,$01 Draw #R$7531(piece #N$05).
  $7414,$01 Draw #R$755B(piece #N$08).
  $7415,$01 Draw #R$7541(piece #N$06).
  $7416,$01 Draw #R$752A(piece #N$04).
  $7417,$01 Draw #R$7531(piece #N$05).
  $7418,$02,$01 Draw #R$754B(piece #N$07) #N$02 times.
  $741A,$01 Draw #R$7541(piece #N$06).
  $741B,$01 Terminator.
N $741C Layout #N$14 (used by layouts #N($03), #N$0B and #N$0C).
  $741C,$01 Draw #R$7523(piece #N$03).
  $741D,$01 Draw #R$7531(piece #N$05).
  $741E,$01 Draw #R$7541(piece #N$06).
  $741F,$01 Draw #R$7531(piece #N$05).
  $7420,$03,$01 Draw #R$755B(piece #N$08) #N$03 times.
  $7423,$01 Draw #R$7541(piece #N$06).
  $7424,$01 Terminator.
N $7425 Layout #N$15 (not used).
  $7425,$01 Draw #R$7531(piece #N$05).
  $7426,$01 Draw #R$755B(piece #N$08).
  $7427,$01 Draw #R$754B(piece #N$07).
  $7428,$01 Draw #R$7541(piece #N$06).
  $7429,$01 Draw #R$752A(piece #N$04).
  $742A,$01 Draw #R$7531(piece #N$05).
  $742B,$01 Draw #R$755B(piece #N$08).
  $742C,$01 Draw #R$7541(piece #N$06).
  $742D,$01 Terminator.
N $742E Layout #N$16 (used by layouts #N$06 and #N$0C).
  $742E,$01 Draw #R$756E(piece #N$09).
  $742F,$01 Draw #R$757B(piece #N$0A).
  $7430,$01 Draw #R$7514(piece #N$00).
  $7431,$01 Draw #R$756E(piece #N$09).
  $7432,$01 Draw #R$7585(piece #N$0B).
  $7433,$01 Draw #R$7592(piece #N$0C).
  $7434,$01 Draw #R$75A2(piece #N$0D).
  $7435,$01 Draw #R$757B(piece #N$0A).
  $7436,$01 Terminator.
N $7437 Layout #N$17 (used by layouts #N$06 and #N$0C).
  $7437,$01 Draw #R$756E(piece #N$09).
  $7438,$01 Draw #R$75A2(piece #N$0D).
  $7439,$01 Draw #R$7592(piece #N$0C).
  $743A,$01 Draw #R$7585(piece #N$0B).
  $743B,$01 Draw #R$757B(piece #N$0A).
  $743C,$01 Draw #R$75AF(piece #N$0E).
  $743D,$01 Draw #R$756E(piece #N$09).
  $743E,$01 Draw #R$757B(piece #N$0A).
  $743F,$01 Terminator.
N $7440 Layout #N$18 (used by layout #N$04).
  $7440,$01 Draw #R$75DF(piece #N$18).
  $7441,$01 Draw #R$75E6(piece #N$19).
  $7442,$01 Draw #R$7601(piece #N$1C).
  $7443,$01 Draw #R$75DF(piece #N$18).
  $7444,$01 Draw #R$75F7(piece #N$1B).
  $7445,$01 Draw #R$760E(piece #N$1D).
  $7446,$01 Draw #R$75D5(piece #N$17).
  $7447,$01 Draw #R$75ED(piece #N$1A).
  $7448,$01 Terminator.
N $7449 Layout #N$19 (used by layout #N$04).
  $7449,$01 Draw #R$760E(piece #N$1D).
  $744A,$01 Draw #R$7601(piece #N$1C).
  $744B,$01 Draw #R$75DF(piece #N$18).
  $744C,$01 Draw #R$75D5(piece #N$17).
  $744D,$01 Draw #R$75F7(piece #N$1B).
  $744E,$01 Draw #R$75D5(piece #N$17).
  $744F,$01 Draw #R$760E(piece #N$1D).
  $7450,$01 Draw #R$7601(piece #N$1C).
  $7451,$01 Terminator.
N $7452 Layout #N$1A (used by layout #N$04).
  $7452,$01 Draw #R$75C8(piece #N$16).
  $7453,$01 Draw #R$75D5(piece #N$17).
  $7454,$01 Draw #R$7601(piece #N$1C).
  $7455,$01 Draw #R$760E(piece #N$1D).
  $7456,$01 Draw #R$75C8(piece #N$16).
  $7457,$01 Draw #R$75ED(piece #N$1A).
  $7458,$01 Draw #R$75DF(piece #N$18).
  $7459,$01 Draw #R$7601(piece #N$1C).
  $745A,$01 Terminator.
N $745B Layouts #N$1B to #N$20 (used by layouts #N$01 and #N$0B).
  $745B,$01 Draw #R$7615(piece #N$1E).
  $745C,$01 Draw #R$762E(piece #N$1F).
  $745D,$01 Draw #R$76C8(piece #N$26).
  $745E,$01 Draw #R$7696(piece #N$24).
  $745F,$01 Draw #R$7683(piece #N$23).
  $7460,$01 Draw #R$76AC(piece #N$25).
  $7461,$02,$01 Draw #R$7670(piece #N$22) #N$02 times.
  $7463,$01 Terminator.
N $7464 Layout #N$21 (used by layout #N$01).
  $7464,$01 Draw #R$7660(piece #N$21).
  $7465,$01 Draw #R$76C8(piece #N$26).
  $7466,$01 Draw #R$7683(piece #N$23).
  $7467,$01 Draw #R$7696(piece #N$24).
  $7468,$01 Draw #R$7683(piece #N$23).
  $7469,$01 Draw #R$76AC(piece #N$25).
  $746A,$01 Draw #R$76C8(piece #N$26).
  $746B,$01 Draw #R$76AC(piece #N$25).
  $746C,$01 Terminator.
N $746D Layout #N$22 (used by layouts #N$01 and #N$0B).
  $746D,$01 Draw #R$7615(piece #N$1E).
  $746E,$01 Draw #R$7647(piece #N$20).
  $746F,$01 Draw #R$762E(piece #N$1F).
  $7470,$01 Draw #R$7670(piece #N$22).
  $7471,$01 Draw #R$7615(piece #N$1E).
  $7472,$02,$01 Draw #R$7647(piece #N$20) #N$02 times.
  $7474,$01 Draw #R$762E(piece #N$1F).
  $7475,$01 Terminator.
N $7476 Layout #N$23 (used by layouts #N$0A and #N$0E).
  $7476,$01 Draw #R$76DE(piece #N$27).
  $7477,$01 Draw #R$76F5(piece #N$29).
  $7478,$01 Draw #R$76EB(piece #N$28).
  $7479,$01 Draw #R$76DE(piece #N$27).
  $747A,$01 Draw #R$7702(piece #N$2A).
  $747B,$02,$01 Draw #R$771C(piece #N$2C) #N$02 times.
  $747D,$01 Draw #R$76EB(piece #N$28).
  $747E,$01 Terminator.
N $747F Layout #N$24 (used by layouts #N$0A and #N$0E).
  $747F,$01 Draw #R$76DE(piece #N$27).
  $7480,$01 Draw #R$7702(piece #N$2A).
  $7481,$01 Draw #R$76F5(piece #N$29).
  $7482,$01 Draw #R$770F(piece #N$2B).
  $7483,$01 Draw #R$771C(piece #N$2C).
  $7484,$02,$01 Draw #R$76F5(piece #N$29) #N$02 times.
  $7486,$01 Draw #R$771C(piece #N$2C).
  $7487,$01 Terminator.
N $7488 Layout #N$25 (used by layouts #N$0A and #N$0E).
  $7488,$01 Draw #R$7702(piece #N$2A).
  $7489,$01 Draw #R$76EB(piece #N$28).
  $748A,$01 Draw #R$76DE(piece #N$27).
  $748B,$01 Draw #R$770F(piece #N$2B).
  $748C,$02,$01 Draw #R$7702(piece #N$2A) #N$02 times.
  $748E,$01 Draw #R$770F(piece #N$2B).
  $748F,$01 Draw #R$76EB(piece #N$28).
  $7490,$01 Terminator.
N $7491 Layout #N$26 (used by layouts #N$0A and #N$0E).
  $7491,$01 Draw #R$7702(piece #N$2A).
  $7492,$01 Draw #R$771C(piece #N$2C).
  $7493,$01 Draw #R$76EB(piece #N$28).
  $7494,$01 Draw #R$76DE(piece #N$27).
  $7495,$01 Draw #R$76F5(piece #N$29).
  $7496,$01 Draw #R$771C(piece #N$2C).
  $7497,$01 Draw #R$770F(piece #N$2B).
  $7498,$01 Draw #R$771C(piece #N$2C).
  $7499,$01 Terminator.

b $749A Landscape Piece Pointers
@ $749A label=Table_LandscapePieces
D $749A The address of each piece in #R$7514.
W $749A,$7A,$02

b $7514 Landscape Pieces
@ $7514 label=Data_LandscapePieces
D $7514 Each piece is a list of blocks from #R$7821, ending with #N$FF. Three
. bytes give the row and any flipping, the column and when to draw it, and the
. block number. A first byte with bit 7 set draws a whole piece instead. Any
. which are only for some of the options depend on what the layout has chosen.
N $7514 Piece #N$00 (empty).
  $7514,$01 Terminator.
N $7515 Piece #N$01 (not used).
  $7515,$03 #R$7A90(Block #N$25) at row #N($0A), column #N$01.
  $7518,$03 #R$7A90(Block #N$25) at row #N($06), column #N$0A.
  $751B,$01 Terminator.
N $751C Piece #N$02.
  $751C,$03 #R$7AA5(Block #N$26) at row #N($00), column #N$06.
  $751F,$03 #R$7AC7(Block #N$27) at row #N($08), column #N$01.
  $7522,$01 Terminator.
N $7523 Piece #N$03.
  $7523,$03 #R$7AF2(Block #N$28) at row #N($05), column #N$05.
  $7526,$03 #R$7A90(Block #N$25) at row #N($0A), column #N$0B.
  $7529,$01 Terminator.
N $752A Piece #N$04.
  $752A,$03 #R$7B16(Block #N$29) at row #N($03), column #N$01.
  $752D,$03 #R$7AA5(Block #N$26) at row #N($09), column #N$07.
  $7530,$01 Terminator.
N $7531 Piece #N$05.
  $7531,$03 #R$7A12(Block #N$20) at row #N($0F), column #N$08.
  $7534,$03 #R$7AA5(Block #N$26) at row #N($04), column #N($01), for option
. #N$00.
  $7537,$03 #R$7AF2(Block #N$28) at row #N($00), column #N($08), for option
. #N$00.
  $753A,$03 #R$7A12(Block #N$20) at row #N($00), column #N$00 (upside down),
. for option #N$01.
  $753D,$03 #R$7A3B(Block #N$22) at row #N($00), column #N$08 (upside down),
. for option #N$01.
  $7540,$01 Terminator.
N $7541 Piece #N$06.
  $7541,$03 #R$7A27(Block #N$21) at row #N($0F), column #N$00.
  $7544,$03 #R$7AC7(Block #N$27) at row #N($05), column #N($07), for options
. #N$00 and #N$01.
  $7547,$03 #R$7A27(Block #N$21) at row #N($00), column #N$00 (upside down),
. for option #N$01.
  $754A,$01 Terminator.
N $754B Piece #N$07.
  $754B,$03 #R$7A3B(Block #N$22) at row #N($0F), column #N$00.
  $754E,$03 #R$7A58(Block #N$23) at row #N($0F), column #N$08.
  $7551,$03 #R$7AF2(Block #N$28) at row #N($03), column #N($09), for option
. #N$00.
  $7554,$03 #R$7A27(Block #N$21) at row #N($00), column #N$00 (upside down),
. for option #N$01.
  $7557,$03 #R$7A12(Block #N$20) at row #N($00), column #N$08 (upside down),
. for option #N$01.
  $755A,$01 Terminator.
N $755B Piece #N$08.
  $755B,$03 #R$7A76(Block #N$24) at row #N($0F), column #N$00.
  $755E,$03 #R$7A3B(Block #N$22) at row #N($0F), column #N$08.
  $7561,$03 #R$7A90(Block #N$25) at row #N($00), column #N($00), for option
. #N$00.
  $7564,$03 #R$7AC7(Block #N$27) at row #N($02), column #N($06), for option
. #N$00.
  $7567,$03 #R$7A58(Block #N$23) at row #N($00), column #N$00 (upside down),
. for option #N$01.
  $756A,$03 #R$7A76(Block #N$24) at row #N($00), column #N$08 (upside down),
. for option #N$01.
  $756D,$01 Terminator.
N $756E Piece #N$09.
  $756E,$03 #R$79E6(Block #N$1C) at row #N($08), column #N($07), for option
. #N$01.
  $7571,$03 #R$7B41(Block #N$2A) at row #N($10), column #N$08.
  $7574,$03 #R$7B99(Block #N$2F) at row #N($0C), column #N$04.
  $7577,$03 #R$791B(Block #N$11) at row #N($0C), column #N$07 (mirrored), for
. option #N$02.
  $757A,$01 Terminator.
N $757B Piece #N$0A.
  $757B,$03 #R$79E6(Block #N$1C) at row #N($04), column #N($07), for option
. #N$02.
  $757E,$03 #R$7B52(Block #N$2B) at row #N($10), column #N$00.
  $7581,$03 #R$7B89(Block #N$2E) at row #N($08), column #N$05.
  $7584,$01 Terminator.
N $7585 Piece #N$0B.
  $7585,$03 #R$7B65(Block #N$2C) at row #N($10), column #N$00.
  $7588,$03 #R$7B79(Block #N$2D) at row #N($10), column #N$08.
  $758B,$03 #R$7B89(Block #N$2E) at row #N($01), column #N$07.
  $758E,$03 #R$7B99(Block #N$2F) at row #N($08), column #N$04.
  $7591,$01 Terminator.
N $7592 Piece #N$0C.
  $7592,$03 #R$7BA3(Block #N$30) at row #N($09), column #N($06), for options
. #N$01 and #N$02.
  $7595,$03 #R$7941(Block #N$13) at row #N($09), column #N($07), for option
. #N$01.
  $7598,$03 #R$7B52(Block #N$2B) at row #N($10), column #N$00.
  $759B,$03 #R$7B41(Block #N$2A) at row #N($10), column #N$08.
  $759E,$03 #R$7B99(Block #N$2F) at row #N($0F), column #N$04.
  $75A1,$01 Terminator.
N $75A2 Piece #N$0D.
  $75A2,$03 #R$7B79(Block #N$2D) at row #N($10), column #N$00.
  $75A5,$03 #R$7B65(Block #N$2C) at row #N($10), column #N$08.
  $75A8,$03 #R$791B(Block #N$11) at row #N($0C), column #N($05), for options
. #N$01 and #N$02.
  $75AB,$03 #R$7B99(Block #N$2F) at row #N($0C), column #N($09), for option
. #N$02.
  $75AE,$01 Terminator.
N $75AF Piece #N$0E.
  $75AF,$03 #R$7BA3(Block #N$30) at row #N($06), column #N($05), for option
. #N$02.
  $75B2,$03 #R$7BA3(Block #N$30) at row #N($07), column #N($08), for option
. #N$02.
  $75B5,$03 #R$7BA3(Block #N$30) at row #N($09), column #N($06), for option
. #N$02.
  $75B8,$03 #R$7BA3(Block #N$30) at row #N($08), column #N($03), for options
. #N$01 and #N$02.
  $75BB,$03 #R$791B(Block #N$11) at row #N($0C), column #N($09), for option
. #N$01.
  $75BE,$03 #R$7941(Block #N$13) at row #N($08), column #N($04), for option
. #N$01.
  $75C1,$03 #R$7B41(Block #N$2A) at row #N($10), column #N$00.
  $75C4,$03 #R$7B52(Block #N$2B) at row #N($10), column #N$08.
  $75C7,$01 Terminator.
N $75C8 Pieces #N$0F to #N$16.
  $75C8,$03 #R$7BF8(Block #N$38) at row #N($0E), column #N$00.
  $75CB,$03 #R$7C31(Block #N$3A) at row #N($09), column #N$07.
  $75CE,$03 #R$7C6D(Block #N$3C) at row #N($05), column #N$01.
  $75D1,$03 #R$7C5E(Block #N$3B) at row #N($04), column #N$01.
  $75D4,$01 Terminator.
N $75D5 Piece #N$17.
  $75D5,$03 #R$7C13(Block #N$39) at row #N($0C), column #N$01.
  $75D8,$03 #R$7C6D(Block #N$3C) at row #N($04), column #N$0A.
  $75DB,$03 #R$7C5E(Block #N$3B) at row #N($03), column #N$0A.
  $75DE,$01 Terminator.
N $75DF Piece #N$18.
  $75DF,$03 #R$7C31(Block #N$3A) at row #N($09), column #N$01.
  $75E2,$03 #R$7BD9(Block #N$37) at row #N($0D), column #N$06.
  $75E5,$01 Terminator.
N $75E6 Piece #N$19.
  $75E6,$03 #R$7BF8(Block #N$38) at row #N($0E), column #N$00.
  $75E9,$03 #R$7BD9(Block #N$37) at row #N($0D), column #N$08.
  $75EC,$01 Terminator.
N $75ED Piece #N$1A.
  $75ED,$03 #R$7C13(Block #N$39) at row #N($00), column #N$05.
  $75F0,$03 #R$7BD9(Block #N$37) at row #N($06), column #N$05 (upside down).
  $75F3,$03 #R$7C5E(Block #N$3B) at row #N($0F), column #N$0C.
  $75F6,$01 Terminator.
N $75F7 Piece #N$1B.
  $75F7,$03 #R$7C5E(Block #N$3B) at row #N($0F), column #N$00.
  $75FA,$03 #R$7C5E(Block #N$3B) at row #N($0C), column #N$09 (upside down).
  $75FD,$03 #R$7C31(Block #N$3A) at row #N($03), column #N$08.
  $7600,$01 Terminator.
N $7601 Piece #N$1C.
  $7601,$03 #R$7C13(Block #N$39) at row #N($0C), column #N$02 (upside down).
  $7604,$03 #R$7C31(Block #N$3A) at row #N($03), column #N$02.
  $7607,$03 #R$7BD9(Block #N$37) at row #N($0D), column #N$09.
  $760A,$03 #R$7C5E(Block #N$3B) at row #N($0F), column #N$00.
  $760D,$01 Terminator.
N $760E Piece #N$1D.
  $760E,$03 #R$7BF8(Block #N$38) at row #N($0E), column #N$00.
  $7611,$03 #R$7C13(Block #N$39) at row #N($0C), column #N$09.
  $7614,$01 Terminator.
N $7615 Piece #N$1E.
  $7615,$03 #R$7876(Block #N$03) at row #N($0E), column #N$02 (mirrored), for
. options #N$00 and #N$01.
  $7618,$03 #R$7C86(Block #N$3D) at row #N($0C), column #N($04), for options
. #N$02 and #N$03.
  $761B,$03 #R$789C(Block #N$05) at row #N($0D), column #N$08.
  $761E,$03 #R$7891(Block #N$04) at row #N($0D), column #N$02.
  $7621,$03 #R$7876(Block #N$03) at row #N($00), column #N$02 (mirrored and
. upside down), for options #N$00 and #N$01.
  $7624,$03 #R$7C86(Block #N$3D) at row #N($00), column #N$04 (upside down),
. for options #N$02 and #N$03.
  $7627,$03 #R$789C(Block #N$05) at row #N($04), column #N$08.
  $762A,$03 #R$7891(Block #N$04) at row #N($04), column #N$02.
  $762D,$01 Terminator.
N $762E Piece #N$1F.
  $762E,$03 #R$7876(Block #N$03) at row #N($0E), column #N($06), for options
. #N$00 and #N$01.
  $7631,$03 #R$7CA3(Block #N$3E) at row #N($0C), column #N($08), for options
. #N$02 and #N$03.
  $7634,$03 #R$7891(Block #N$04) at row #N($0D), column #N$06 (mirrored).
  $7637,$03 #R$789C(Block #N$05) at row #N($0D), column #N$00.
  $763A,$03 #R$7876(Block #N$03) at row #N($00), column #N$06 (upside down),
. for options #N$00 and #N$01.
  $763D,$03 #R$7CA3(Block #N$3E) at row #N($00), column #N$08 (upside down),
. for options #N$02 and #N$03.
  $7640,$03 #R$7891(Block #N$04) at row #N($04), column #N$06 (mirrored).
  $7643,$03 #R$789C(Block #N$05) at row #N($04), column #N$00.
  $7646,$01 Terminator.
N $7647 Piece #N$20.
  $7647,$03 #R$7861(Block #N$02) at row #N($0E), column #N($06), for options
. #N$00 and #N$01.
  $764A,$03 #R$7CC0(Block #N$3F) at row #N($0C), column #N($06), for options
. #N$02 and #N$03.
  $764D,$03 #R$789C(Block #N$05) at row #N($0D), column #N$00.
  $7650,$03 #R$789C(Block #N$05) at row #N($0D), column #N$08.
  $7653,$03 #R$7861(Block #N$02) at row #N($00), column #N$06 (upside down),
. for options #N$00 and #N$01.
  $7656,$03 #R$7CC0(Block #N$3F) at row #N($00), column #N$06 (upside down),
. for options #N$02 and #N$03.
  $7659,$03 #R$789C(Block #N$05) at row #N($04), column #N$00.
  $765C,$03 #R$789C(Block #N$05) at row #N($04), column #N$08.
  $765F,$01 Terminator.
N $7660 Piece #N$21.
  $7660,$03 #R$78C8(Block #N$09) at row #N($00), column #N$01 (upside down).
  $7663,$03 #R$78C8(Block #N$09) at row #N($00), column #N$07 (mirrored and
. upside down).
  $7666,$03 #R$799B(Block #N$1A) at row #N($0B), column #N$01.
  $7669,$03 #R$783A(Block #N$01) at row #N($0E), column #N($08), for options
. #N$00 and #N$01.
  $766C,$03 #R$7946(Block #N$14) at row #N($0D), column #N($08), for options
. #N$02 and #N$03.
  $766F,$01 Terminator.
N $7670 Piece #N$22.
  $7670,$03 #R$78C8(Block #N$09) at row #N($00), column #N$01 (upside down).
  $7673,$03 #R$78C8(Block #N$09) at row #N($00), column #N$07 (mirrored and
. upside down).
  $7676,$03 #R$783A(Block #N$01) at row #N($0E), column #N($00), for options
. #N$00 and #N$01.
  $7679,$03 #R$783A(Block #N$01) at row #N($0E), column #N($08), for options
. #N$00 and #N$01.
  $767C,$03 #R$7946(Block #N$14) at row #N($0D), column #N($00), for options
. #N$02 and #N$03.
  $767F,$03 #R$7946(Block #N$14) at row #N($0D), column #N($08), for options
. #N$02 and #N$03.
  $7682,$01 Terminator.
N $7683 Piece #N$23.
  $7683,$03 #R$7911(Block #N$10) at row #N($10), column #N$00.
  $7686,$03 #R$783A(Block #N$01) at row #N($0E), column #N($04), for options
. #N$00 and #N$01.
  $7689,$03 #R$7946(Block #N$14) at row #N($0D), column #N($04), for options
. #N$02 and #N$03.
  $768C,$03 #R$7907(Block #N$0F) at row #N($10), column #N$08.
  $768F,$03 #R$78DD(Block #N$0D) at row #N($00), column #N$00 (upside down).
  $7692,$03 #R$78BD(Block #N$08) at row #N($00), column #N$08.
  $7695,$01 Terminator.
N $7696 Piece #N$24.
  $7696,$03 #R$78F2(Block #N$0E) at row #N($10), column #N$00.
  $7699,$03 #R$78F2(Block #N$0E) at row #N($10), column #N$08.
  $769C,$03 #R$791B(Block #N$11) at row #N($0C), column #N($01), for options
. #N$01 and #N$03.
  $769F,$03 #R$7982(Block #N$18) at row #N($0B), column #N($05), for options
. #N$01 and #N$03.
  $76A2,$03 #R$791B(Block #N$11) at row #N($0C), column #N$07 (mirrored), for
. options #N$01 and #N$03.
  $76A5,$03 #R$78BD(Block #N$08) at row #N($00), column #N$00.
  $76A8,$03 #R$78BD(Block #N$08) at row #N($00), column #N$08.
  $76AB,$01 Terminator.
N $76AC Piece #N$25.
  $76AC,$03 #R$7911(Block #N$10) at row #N($10), column #N$08.
  $76AF,$03 #R$78F2(Block #N$0E) at row #N($10), column #N$00.
  $76B2,$03 #R$79FB(Block #N$1D) at row #N($0D), column #N($0D), for options
. #N$00 and #N$02.
  $76B5,$03 #R$7969(Block #N$15) at row #N($0C), column #N($0C), for options
. #N$01 and #N$03.
  $76B8,$03 #R$79CA(Block #N$1B) at row #N($0C), column #N($02), for options
. #N$01 and #N$03.
  $76BB,$03 #R$792E(Block #N$12) at row #N($00), column #N$00 (upside down).
  $76BE,$03 #R$799B(Block #N$1A) at row #N($01), column #N$01 (upside down),
. for options #N$00 and #N$02.
  $76C1,$03 #R$79E6(Block #N$1C) at row #N($01), column #N$03 (upside down),
. for options #N$01 and #N$03.
  $76C4,$03 #R$78DD(Block #N$0D) at row #N($00), column #N$08 (upside down).
  $76C7,$01 Terminator.
N $76C8 Piece #N$26.
  $76C8,$03 #R$7907(Block #N$0F) at row #N($10), column #N$08.
  $76CB,$03 #R$78C8(Block #N$09) at row #N($10), column #N$01.
  $76CE,$03 #R$78C8(Block #N$09) at row #N($10), column #N$04 (mirrored).
  $76D1,$03 #R$78C8(Block #N$09) at row #N($00), column #N$01 (upside down).
  $76D4,$03 #R$78C8(Block #N$09) at row #N($00), column #N$04 (mirrored and
. upside down).
  $76D7,$03 #R$7969(Block #N$15) at row #N($00), column #N$0C (upside down),
. for options #N$00 and #N$01.
  $76DA,$03 #R$791B(Block #N$11) at row #N($00), column #N$07 (mirrored and
. upside down), for options #N$02 and #N$03.
  $76DD,$01 Terminator.
N $76DE Piece #N$27.
  $76DE,$03 #R$7D42(Block #N$43) at row #N($0F), column #N$08.
  $76E1,$03 #R$7D71(Block #N$45) at row #N($07), column #N$02.
  $76E4,$03 #R$7D42(Block #N$43) at row #N($00), column #N$00 (upside down),
. for option #N$01.
  $76E7,$03 #R$7D5C(Block #N$44) at row #N($00), column #N$08 (upside down),
. for option #N$01.
  $76EA,$01 Terminator.
N $76EB Piece #N$28.
  $76EB,$03 #R$7D42(Block #N$43) at row #N($0F), column #N$00.
  $76EE,$03 #R$7CE1(Block #N$40) at row #N($0D), column #N$08.
  $76F1,$03 #R$7CE1(Block #N$40) at row #N($00), column #N$00 (upside down),
. for option #N$01.
  $76F4,$01 Terminator.
N $76F5 Piece #N$29.
  $76F5,$03 #R$7D42(Block #N$43) at row #N($0F), column #N$00.
  $76F8,$03 #R$7CE1(Block #N$40) at row #N($0D), column #N$08.
  $76FB,$03 #R$7D42(Block #N$43) at row #N($00), column #N$00 (upside down),
. for option #N$01.
  $76FE,$03 #R$7D5C(Block #N$44) at row #N($00), column #N$08 (upside down),
. for option #N$01.
  $7701,$01 Terminator.
N $7702 Piece #N$2A.
  $7702,$03 #R$7D09(Block #N$41) at row #N($10), column #N$00.
  $7705,$03 #R$7D5C(Block #N$44) at row #N($10), column #N$08.
  $7708,$03 #R$7D1E(Block #N$42) at row #N($00), column #N$00 (upside down),
. for option #N$01.
  $770B,$03 #R$7D42(Block #N$43) at row #N($00), column #N$08 (upside down),
. for option #N$01.
  $770E,$01 Terminator.
N $770F Piece #N$2B.
  $770F,$03 #R$7D5C(Block #N$44) at row #N($10), column #N$00.
  $7712,$03 #R$7D1E(Block #N$42) at row #N($0D), column #N$08.
  $7715,$03 #R$7CE1(Block #N$40) at row #N($00), column #N$00 (upside down),
. for option #N$01.
  $7718,$03 #R$7D09(Block #N$41) at row #N($00), column #N$08 (upside down),
. for option #N$01.
  $771B,$01 Terminator.
N $771C Piece #N$2C.
  $771C,$03 #R$7D42(Block #N$43) at row #N($0F), column #N$00.
  $771F,$03 #R$7CE1(Block #N$40) at row #N($0D), column #N$08.
  $7722,$03 #R$7D42(Block #N$43) at row #N($00), column #N$00 (upside down),
. for option #N$01.
  $7725,$03 #R$7D5C(Block #N$44) at row #N($00), column #N$08 (upside down),
. for option #N$01.
  $7728,$01 Terminator.
N $7729 Pieces #N$2D to #N$33.
  $7729,$03 #R$7E11(Block #N$4B) at row #N($10), column #N$00.
  $772C,$03 #R$7D90(Block #N$46) at row #N($0C), column #N$08.
  $772F,$03 #R$7E11(Block #N$4B) at row #N($00), column #N$00 (upside down).
  $7732,$03 #R$7D90(Block #N$46) at row #N($00), column #N$08 (upside down).
  $7735,$03 #R$7821(Block #N$00) at row #N($07), column #N($03), for option
. #N$03.
  $7738,$01 Terminator.
N $7739 Piece #N$34.
  $7739,$03 #R$7DFC(Block #N$4A) at row #N($0C), column #N$00.
  $773C,$03 #R$7DFC(Block #N$4A) at row #N($0C), column #N$08.
  $773F,$03 #R$7DFC(Block #N$4A) at row #N($04), column #N$00 (upside down).
  $7742,$03 #R$7DFC(Block #N$4A) at row #N($04), column #N$08 (upside down).
  $7745,$01 Terminator.
N $7746 Piece #N$35.
  $7746,$03 #R$7DB5(Block #N$47) at row #N($0C), column #N$00.
  $7749,$03 #R$7E11(Block #N$4B) at row #N($10), column #N$08 (mirrored).
  $774C,$03 #R$7DB5(Block #N$47) at row #N($00), column #N$00 (upside down).
  $774F,$03 #R$7E11(Block #N$4B) at row #N($00), column #N$08 (mirrored and
. upside down).
  $7752,$01 Terminator.
N $7753 Pieces #N$36 to #N$38.
  $7753,$03 #R$7DFC(Block #N$4A) at row #N($10), column #N$00.
  $7756,$03 #R$7E1F(Block #N$4C) at row #N($10), column #N$08.
  $7759,$03 #R$7DFC(Block #N$4A) at row #N($00), column #N$00 (upside down).
  $775C,$03 #R$7E1F(Block #N$4C) at row #N($00), column #N$08 (upside down).
  $775F,$03 #R$7E49(Block #N$4E) at row #N($08), column #N$00.
  $7762,$03 #R$7E49(Block #N$4E) at row #N($08), column #N$08.
  $7765,$01 Terminator.
N $7766 Piece #N$39.
  $7766,$03 #R$7E1F(Block #N$4C) at row #N($10), column #N$00.
  $7769,$03 #R$7E1F(Block #N$4C) at row #N($10), column #N$08.
  $776C,$03 #R$7E1F(Block #N$4C) at row #N($00), column #N$00 (upside down).
  $776F,$03 #R$7E1F(Block #N$4C) at row #N($00), column #N$08 (upside down).
  $7772,$01 Terminator.
N $7773 Piece #N$3A.
  $7773,$03 #R$7E1F(Block #N$4C) at row #N($10), column #N$00.
  $7776,$03 #R$7E1F(Block #N$4C) at row #N($10), column #N$08.
  $7779,$03 #R$7E1F(Block #N$4C) at row #N($00), column #N$00 (upside down).
  $777C,$03 #R$7E1F(Block #N$4C) at row #N($00), column #N$08 (upside down).
  $777F,$03 #R$7E49(Block #N$4E) at row #N($08), column #N$08.
  $7782,$01 Terminator.

b $7783 Landscape Block Pointers
@ $7783 label=Table_LandscapeBlocks
D $7783 The address of each block in #R$7821.
W $7783,$9E,$02

b $7821 Landscape Blocks
@ $7821 label=Data_LandscapeBlocks
D $7821 The tiles which make up each block. The first byte is the number of
. rows. Each row then has a colour, a byte with a bit set for every tile, and
. the tile numbers from #R$BC00. If bit 0 of the colour is set, bits 1-3 choose
. one from the current set in #R$72A9. The blocks are shown here in the first
. set of colours that each one is used with.
N $7821 Block #N$00.
N $7821 #HTML(#CALL(block($00,$06,block-0)))
  $7821,$01 Number of rows: #N$04.
  $7822,$06,$01:b$01:$04 Row #N$00: #INK$42.
  $7828,$06,$01:b$01:$04 Row #N$01: #INK$42.
  $782E,$06,$01:b$01:$04 Row #N$02: #INK$42.
  $7834,$06,$01:b$01:$04 Row #N$03: #INK$02.
N $783A Block #N$01.
N $783A #HTML(#CALL(block($01,$02,block-1)))
  $783A,$01 Number of rows: #N$05.
  $783B,$06,$01:b$01:$04 Row #N$00: colour #N$05 from the set.
  $7841,$0A,$01:b$01:$08 Row #N$01: colour #N$04 from the set.
  $784B,$06,$01:b$01:$04 Row #N$02: colour #N$05 from the set.
  $7851,$0A,$01:b$01:$08 Row #N$03: colour #N$04 from the set.
  $785B,$06,$01:b$01:$04 Row #N$04: colour #N$05 from the set.
N $7861 Block #N$02.
N $7861 #HTML(#CALL(block($02,$02,block-2)))
  $7861,$01 Number of rows: #N$04.
  $7862,$04,$01:b$01:$02 Row #N$00: colour #N$04 from the set.
  $7866,$06,$01:b$01:$04 Row #N$01: colour #N$05 from the set.
  $786C,$04,$01:b$01:$02 Row #N$02: colour #N$04 from the set.
  $7870,$06,$01:b$01:$04 Row #N$03: colour #N$05 from the set.
N $7876 Block #N$03.
N $7876 #HTML(#CALL(block($03,$02,block-3)))
  $7876,$01 Number of rows: #N$04.
  $7877,$06,$01:b$01:$04 Row #N$00: colour #N$04 from the set.
  $787D,$06,$01:b$01:$04 Row #N$01: colour #N$05 from the set.
  $7883,$06,$01:b$01:$04 Row #N$02: colour #N$04 from the set.
  $7889,$08,$01:b$01:$06 Row #N$03: colour #N$05 from the set.
N $7891 Block #N$04.
N $7891 #HTML(#CALL(block($04,$02,block-4)))
  $7891,$01 Number of rows: #N$01.
  $7892,$0A,$01:b$01:$08 Row #N$00: colour #N$06 from the set.
N $789C Block #N$05.
N $789C #HTML(#CALL(block($05,$02,block-5)))
  $789C,$01 Number of rows: #N$01.
  $789D,$0A,$01:b$01:$08 Row #N$00: colour #N$06 from the set.
N $78A7 Block #N$06 (not used).
N $78A7 #HTML(#CALL(block($06,$00,block-6)))
  $78A7,$01 Number of rows: #N$01.
  $78A8,$0A,$01:b$01:$08 Row #N$00: colour #N$07 from the set.
N $78B2 Block #N$07 (not used).
N $78B2 #HTML(#CALL(block($07,$00,block-7)))
  $78B2,$01 Number of rows: #N$01.
  $78B3,$0A,$01:b$01:$08 Row #N$00: colour #N$07 from the set.
N $78BD Block #N$08.
N $78BD #HTML(#CALL(block($08,$02,block-8)))
  $78BD,$01 Number of rows: #N$01.
  $78BE,$0A,$01:b$01:$08 Row #N$00: colour #N$01 from the set.
N $78C8 Block #N$09.
N $78C8 #HTML(#CALL(block($09,$02,block-9)))
  $78C8,$01 Number of rows: #N$02.
  $78C9,$0A,$01:b$01:$08 Row #N$00: #INK$45.
  $78D3,$0A,$01:b$01:$08 Row #N$01: #INK$06.
N $78DD Blocks #N$0A to #N$0D.
N $78DD #HTML(#CALL(block($0A,$02,block-10)))
  $78DD,$01 Number of rows: #N$02.
  $78DE,$0A,$01:b$01:$08 Row #N$00: colour #N$00 from the set.
  $78E8,$0A,$01:b$01:$08 Row #N$01: colour #N$01 from the set.
N $78F2 Block #N$0E.
N $78F2 #HTML(#CALL(block($0E,$02,block-14)))
  $78F2,$01 Number of rows: #N$02.
  $78F3,$0A,$01:b$01:$08 Row #N$00: colour #N$02 from the set.
  $78FD,$0A,$01:b$01:$08 Row #N$01: colour #N$03 from the set.
N $7907 Block #N$0F.
N $7907 #HTML(#CALL(block($0F,$02,block-15)))
  $7907,$01 Number of rows: #N$02.
  $7908,$05,$01:b$01:$03 Row #N$00: colour #N$02 from the set.
  $790D,$04,$01:b$01:$02 Row #N$01: colour #N$03 from the set.
N $7911 Block #N$10.
N $7911 #HTML(#CALL(block($10,$02,block-16)))
  $7911,$01 Number of rows: #N$02.
  $7912,$05,$01:b$01:$03 Row #N$00: colour #N$02 from the set.
  $7917,$04,$01:b$01:$02 Row #N$01: colour #N$03 from the set.
N $791B Block #N$11.
N $791B #HTML(#CALL(block($11,$02,block-17)))
  $791B,$01 Number of rows: #N$04.
  $791C,$05,$01:b$01:$03 Row #N$00: #INK$45.
  $7921,$05,$01:b$01:$03 Row #N$01: #INK$06.
  $7926,$04,$01:b$01:$02 Row #N$02: #INK$07.
  $792A,$04,$01:b$01:$02 Row #N$03: #INK$04.
N $792E Block #N$12.
N $792E #HTML(#CALL(block($12,$02,block-18)))
  $792E,$01 Number of rows: #N$03.
  $792F,$04,$01:b$01:$02 Row #N$00: colour #N$00 from the set.
  $7933,$04,$01:b$01:$02 Row #N$01: colour #N$00 from the set.
  $7937,$0A,$01:b$01:$08 Row #N$02: colour #N$01 from the set.
N $7941 Block #N$13.
N $7941 #HTML(#CALL(block($13,$01,block-19)))
  $7941,$01 Number of rows: #N$01.
  $7942,$04,$01:b$01:$02 Row #N$00: #INK$47.
N $7946 Block #N$14.
N $7946 #HTML(#CALL(block($14,$02,block-20)))
  $7946,$01 Number of rows: #N$05.
  $7947,$06,$01:b$01:$04 Row #N$00: colour #N$04 from the set.
  $794D,$06,$01:b$01:$04 Row #N$01: colour #N$05 from the set.
  $7953,$06,$01:b$01:$04 Row #N$02: colour #N$04 from the set.
  $7959,$06,$01:b$01:$04 Row #N$03: colour #N$05 from the set.
  $795F,$0A,$01:b$01:$08 Row #N$04: colour #N$04 from the set.
N $7969 Block #N$15.
N $7969 #HTML(#CALL(block($15,$02,block-21)))
  $7969,$01 Number of rows: #N$06.
  $796A,$03,$01:b$01:$01 Row #N$00: #INK$47.
  $796D,$05,$01:b$01:$03 Row #N$01: #INK$46.
  $7972,$05,$01:b$01:$03 Row #N$02: #INK$06.
  $7977,$05,$01:b$01:$03 Row #N$03: #INK$07.
  $797C,$03,$01:b$01:$01 Row #N$04: #INK$04.
  $797F,$03,$01:b$01:$01 Row #N$05: #INK$04.
N $7982 Blocks #N$16 to #N$18.
N $7982 #HTML(#CALL(block($16,$02,block-22)))
  $7982,$01 Number of rows: #N$03.
  $7983,$08,$01:b$01:$06 Row #N$00: #INK$07.
  $798B,$08,$01:b$01:$06 Row #N$01: #INK$47.
  $7993,$08,$01:b$01:$06 Row #N$02: #INK$06.
N $799B Blocks #N$19 and #N$1A.
N $799B #HTML(#CALL(block($19,$02,block-25)))
  $799B,$01 Number of rows: #N$07.
  $799C,$06,$01:b$01:$04 Row #N$00: #INK$47.
  $79A2,$08,$01:b$01:$06 Row #N$01: #INK$05.
  $79AA,$08,$01:b$01:$06 Row #N$02: #INK$06.
  $79B2,$06,$01:b$01:$04 Row #N$03: #INK$04.
  $79B8,$06,$01:b$01:$04 Row #N$04: #INK$04.
  $79BE,$06,$01:b$01:$04 Row #N$05: #INK$04.
  $79C4,$06,$01:b$01:$04 Row #N$06: #INK$04.
N $79CA Block #N$1B.
N $79CA #HTML(#CALL(block($1B,$02,block-27)))
  $79CA,$01 Number of rows: #N$04.
  $79CB,$07,$01:b$01:$05 Row #N$00: #INK$47.
  $79D2,$06,$01:b$01:$04 Row #N$01: #INK$46.
  $79D8,$07,$01:b$01:$05 Row #N$02: #INK$44.
  $79DF,$07,$01:b$01:$05 Row #N$03: #INK$06.
N $79E6 Block #N$1C.
N $79E6 #HTML(#CALL(block($1C,$02,block-28)))
  $79E6,$01 Number of rows: #N$05.
  $79E7,$04,$01:b$01:$02 Row #N$00: #INK$47.
  $79EB,$04,$01:b$01:$02 Row #N$01: #INK$06.
  $79EF,$04,$01:b$01:$02 Row #N$02: #INK$04.
  $79F3,$04,$01:b$01:$02 Row #N$03: #INK$04.
  $79F7,$04,$01:b$01:$02 Row #N$04: #INK$04.
N $79FB Block #N$1D.
N $79FB #HTML(#CALL(block($1D,$02,block-29)))
  $79FB,$01 Number of rows: #N$05.
  $79FC,$04,$01:b$01:$02 Row #N$00: #INK$47.
  $7A00,$04,$01:b$01:$02 Row #N$01: #INK$06.
  $7A04,$04,$01:b$01:$02 Row #N$02: #INK$04.
  $7A08,$04,$01:b$01:$02 Row #N$03: #INK$46.
  $7A0C,$04,$01:b$01:$02 Row #N$04: #INK$06.
N $7A10 Blocks #N$1E and #N$1F (not used). They don't have any tiles of their
. own.
  $7A10,$02
N $7A12 Block #N$20.
N $7A12 #HTML(#CALL(block($20,$00,block-32)))
  $7A12,$01 Number of rows: #N$03.
  $7A13,$05,$01:b$01:$03 Row #N$00: colour #N$00 from the set.
  $7A18,$06,$01:b$01:$04 Row #N$01: colour #N$01 from the set.
  $7A1E,$09,$01:b$01:$07 Row #N$02: colour #N$02 from the set.
N $7A27 Block #N$21.
N $7A27 #HTML(#CALL(block($21,$00,block-33)))
  $7A27,$01 Number of rows: #N$03.
  $7A28,$04,$01:b$01:$02 Row #N$00: colour #N$00 from the set.
  $7A2C,$07,$01:b$01:$05 Row #N$01: colour #N$01 from the set.
  $7A33,$08,$01:b$01:$06 Row #N$02: colour #N$02 from the set.
N $7A3B Block #N$22.
N $7A3B #HTML(#CALL(block($22,$00,block-34)))
  $7A3B,$01 Number of rows: #N$03.
  $7A3C,$08,$01:b$01:$06 Row #N$00: colour #N$00 from the set.
  $7A44,$0A,$01:b$01:$08 Row #N$01: colour #N$01 from the set.
  $7A4E,$0A,$01:b$01:$08 Row #N$02: colour #N$02 from the set.
N $7A58 Block #N$23.
N $7A58 #HTML(#CALL(block($23,$00,block-35)))
  $7A58,$01 Number of rows: #N$03.
  $7A59,$09,$01:b$01:$07 Row #N$00: colour #N$00 from the set.
  $7A62,$0A,$01:b$01:$08 Row #N$01: colour #N$01 from the set.
  $7A6C,$0A,$01:b$01:$08 Row #N$02: colour #N$02 from the set.
N $7A76 Block #N$24.
N $7A76 #HTML(#CALL(block($24,$00,block-36)))
  $7A76,$01 Number of rows: #N$03.
  $7A77,$06,$01:b$01:$04 Row #N$00: colour #N$00 from the set.
  $7A7D,$09,$01:b$01:$07 Row #N$01: colour #N$01 from the set.
  $7A86,$0A,$01:b$01:$08 Row #N$02: colour #N$02 from the set.
N $7A90 Block #N$25.
N $7A90 #HTML(#CALL(block($25,$00,block-37)))
  $7A90,$01 Number of rows: #N$04.
  $7A91,$04,$01:b$01:$02 Row #N$00: colour #N$00 from the set.
  $7A95,$06,$01:b$01:$04 Row #N$01: colour #N$01 from the set.
  $7A9B,$06,$01:b$01:$04 Row #N$02: colour #N$02 from the set.
  $7AA1,$04,$01:b$01:$02 Row #N$03: colour #N$02 from the set.
N $7AA5 Block #N$26.
N $7AA5 #HTML(#CALL(block($26,$00,block-38)))
  $7AA5,$01 Number of rows: #N$05.
  $7AA6,$06,$01:b$01:$04 Row #N$00: colour #N$00 from the set.
  $7AAC,$07,$01:b$01:$05 Row #N$01: colour #N$01 from the set.
  $7AB3,$07,$01:b$01:$05 Row #N$02: colour #N$02 from the set.
  $7ABA,$07,$01:b$01:$05 Row #N$03: colour #N$02 from the set.
  $7AC1,$06,$01:b$01:$04 Row #N$04: colour #N$02 from the set.
N $7AC7 Block #N$27.
N $7AC7 #HTML(#CALL(block($27,$00,block-39)))
  $7AC7,$01 Number of rows: #N$06.
  $7AC8,$06,$01:b$01:$04 Row #N$00: colour #N$00 from the set.
  $7ACE,$07,$01:b$01:$05 Row #N$01: colour #N$00 from the set.
  $7AD5,$08,$01:b$01:$06 Row #N$02: colour #N$01 from the set.
  $7ADD,$08,$01:b$01:$06 Row #N$03: colour #N$01 from the set.
  $7AE5,$07,$01:b$01:$05 Row #N$04: colour #N$02 from the set.
  $7AEC,$06,$01:b$01:$04 Row #N$05: colour #N$02 from the set.
N $7AF2 Block #N$28.
N $7AF2 #HTML(#CALL(block($28,$00,block-40)))
  $7AF2,$01 Number of rows: #N$05.
  $7AF3,$04,$01:b$01:$02 Row #N$00: colour #N$00 from the set.
  $7AF7,$08,$01:b$01:$06 Row #N$01: colour #N$00 from the set.
  $7AFF,$09,$01:b$01:$07 Row #N$02: colour #N$01 from the set.
  $7B08,$08,$01:b$01:$06 Row #N$03: colour #N$02 from the set.
  $7B10,$06,$01:b$01:$04 Row #N$04: colour #N$02 from the set.
N $7B16 Block #N$29.
N $7B16 #HTML(#CALL(block($29,$00,block-41)))
  $7B16,$01 Number of rows: #N$06.
  $7B17,$06,$01:b$01:$04 Row #N$00: colour #N$00 from the set.
  $7B1D,$07,$01:b$01:$05 Row #N$01: colour #N$00 from the set.
  $7B24,$08,$01:b$01:$06 Row #N$02: colour #N$01 from the set.
  $7B2C,$08,$01:b$01:$06 Row #N$03: colour #N$01 from the set.
  $7B34,$07,$01:b$01:$05 Row #N$04: colour #N$02 from the set.
  $7B3B,$06,$01:b$01:$04 Row #N$05: colour #N$02 from the set.
N $7B41 Block #N$2A.
N $7B41 #HTML(#CALL(block($2A,$01,block-42)))
  $7B41,$01 Number of rows: #N$02.
  $7B42,$0A,$01:b$01:$08 Row #N$00: colour #N$04 from the set.
  $7B4C,$06,$01:b$01:$04 Row #N$01: colour #N$05 from the set.
N $7B52 Block #N$2B.
N $7B52 #HTML(#CALL(block($2B,$01,block-43)))
  $7B52,$01 Number of rows: #N$02.
  $7B53,$0A,$01:b$01:$08 Row #N$00: colour #N$04 from the set.
  $7B5D,$08,$01:b$01:$06 Row #N$01: colour #N$05 from the set.
N $7B65 Block #N$2C.
N $7B65 #HTML(#CALL(block($2C,$01,block-44)))
  $7B65,$01 Number of rows: #N$02.
  $7B66,$0A,$01:b$01:$08 Row #N$00: colour #N$04 from the set.
  $7B70,$09,$01:b$01:$07 Row #N$01: colour #N$05 from the set.
N $7B79 Block #N$2D.
N $7B79 #HTML(#CALL(block($2D,$01,block-45)))
  $7B79,$01 Number of rows: #N$02.
  $7B7A,$07,$01:b$01:$05 Row #N$00: colour #N$04 from the set.
  $7B81,$08,$01:b$01:$06 Row #N$01: colour #N$05 from the set.
N $7B89 Block #N$2E.
N $7B89 #HTML(#CALL(block($2E,$01,block-46)))
  $7B89,$01 Number of rows: #N$02.
  $7B8A,$08,$01:b$01:$06 Row #N$00: colour #N$04 from the set.
  $7B92,$07,$01:b$01:$05 Row #N$01: colour #N$05 from the set.
N $7B99 Block #N$2F.
N $7B99 #HTML(#CALL(block($2F,$01,block-47)))
  $7B99,$01 Number of rows: #N$01.
  $7B9A,$09,$01:b$01:$07 Row #N$00: colour #N$04 from the set.
N $7BA3 Block #N$30.
N $7BA3 #HTML(#CALL(block($30,$01,block-48)))
  $7BA3,$01 Number of rows: #N$09.
  $7BA4,$06,$01:b$01:$04 Row #N$00: #INK$47.
  $7BAA,$07,$01:b$01:$05 Row #N$01: #INK$47.
  $7BB1,$08,$01:b$01:$06 Row #N$02: #INK$45.
  $7BB9,$07,$01:b$01:$05 Row #N$03: #INK$07.
  $7BC0,$05,$01:b$01:$03 Row #N$04: #INK$07.
  $7BC5,$05,$01:b$01:$03 Row #N$05: #INK$04.
  $7BCA,$05,$01:b$01:$03 Row #N$06: #INK$04.
  $7BCF,$05,$01:b$01:$03 Row #N$07: #INK$04.
  $7BD4,$05,$01:b$01:$03 Row #N$08: #INK$04.
N $7BD9 Blocks #N$31 to #N$37.
N $7BD9 #HTML(#CALL(block($31,$01,block-49)))
  $7BD9,$01 Number of rows: #N$05.
  $7BDA,$03,$01:b$01:$01 Row #N$00: colour #N$00 from the set.
  $7BDD,$04,$01:b$01:$02 Row #N$01: colour #N$00 from the set.
  $7BE1,$06,$01:b$01:$04 Row #N$02: colour #N$01 from the set.
  $7BE7,$08,$01:b$01:$06 Row #N$03: colour #N$02 from the set.
  $7BEF,$09,$01:b$01:$07 Row #N$04: colour #N$03 from the set.
N $7BF8 Block #N$38.
N $7BF8 #HTML(#CALL(block($38,$01,block-56)))
  $7BF8,$01 Number of rows: #N$04.
  $7BF9,$03,$01:b$01:$01 Row #N$00: colour #N$00 from the set.
  $7BFC,$05,$01:b$01:$03 Row #N$01: colour #N$01 from the set.
  $7C01,$08,$01:b$01:$06 Row #N$02: colour #N$02 from the set.
  $7C09,$0A,$01:b$01:$08 Row #N$03: colour #N$03 from the set.
N $7C13 Block #N$39.
N $7C13 #HTML(#CALL(block($39,$01,block-57)))
  $7C13,$01 Number of rows: #N$06.
  $7C14,$03,$01:b$01:$01 Row #N$00: colour #N$00 from the set.
  $7C17,$03,$01:b$01:$01 Row #N$01: colour #N$00 from the set.
  $7C1A,$03,$01:b$01:$01 Row #N$02: colour #N$01 from the set.
  $7C1D,$05,$01:b$01:$03 Row #N$03: colour #N$01 from the set.
  $7C22,$06,$01:b$01:$04 Row #N$04: colour #N$02 from the set.
  $7C28,$09,$01:b$01:$07 Row #N$05: colour #N$03 from the set.
N $7C31 Block #N$3A.
N $7C31 #HTML(#CALL(block($3A,$01,block-58)))
  $7C31,$01 Number of rows: #N$09.
  $7C32,$03,$01:b$01:$01 Row #N$00: colour #N$00 from the set.
  $7C35,$03,$01:b$01:$01 Row #N$01: colour #N$00 from the set.
  $7C38,$04,$01:b$01:$02 Row #N$02: colour #N$00 from the set.
  $7C3C,$06,$01:b$01:$04 Row #N$03: colour #N$01 from the set.
  $7C42,$08,$01:b$01:$06 Row #N$04: colour #N$02 from the set.
  $7C4A,$06,$01:b$01:$04 Row #N$05: colour #N$03 from the set.
  $7C50,$04,$01:b$01:$02 Row #N$06: colour #N$03 from the set.
  $7C54,$04,$01:b$01:$02 Row #N$07: colour #N$03 from the set.
  $7C58,$06,$01:b$01:$04 Row #N$08: colour #N$03 from the set.
N $7C5E Block #N$3B.
N $7C5E #HTML(#CALL(block($3B,$01,block-59)))
  $7C5E,$01 Number of rows: #N$03.
  $7C5F,$03,$01:b$01:$01 Row #N$00: colour #N$00 from the set.
  $7C62,$05,$01:b$01:$03 Row #N$01: colour #N$01 from the set.
  $7C67,$06,$01:b$01:$04 Row #N$02: colour #N$02 from the set.
N $7C6D Block #N$3C.
N $7C6D #HTML(#CALL(block($3C,$01,block-60)))
  $7C6D,$01 Number of rows: #N$04.
  $7C6E,$06,$01:b$01:$04 Row #N$00: colour #N$00 from the set.
  $7C74,$06,$01:b$01:$04 Row #N$01: colour #N$02 from the set.
  $7C7A,$06,$01:b$01:$04 Row #N$02: colour #N$02 from the set.
  $7C80,$06,$01:b$01:$04 Row #N$03: colour #N$03 from the set.
N $7C86 Block #N$3D.
N $7C86 #HTML(#CALL(block($3D,$02,block-61)))
  $7C86,$01 Number of rows: #N$06.
  $7C87,$04,$01:b$01:$02 Row #N$00: colour #N$04 from the set.
  $7C8B,$04,$01:b$01:$02 Row #N$01: colour #N$05 from the set.
  $7C8F,$04,$01:b$01:$02 Row #N$02: colour #N$04 from the set.
  $7C93,$04,$01:b$01:$02 Row #N$03: colour #N$05 from the set.
  $7C97,$06,$01:b$01:$04 Row #N$04: colour #N$04 from the set.
  $7C9D,$06,$01:b$01:$04 Row #N$05: colour #N$05 from the set.
N $7CA3 Block #N$3E.
N $7CA3 #HTML(#CALL(block($3E,$02,block-62)))
  $7CA3,$01 Number of rows: #N$06.
  $7CA4,$04,$01:b$01:$02 Row #N$00: colour #N$04 from the set.
  $7CA8,$04,$01:b$01:$02 Row #N$01: colour #N$05 from the set.
  $7CAC,$04,$01:b$01:$02 Row #N$02: colour #N$04 from the set.
  $7CB0,$04,$01:b$01:$02 Row #N$03: colour #N$05 from the set.
  $7CB4,$06,$01:b$01:$04 Row #N$04: colour #N$04 from the set.
  $7CBA,$06,$01:b$01:$04 Row #N$05: colour #N$05 from the set.
N $7CC0 Block #N$3F.
N $7CC0 #HTML(#CALL(block($3F,$02,block-63)))
  $7CC0,$01 Number of rows: #N$06.
  $7CC1,$06,$01:b$01:$04 Row #N$00: colour #N$04 from the set.
  $7CC7,$06,$01:b$01:$04 Row #N$01: colour #N$05 from the set.
  $7CCD,$04,$01:b$01:$02 Row #N$02: colour #N$04 from the set.
  $7CD1,$04,$01:b$01:$02 Row #N$03: colour #N$05 from the set.
  $7CD5,$06,$01:b$01:$04 Row #N$04: colour #N$04 from the set.
  $7CDB,$06,$01:b$01:$04 Row #N$05: colour #N$05 from the set.
N $7CE1 Block #N$40.
N $7CE1 #HTML(#CALL(block($40,$04,block-64)))
  $7CE1,$01 Number of rows: #N$05.
  $7CE2,$05,$01:b$01:$03 Row #N$00: colour #N$01 from the set.
  $7CE7,$06,$01:b$01:$04 Row #N$01: colour #N$01 from the set.
  $7CED,$08,$01:b$01:$06 Row #N$02: colour #N$01 from the set.
  $7CF5,$0A,$01:b$01:$08 Row #N$03: colour #N$01 from the set.
  $7CFF,$0A,$01:b$01:$08 Row #N$04: colour #N$02 from the set.
N $7D09 Block #N$41.
N $7D09 #HTML(#CALL(block($41,$04,block-65)))
  $7D09,$01 Number of rows: #N$02.
  $7D0A,$0A,$01:b$01:$08 Row #N$00: colour #N$01 from the set.
  $7D14,$0A,$01:b$01:$08 Row #N$01: colour #N$02 from the set.
N $7D1E Block #N$42.
N $7D1E #HTML(#CALL(block($42,$04,block-66)))
  $7D1E,$01 Number of rows: #N$05.
  $7D1F,$05,$01:b$01:$03 Row #N$00: colour #N$01 from the set.
  $7D24,$05,$01:b$01:$03 Row #N$01: colour #N$01 from the set.
  $7D29,$05,$01:b$01:$03 Row #N$02: colour #N$01 from the set.
  $7D2E,$0A,$01:b$01:$08 Row #N$03: colour #N$01 from the set.
  $7D38,$0A,$01:b$01:$08 Row #N$04: colour #N$02 from the set.
N $7D42 Block #N$43.
N $7D42 #HTML(#CALL(block($43,$04,block-67)))
  $7D42,$01 Number of rows: #N$03.
  $7D43,$05,$01:b$01:$03 Row #N$00: colour #N$01 from the set.
  $7D48,$0A,$01:b$01:$08 Row #N$01: colour #N$01 from the set.
  $7D52,$0A,$01:b$01:$08 Row #N$02: colour #N$02 from the set.
N $7D5C Block #N$44.
N $7D5C #HTML(#CALL(block($44,$04,block-68)))
  $7D5C,$01 Number of rows: #N$02.
  $7D5D,$0A,$01:b$01:$08 Row #N$00: colour #N$01 from the set.
  $7D67,$0A,$01:b$01:$08 Row #N$01: colour #N$02 from the set.
N $7D71 Block #N$45.
N $7D71 #HTML(#CALL(block($45,$04,block-69)))
  $7D71,$01 Number of rows: #N$04.
  $7D72,$05,$01:b$01:$03 Row #N$00: colour #N$01 from the set.
  $7D77,$09,$01:b$01:$07 Row #N$01: colour #N$01 from the set.
  $7D80,$09,$01:b$01:$07 Row #N$02: colour #N$01 from the set.
  $7D89,$07,$01:b$01:$05 Row #N$03: colour #N$02 from the set.
N $7D90 Block #N$46.
N $7D90 #HTML(#CALL(block($46,$06,block-70)))
  $7D90,$01 Number of rows: #N$06.
  $7D91,$06,$01:b$01:$04 Row #N$00: colour #N$00 from the set.
  $7D97,$06,$01:b$01:$04 Row #N$01: colour #N$01 from the set.
  $7D9D,$06,$01:b$01:$04 Row #N$02: colour #N$00 from the set.
  $7DA3,$06,$01:b$01:$04 Row #N$03: colour #N$01 from the set.
  $7DA9,$06,$01:b$01:$04 Row #N$04: colour #N$00 from the set.
  $7DAF,$06,$01:b$01:$04 Row #N$05: colour #N$01 from the set.
N $7DB5 Block #N$47.
N $7DB5 #HTML(#CALL(block($47,$06,block-71)))
  $7DB5,$01 Number of rows: #N$06.
  $7DB6,$06,$01:b$01:$04 Row #N$00: colour #N$00 from the set.
  $7DBC,$06,$01:b$01:$04 Row #N$01: colour #N$01 from the set.
  $7DC2,$06,$01:b$01:$04 Row #N$02: colour #N$00 from the set.
  $7DC8,$06,$01:b$01:$04 Row #N$03: colour #N$01 from the set.
  $7DCE,$06,$01:b$01:$04 Row #N$04: colour #N$00 from the set.
  $7DD4,$06,$01:b$01:$04 Row #N$05: colour #N$01 from the set.
N $7DDA Block #N$48 (not used).
N $7DDA #HTML(#CALL(block($48,$00,block-72)))
  $7DDA,$01 Number of rows: #N$02.
  $7DDB,$0A,$01:b$01:$08 Row #N$00: colour #N$00 from the set.
  $7DE5,$0A,$01:b$01:$08 Row #N$01: colour #N$01 from the set.
N $7DEF Block #N$49 (not used).
N $7DEF #HTML(#CALL(block($49,$00,block-73)))
  $7DEF,$01 Number of rows: #N$02.
  $7DF0,$06,$01:b$01:$04 Row #N$00: colour #N$00 from the set.
  $7DF6,$06,$01:b$01:$04 Row #N$01: colour #N$01 from the set.
N $7DFC Block #N$4A.
N $7DFC #HTML(#CALL(block($4A,$06,block-74)))
  $7DFC,$01 Number of rows: #N$02.
  $7DFD,$0A,$01:b$01:$08 Row #N$00: colour #N$00 from the set.
  $7E07,$0A,$01:b$01:$08 Row #N$01: colour #N$01 from the set.
N $7E11 Block #N$4B.
N $7E11 #HTML(#CALL(block($4B,$06,block-75)))
  $7E11,$01 Number of rows: #N$02.
  $7E12,$03,$01:b$01:$01 Row #N$00: colour #N$00 from the set.
  $7E15,$0A,$01:b$01:$08 Row #N$01: colour #N$01 from the set.
N $7E1F Block #N$4C.
N $7E1F #HTML(#CALL(block($4C,$06,block-76)))
  $7E1F,$01 Number of rows: #N$02.
  $7E20,$0A,$01:b$01:$08 Row #N$00: colour #N$00 from the set.
  $7E2A,$0A,$01:b$01:$08 Row #N$01: colour #N$01 from the set.
N $7E34 Block #N$4D (not used).
N $7E34 #HTML(#CALL(block($4D,$00,block-77)))
  $7E34,$01 Number of rows: #N$02.
  $7E35,$0A,$01:b$01:$08 Row #N$00: colour #N$00 from the set.
  $7E3F,$0A,$01:b$01:$08 Row #N$01: colour #N$01 from the set.
N $7E49 Block #N$4E.
N $7E49 #HTML(#CALL(block($4E,$06,block-78)))
  $7E49,$01 Number of rows: #N$02.
  $7E4A,$08,$01:b$01:$06 Row #N$00: colour #N$02 from the set.
  $7E52,$08,$01:b$01:$06 Row #N$01: colour #N$03 from the set.

b $7E5A Sound Effects
@ $7E5A label=Data_SoundEffects
D $7E5A Eight bytes for each sound effect, played by #R$B30C.
. #TABLE(default,centre,left)
. { =h Byte | =h Contents }
. { #N$00 | First pitch }
. { #N$01 | Change to the first pitch on every frame }
. { #N$02 | Second pitch }
. { #N$03 | Change to the second pitch on every frame }
. { #N$04 | Added to both changes after each section }
. { #N$05 | Number of sections }
. { #N$06 | Flags }
. { #N$07 | Frames per section, for the first pitch (bits 0-3) and the second }
. TABLE#
N $7E5A Sound #N$01: an enemy fires.
N $7E5A #HTML(#AUDIO0(enemy-shot.wav)(#INCLUDE(EnemyShot)))
  $7E5A,$01 First pitch: #N$80.
  $7E5B,$01 Change to the first pitch: -#N$02.
  $7E5C,$01 Second pitch: #N$01.
  $7E5D,$01 Change to the second pitch: #N$01.
  $7E5E,$01 Added to both changes: #N$00.
  $7E5F,$01 Number of sections: #N$03.
  $7E60,$01 Flags: both pitches are used together.
  $7E61,$01 Frames per section: #N$03 and #N$00.
N $7E62 Sound #N$02: the laser fires.
N $7E62 #HTML(#AUDIO0(laser.wav)(#INCLUDE(Laser)))
  $7E62,$01 First pitch: #N$10.
  $7E63,$01 Change to the first pitch: #N$02.
  $7E64,$01 Second pitch: #N$00.
  $7E65,$01 Change to the second pitch: #N$00.
  $7E66,$01 Added to both changes: #N$00.
  $7E67,$01 Number of sections: #N$05.
  $7E68,$01 Flags: only the first pitch is used.
  $7E69,$01 Frames per section: #N$02 and #N$00.
N $7E6A Sound #N$03: a bomb bounces.
N $7E6A #HTML(#AUDIO0(bomb-bounce.wav)(#INCLUDE(BombBounce)))
  $7E6A,$01 First pitch: #N$90.
  $7E6B,$01 Change to the first pitch: #N$02.
  $7E6C,$01 Second pitch: #N$00.
  $7E6D,$01 Change to the second pitch: #N$00.
  $7E6E,$01 Added to both changes: #N$00.
  $7E6F,$01 Number of sections: #N$01.
  $7E70,$01 Flags: only the first pitch is used.
  $7E71,$01 Frames per section: #N$06 and #N$00.
N $7E72 Sound #N$04: a power-up appears.
N $7E72 #HTML(#AUDIO0(power-up-appears.wav)(#INCLUDE(PowerUpAppears)))
  $7E72,$01 First pitch: #N$50.
  $7E73,$01 Change to the first pitch: -#N$05.
  $7E74,$01 Second pitch: #N$00.
  $7E75,$01 Change to the second pitch: #N$00.
  $7E76,$01 Added to both changes: #N$00.
  $7E77,$01 Number of sections: #N$06.
  $7E78,$01 Flags: only the first pitch is used, the sections get shorter and
. every section starts from the original pitch.
  $7E79,$01 Frames per section: #N$05 and #N$00.
N $7E7A Sound #N$05: the power-up selection changes.
N $7E7A #HTML(#AUDIO0(select-power-up.wav)(#INCLUDE(SelectPowerUp)))
  $7E7A,$01 First pitch: #N$70.
  $7E7B,$01 Change to the first pitch: #N$08.
  $7E7C,$01 Second pitch: #N$50.
  $7E7D,$01 Change to the second pitch: -#N$06.
  $7E7E,$01 Added to both changes: #N$00.
  $7E7F,$01 Number of sections: #N$05.
  $7E80,$01 Flags: the first pitch is only used for the last section and the
. second change is reversed after each section.
  $7E81,$01 Frames per section: #N$03 and #N$01.
N $7E82 Sound #N$06: the player gets a power-up.
N $7E82 #HTML(#AUDIO0(get-power-up.wav)(#INCLUDE(GetPowerUp)))
  $7E82,$01 First pitch: #N$70.
  $7E83,$01 Change to the first pitch: #N$08.
  $7E84,$01 Second pitch: #N$50.
  $7E85,$01 Change to the second pitch: -#N$06.
  $7E86,$01 Added to both changes: #N$00.
  $7E87,$01 Number of sections: #N$08.
  $7E88,$01 Flags: the first pitch is used for the even and last sections and
. the second change is reversed after each section.
  $7E89,$01 Frames per section: #N$03 and #N$01.

u $7E8A
  $7E8A,$0A

b $7E94 Sprites
@ $7E94 label=Sprite_Ship
D $7E94 How to draw each kind of object, #N($0D) bytes each.
. #TABLE(default,centre,left)
. { =h Offset | =h Contents }
. { #N$00 | Address of the graphics (two bytes) }
. { #N$02 | Distance between animation frames (two bytes) }
. { #N$04 | Size of the graphics for one position (two bytes) }
. { #N$06 | Distance between pixel positions (two bytes) }
. { #N$08 | Height in character blocks }
. { #N$09 | Which bits of the pixel position to use }
. { #N$0A | Bytes in each column }
. { #N$0B | Width in character blocks }
. { #N$0C | A bit for each character row to draw }
. TABLE#
N $7E94 The ship.
W $7E94,$08
  $7E9C,$05
N $7EA1 An explosion.
@ $7EA1 label=Sprite_Explosion
W $7EA1,$08
  $7EA9,$05
N $7EAE The corner markers.
@ $7EAE label=Sprite_CornerMarkers
W $7EAE,$08
  $7EB6,$05
N $7EBB A power-up.
@ $7EBB label=Sprite_PowerUp
W $7EBB,$08
  $7EC3,$05
N $7EC8 A laser shot.
@ $7EC8 label=Sprite_LaserShot
W $7EC8,$08
  $7ED0,$05
N $7ED5 A round shot, used by the enemies and the special weapons.
@ $7ED5 label=Sprite_RoundShot
W $7ED5,$08
  $7EDD,$05

g $7EE2 Enemy Sprites
@ $7EE2 label=Sprite_LargeEnemy
D $7EE2 The same as #R$7E94, with three more bytes: the number of enemies
. using it, the graphic it holds (with bit 7 set until it's ready) and the
. memory it uses. Their graphics are made as they're needed by #R$ACA6.
N $7EE2 The large enemies.
W $7EE2,$08
  $7EEA,$08
N $7EF2 The first four share out the memory at #R$E748 for normal enemies. The
. others are for wide enemies, which need twice as much.
@ $7EF2 label=Sprite_Enemies
W $7EF2,$08
  $7EFA,$08
L $7EF2,$10,$07,$02

g $7F62 Interrupt Counter
@ $7F62 label=InterruptCounter
D $7F62 Goes up by one on every interrupt.
  $7F62,$01

g $7F63 Rotating Bit
@ $7F63 label=RotatingBit
D $7F63 A single bit which moves along on every interrupt, for things which
. only happen on one in eight.
  $7F63,$01

g $7F64 Interrupt Depth
@ $7F64 label=InterruptDepth
D $7F64 Counts how many copies of #R$A9ED are running, as one can interrupt
. another.
  $7F64,$01

g $7F65 Frame Step
@ $7F65 label=FrameStep
D $7F65 Counts the interrupts, so that #R$A9ED can spread its work over
. several of them.
  $7F65,$01

g $7F66 Interrupt Work Pointer
@ $7F66 label=InterruptWork_Pointer
D $7F66 Points to the part of #R$AAEA to run on this interrupt.
W $7F66,$02

g $7F68 Free Run Pointer
@ $7F68 label=FreeRun_Pointer
D $7F68 The first unused entry in #R$F800. Each unused entry points to the
. next one.
W $7F68,$02

g $7F6A Scroll Position
@ $7F6A label=ScrollPosition
D $7F6A High byte of the set of tiles to draw with. The tiles are stored at
. four different pixel positions, and switching between them makes the landscape
. scroll smoothly.
  $7F6A,$01

g $7F6B Scroll Position Toggle
@ $7F6B label=ScrollPosition_Toggle
D $7F6B The bits to flip in *#R$7F6A for the next step of the scrolling.
  $7F6B,$01

g $7F6C Landscape Moved Flag
@ $7F6C label=LandscapeMovedFlag
D $7F6C Set to #N$FF if the landscape moved on this interrupt, or #N$00 if it
. didn't.
  $7F6C,$01

g $7F6D Landscape Tiles Pointer
@ $7F6D label=LandscapeTiles_Pointer
D $7F6D The address of the landscape tiles, which #R$B6FF moves to #R$5C00.
W $7F6D,$02

g $7F6F Rows Left To Draw
@ $7F6F label=RowsLeftToDraw
D $7F6F Counts down the rows of the playing area in #R$85CA.
  $7F6F,$01

g $7F70 Empty Rows
@ $7F70 label=EmptyRows
D $7F70 How many rows #R$8AED found with no landscape in them.
  $7F70,$01

g $7F71 Random Number Seeds
@ $7F71 label=RandomNumberSeeds
D $7F71 Used by #R$8544 to generate random numbers.
  $7F71,$05

g $7F76 Skip Landscape Drawing Flag
@ $7F76 label=SkipLandscapeDrawingFlag
D $7F76 When bit 0 is set the landscape is scrolled without being drawn, which
. gets the player back to their last restart point more quickly.
  $7F76,$01

g $7F77 Panel Pulse Timer
@ $7F77 label=PanelPulseTimer
D $7F77 Counts down while a pulse of colour closes in on the middle of the
. status panel.
  $7F77,$01

g $7F78 Emblem Frame
@ $7F78 label=EmblemFrame
D $7F78 Which frame of the two spinning emblems to show next.
  $7F78,$01

g $7F79 Emblem Colour
@ $7F79 label=EmblemColour
D $7F79 The colour of the two spinning emblems.
  $7F79,$01

g $7F7A Emblem Colour Direction
@ $7F7A label=EmblemColour_Direction
D $7F7A Added to *#R$7F79 to change the colour. It's either #N$01 or #N$FF.
  $7F7A,$01

g $7F7B Ship Explosion Timer
@ $7F7B label=ShipExplosionTimer
D $7F7B Holds #N$FF while the ship is in one piece. Otherwise, it counts down
. until the explosion has finished.
  $7F7B,$01

g $7F7C Stop Request
@ $7F7C label=StopRequest
D $7F7C Why play should stop.
. #TABLE(default,centre,left)
. { =h Value | =h Meaning }
. { #N$00 | Keep playing }
. { #N$01 | The ship was destroyed }
. { #N$02 | The level is complete }
. { #N$04 | The player quit }
. TABLE#
  $7F7C,$01

g $7F7D Stop Reason
@ $7F7D label=StopReason
D $7F7D A copy of *#R$7F7C, made by the interrupt routine to tell #R$B1B4 that
. play has stopped.
  $7F7D,$01

g $7F7E Noise Patterns
@ $7F7E label=Noise_Rows_Speaker
D $7F7E Makes a noise without stopping the game. Three routines switch the
. speaker on and off as they work, but only on interrupts where the bit shifted
. out of their pattern is set.
N $7F7E Used by #R$85CA.
  $7F7E,$01 The speaker bit.
@ $7F7F label=Noise_Rows_Mask
  $7F7F,$01 The mask for this interrupt.
@ $7F80 label=Noise_Rows_Pattern
W $7F80,$02 The pattern.
N $7F82 Used by #R$8F9B.
@ $7F82 label=Noise_Sprites_Speaker
  $7F82,$01 The speaker bit.
@ $7F83 label=Noise_Sprites_Mask
  $7F83,$01 The mask for this interrupt.
@ $7F84 label=Noise_Sprites_Pattern
W $7F84,$02 The pattern.
N $7F86 Used by #R$9463.
@ $7F86 label=Noise_Objects_Speaker
  $7F86,$01 The speaker bit.
@ $7F87 label=Noise_Objects_Mask
  $7F87,$01 The mask for this interrupt.
@ $7F88 label=Noise_Objects_Pattern
W $7F88,$02 The pattern.

g $7F8A Sound State
@ $7F8A label=Sound_FirstPitch
D $7F8A The sound effect which is playing. The first seven bytes are copied
. from #R$7E5A.
  $7F8A,$01 First pitch.
@ $7F8B label=Sound_FirstPitch_Change
  $7F8B,$01 Change to the first pitch.
@ $7F8C label=Sound_SecondPitch
  $7F8C,$01 Second pitch.
@ $7F8D label=Sound_SecondPitch_Change
  $7F8D,$01 Change to the second pitch.
@ $7F8E label=Sound_ChangeAdjustment
  $7F8E,$01 Added to both changes after each section.
@ $7F8F label=Sound_SectionsLeft
  $7F8F,$01 Sections left.
@ $7F90 label=Sound_Flags
  $7F90,$01 Flags.
@ $7F91 label=Sound_FirstLength
  $7F91,$01 Frames in a section with the first pitch.
@ $7F92 label=Sound_SecondLength
  $7F92,$01 Frames in a section with the second pitch.
@ $7F93 label=Sound_CurrentFirstPitch
  $7F93,$01 First pitch at the moment.
@ $7F94 label=Sound_CurrentSecondPitch
  $7F94,$01 Second pitch at the moment.
@ $7F95 label=Sound_FramesLeft
  $7F95,$01 Frames left in this section.

g $7F96 Interrupt Flag
@ $7F96 label=InterruptFlag
D $7F96 Set by the interrupt routines, so that a sound effect can tell when an
. interrupt has happened.
  $7F96,$01

g $7F97 Current Sound
@ $7F97 label=CurrentSound
D $7F97 The sound effect which is playing, or #N$00 if there isn't one.
  $7F97,$01

g $7F98 Current Player
@ $7F98 label=CurrentPlayer
D $7F98 Either #N$01 or #N$02.
  $7F98,$01

g $7F99 Current Player Data Pointer
@ $7F99 label=CurrentPlayerData_Pointer
D $7F99 Points to either #R$7F9C or #R$7FCC.
W $7F99,$02

g $7F9B Number Of Players
@ $7F9B label=NumberOfPlayers
D $7F9B Set from the title screen by #R$A788 and #R$A78D.
  $7F9B,$01

g $7F9C Player 1 Data
@ $7F9C label=Player1_Data
D $7F9C Everything which has to be remembered for player 1.
. #TABLE(default,centre,left)
. { =h Offset | =h Contents }
. { #N$00 | Score, as eight BCD digits (four bytes) }
. { #N$04 | Lives left }
. { #N$05 | Lives lost on this level }
. { #N$06 | Position in the level order at #R$8003 }
. { #N$07 | Selected power-up }
. { #N$08 | Special weapon, or #N$00 for none }
. { #N$09 | Strength of the special weapon }
. { #N$0A | Laser power }
. { #N$0B | Ship speed }
. { #N$0C | Extra lives awarded so far }
. { #N$0D | Saved copy of the level state at #R$81D7 (#N$23 bytes) }
. TABLE#
  $7F9C,$04 Score.
  $7FA0,$01 Lives left.
  $7FA1,$01 Lives lost on this level.
  $7FA2,$01 Position in the level order.
  $7FA3,$01 Selected power-up.
  $7FA4,$01 Special weapon.
  $7FA5,$01 Strength of the special weapon.
  $7FA6,$01 Laser power.
  $7FA7,$01 Ship speed.
  $7FA8,$01 Extra lives awarded.
  $7FA9,$23 Saved level state.

g $7FCC Player 2 Data
@ $7FCC label=Player2_Data
D $7FCC The same as #R$7F9C, but for player 2.
  $7FCC,$04 Score.
  $7FD0,$01 Lives left.
  $7FD1,$01 Lives lost on this level.
  $7FD2,$01 Position in the level order.
  $7FD3,$01 Selected power-up.
  $7FD4,$01 Special weapon.
  $7FD5,$01 Strength of the special weapon.
  $7FD6,$01 Laser power.
  $7FD7,$01 Ship speed.
  $7FD8,$01 Extra lives awarded.
  $7FD9,$23 Saved level state.

g $7FFC Score Printing Buffer
@ $7FFC label=ScorePrintingBuffer
D $7FFC Working copy of a score, used by #R$A43C as the printing destroys it.
  $7FFC,$04

c $8000 Game Entry Point
@ $8000 label=GameEntryPoint
D $8000 The first instruction to run once the game is in place.
  $8000,$03 Jump to #R$B6FF.

g $8003 Level Order
@ $8003 label=LevelOrder
D $8003 The order the levels are played in. The first three and the last three
. never change, but the six in the middle are shuffled for each new game by
. #R$AFB7.
  $8003,$03 The first three levels.
@ $8006 label=LevelOrder_Shuffled
  $8006,$06 The six shuffled levels.
  $800C,$03 The last three levels.

b $800F Extra Life Scores
@ $800F label=Table_ExtraLifeScores
D $800F The score needed for each extra life, in units of ten thousand points.
  $800F,$05
  $8014,$01 Terminator.

g $8015 Next Tile
@ $8015 label=NextTile
D $8015 Where #R$8912 starts looking for unused tiles.
  $8015,$01

g $8016 Next Tile Position
@ $8016 label=NextTile_Position
D $8016 The place in #R$FFE0 for *#R$8015, as the low byte of the
. address and the bit.
W $8016,$02

g $8018 Main Stack Pointer
@ $8018 label=MainStack_Pointer
D $8018 The normal stack pointer, while #R$8D72 is using its own.
W $8018,$02

g $801A Landscape Stack Pointer
@ $801A label=LandscapeStack_Pointer
D $801A The stack pointer for #R$8D72, while it's waiting.
W $801A,$02

g $801C New Column Pointer
@ $801C label=NewColumn_Pointer
D $801C Points to the tiles for the next column to scroll onto the screen.
W $801C,$02

g $801E Landscape Column
@ $801E label=LandscapeColumn
D $801E Where the next piece of the landscape will be drawn.
  $801E,$01

g $801F Columns Scrolled
@ $801F label=ColumnsScrolled
D $801F How many columns have scrolled since a piece of the landscape was last
. drawn.
  $801F,$01

g $8020 Landscape Drawing Flag
@ $8020 label=LandscapeDrawingFlag
D $8020 Set to #N$FF while a piece of the landscape is being drawn.
  $8020,$01

g $8021 Optional Parts
@ $8021 label=OptionalParts
D $8021 Which optional parts of the landscape pieces to draw.
  $8021,$01

g $8022 Collision Column Pointer
@ $8022 label=CollisionColumn_Pointer
D $8022 Used to find the landscape which is behind an object.
W $8022,$02

g $8024 Graphics Queue
@ $8024 label=GraphicsQueue_Next
D $8024 Enemy graphics which are waiting for #R$ACA6 to prepare them.
  $8024,$01 The next entry to prepare.
@ $8025 label=GraphicsQueue_Free
  $8025,$01 The next free entry.
N $8026 Each entry is a graphic number, and the address of the sprite to
. prepare.
@ $8026 label=GraphicsQueue
  $8026,$01
W $8027,$02
L $8026,$03,$08,$02

g $803E New Enemy
@ $803E label=NewEnemy
D $803E A template for the enemies in a new wave. #R$91EC fills it in, then
. copies it for each one.
W $803E,$02
  $8040,$01
W $8041,$04,$02
  $8045,$02
W $8047,$02
  $8049,$03
W $804C,$08,$02
  $8054,$07
W $805B,$02
  $805D,$0A
W $8067,$02
  $8069,$01

g $806A New Enemy Patterns
@ $806A label=NewEnemy_Patterns
D $806A The movement pattern for each enemy in a new wave.
  $806A,$08

g $8072 Enemies Available
@ $8072 label=EnemiesAvailable
D $8072 How many more enemies there's room for.
  $8072,$01

g $8073 Waves Available
@ $8073 label=WavesAvailable
D $8073 How many more waves there's room for.
  $8073,$01

g $8074 Enemy Shots Available
@ $8074 label=EnemyShotsAvailable
D $8074 How many more shots the enemies can have on-screen.
  $8074,$01

g $8075 Active Waves
@ $8075 label=ActiveWaves
D $8075 The number of enemies left (or #N$FF if it isn't in use), the bonus
. and the enemy type for each wave.
  $8075,$12,$03

g $8087 Enemy Graphics Memory
@ $8087 label=EnemyGraphicsMemory
D $8087 Has a bit set for each part of the enemy graphics memory which is in
. use.
  $8087,$01

b $8088 Enemy Sprite Choices
@ $8088 label=Table_EnemySpriteChoices
D $8088 Which sprite to use for each value of *#R$8087, or #N$00 if there
. isn't enough memory. The lower half of the byte is for normal enemies, and the
. upper half is for wide ones.
  $8088,$10

b $8098 Large Enemy Shapes
@ $8098 label=Data_LargeEnemyShapes_First
D $8098 Which tiles are used in the two large enemies. There's a byte for each
. column, with a bit for each row.
  $8098,$09
@ $80A1 label=Data_LargeEnemyShapes_Second
  $80A1,$09

g $80AA Print Position
@ $80AA label=PrintPosition
D $80AA Address in the attribute buffer of the next character to print.
W $80AA,$02

g $80AC Print Colour
@ $80AC label=PrintColour
D $80AC Attribute byte used for printing.
  $80AC,$01

g $80AD Print Control Code
@ $80AD label=PrintControlCode
D $80AD The last character which was printed. If it's below #N$20 it's a
. control code, which is waiting for its value.
  $80AD,$01

g $80AE Text Colours Pointer
@ $80AE label=TextColours_Pointer
D $80AE The colours for #R$A512 to use, with one for each line of the picture.
W $80AE,$02

g $80B0 Text Colours Height
@ $80B0 label=TextColours_Height
D $80B0 How many lines of the picture #R$A512 colours in.
  $80B0,$01

g $80B1 Colour Pattern Pointer
@ $80B1 label=ColourPattern_Pointer
D $80B1 The pattern for #R$A5B0 to use.
W $80B1,$02

u $80B3
  $80B3,$06

g $80B9 Text Colours Timer
@ $80B9 label=TextColours_Timer
D $80B9 Counts down the frames that a screen using #R$A512 has to stay up for.
  $80B9,$01

g $80BA Laser Shots Available
@ $80BA label=LaserShotsAvailable
D $80BA How many more laser shots the player can have on-screen.
  $80BA,$01

g $80BB Enemies Hit
@ $80BB label=EnemiesHit
D $80BB Has a bit set for each enemy or enemy shot which the ship or its laser
. has hit.
  $80BB,$01

g $80BC Power-Up Colour
@ $80BC label=PowerUpColour
D $80BC The colour of the power-ups, which changes between #COLOUR($08),
. #COLOUR$10 and #COLOUR$18 on every interrupt.
  $80BC,$01

g $80BD Power-Ups Showing
@ $80BD label=PowerUpsShowing
D $80BD Has a bit set for each enemy object which has turned into a power-up.
  $80BD,$01

g $80BE Explosions Showing
@ $80BE label=ExplosionsShowing
D $80BE Has a bit set for each enemy object which has turned into an explosion.
  $80BE,$01

g $80BF Ship Trail Position
@ $80BF label=ShipTrail_Position
D $80BF Which entry of #R$80C0 to use next.
  $80BF,$01

g $80C0 Ship Trail
@ $80C0 label=ShipTrail
D $80C0 The last eight positions of the ship, as horizontal and vertical
. co-ordinates.
W $80C0,$20,$04

g $80E0 Missile Target Pointer
@ $80E0 label=MissileTarget_Pointer
D $80E0 The enemy which the homing missiles are locked on to.
W $80E0,$02

g $80E2 Missile Target
@ $80E2 label=MissileTarget
D $80E2 The bit for the enemy at *#R$80E0, or #N$00 if there isn't a target.
  $80E2,$01

g $80E3 Enemies Hit By Missile
@ $80E3 label=EnemiesHitByMissile
D $80E3 Has a bit set for each enemy which the homing missile is touching.
  $80E3,$01

g $80E4 Enemies In Markers
@ $80E4 label=EnemiesInMarkers
D $80E4 Has a bit set for each enemy which is inside the corner markers.
  $80E4,$01

g $80E5 Enemies Hit By Weapon
@ $80E5 label=EnemiesHitByWeapon
D $80E5 Has a bit set for each enemy which the bombs or the seeker missile are
. touching.
  $80E5,$01

g $80E6 Power Down Timer
@ $80E6 label=PowerDownTimer
D $80E6 Each time this reaches #N$00 the ship loses some laser power and speed.
  $80E6,$01

g $80E7 Enemy Fire Column
@ $80E7 label=EnemyFireColumn
D $80E7 An enemy which reaches this column fires without leaving it to chance.
. It's #N$FF when the player isn't powerful enough for this to happen.
  $80E7,$01

g $80E8 Enemy Fire Chance
@ $80E8 label=EnemyFireChance
D $80E8 The higher this is, the more likely an enemy is to fire.
  $80E8,$01

g $80E9 Enemy Type Adjustment
@ $80E9 label=EnemyTypeAdjustment
D $80E9 Added to the enemy type when a wave of enemies is created.
  $80E9,$01

b $80EA Jump Table: Fire Special Weapon
@ $80EA label=JumpTable_FireSpecialWeapon
D $80EA The routine to fire each special weapon, counting from weapon #N$02.
W $80EA,$06,$02

b $80F0 Jump Table: Collect Power-Up
@ $80F0 label=JumpTable_CollectPowerUp
D $80F0 The routine to give the player each of the power-ups.
W $80F0,$02 Speed.
W $80F2,$02 Laser power.
W $80F4,$02 Bombs.
W $80F6,$02 Homing missiles.
W $80F8,$02 Seeker missile.

b $80FA Jump Table: Objects
@ $80FA label=JumpTable_Objects
D $80FA The routine to update each type of object.
W $80FA,$02 #N($00): ship.
W $80FC,$02 #N($01): laser shot.
W $80FE,$02 #N($02): enemy.
W $8100,$02 #N($03): explosion.
W $8102,$02 #N($04): power-up.
W $8104,$02 #N($05): enemy shot.
W $8106,$02 #N($06): corner markers.
W $8108,$02 #N($07): seeker missile.
W $810A,$02 #N($08): enemy which can be locked on to.
W $810C,$02 #N($09): bomb.
W $810E,$02 #N($0A): homing missile.
W $8110,$02 #N($0B): enemy (the same as #N$02).
W $8112,$02 #N($0C): large enemy.

b $8114 Jump Table: Movement Commands
@ $8114 label=JumpTable_MovementCommands
D $8114 The routine for each command in the movement patterns, from the lowest
. three bits of the command.
W $8114,$10,$02

b $8124 Jump Table: More Movement Commands
@ $8124 label=JumpTable_MoreMovementCommands
D $8124 The routines for command #N$07 from #R$8114, which uses the next four
. bits to choose one of these.
W $8124,$20,$02

b $8144 Sine Table
@ $8144 label=Table_Sine
D $8144 How far to move in each of the #N$40 directions. Direction #N$00 is to
. the right, and they go clockwise. Going back a quarter of the way through the
. table gives the vertical distance.
  $8144,$40,$10

g $8184 Fire Timer
@ $8184 label=FireTimer
D $8184 How long fire has been held down, or #N$00 if it isn't.
  $8184,$01

g $8185 Fire Changed Flag
@ $8185 label=FireChangedFlag
D $8185 Set to #N$FF whenever fire is pressed or released.
  $8185,$01

g $8186 Direction Controls
@ $8186 label=DirectionControls
D $8186 The directions being pressed. Bit 0 is right, bit 1 is left, bit 2 is
. down and bit 3 is up.
  $8186,$01

g $8187 Control Flags
@ $8187 label=ControlFlags
D $8187 Bit 0 is set if the player is using a joystick.
  $8187,$01

g $8188 Defined Keys
@ $8188 label=DefinedKeys
D $8188 The port and bit of each key, for fire, up, down, left and right.
  $8188,$0A,$02

b $8192 Keyboard Ports
@ $8192 label=Table_KeyboardPorts
D $8192 The keyboard rows which can be used when defining keys. Both rows of
. numbers are left out, as those keys always work.
  $8192,$06

b $8198 Key Names
@ $8198 label=Table_KeyNames
D $8198 The character for each key, with five for each keyboard row. Anything
. below #N$04 is a key whose name is a message, counting from message #N$09.
  $8198,$01 CAPS SHIFT.
T $8199,$1D
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$1D)))(key-names-1)
  $81B6,$01 ENTER.
T $81B7,$04
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$04)))(key-names-2)
  $81BB,$01 SPACE.
  $81BC,$01 SYMBOL SHIFT.
T $81BD,$03
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$03)))(key-names-3)

b $81C0 Life Icon Offsets
@ $81C0 label=Table_LifeIconOffsets
D $81C0 The distance from each life icon on the status panel to the next.
  $81C0,$05

g $81C5 Waiting Tasks
@ $81C5 label=WaitingTasks
D $81C5 Each bit which is set asks #R$AC07 to run one of the tasks at #R$81C7.
  $81C5,$01

g $81C6 Allowed Tasks
@ $81C6 label=AllowedTasks
D $81C6 Tasks whose bit is reset have to wait. A task uses this to stop itself
. being interrupted by less important ones.
  $81C6,$01

b $81C7 Jump Table: Tasks
@ $81C7 label=JumpTable_Tasks
D $81C7 The routines for the bits in *#R$81C5, from bit 7 down to bit 0.
W $81C7,$02 Bit 7.
W $81C9,$02 Bit 6.
W $81CB,$02 Bit 5.
W $81CD,$02 Bit 4.
W $81CF,$02 Bit 3.
W $81D1,$02 Bit 2: show the selected power-up.
W $81D3,$02 Bit 1: update the score.
W $81D5,$02 Bit 0: play a sound effect.

g $81D7 Level State
@ $81D7 label=LevelState
D $81D7 How far the current player has got through their level.
  $81D7,$01
N $81D8 Points to the next command in the level's script.
@ $81D8 label=LevelScript_Pointer
W $81D8,$02
N $81DA Bit 5 is set while the landscape is scrolling.
@ $81DA label=LevelFlags
  $81DA,$01
N $81DB How many columns of the landscape have scrolled past.
@ $81DB label=LandscapeDistance
W $81DB,$02
N $81DD Which landscape to draw.
@ $81DD label=LandscapeNumber
  $81DD,$01
N $81DE Added to the chance of an enemy firing, so that some levels are harder.
@ $81DE label=LevelDifficulty
  $81DE,$01
N $81DF Points to the top of the level script's stack.
@ $81DF label=LevelScriptStack_Pointer
W $81DF,$02
N $81E1 Counts up to the delay before the next command in the level's script.
@ $81E1 label=LevelScript_Delay
  $81E1,$01
N $81E2 The flags from the last script command which had a result.
@ $81E2 label=LevelScript_Flags
  $81E2,$01
N $81E3 Set to #N$FF by the level script to start the landscape scrolling.
@ $81E3 label=ScrollStartFlag
  $81E3,$01
N $81E4 Counts down while part of the level's script is repeated.
@ $81E4 label=LevelScript_RepeatCounter
W $81E4,$02
N $81E6 The script's own stack, for the call and return commands. It's filled
. from the end backwards.
@ $81E6 label=LevelScript_Stack
W $81E6,$10,$02
N $81F6 Copied along with the rest of the level state, but not used for
. anything.
  $81F6,$04

b $81FA Default Level State
@ $81FA label=Data_DefaultLevelState
D $81FA The rest of the level state at the start of every level. #R$B062 adds
. it after the eight bytes from #R$6B2D.
W $81FA,$02 The initial value of *#R$81DF.
  $81FC,$03

b $81FF Jump Table: Level Script Commands
@ $81FF label=JumpTable_LevelScriptCommands
D $81FF The routine for each command in the level scripts.
W $81FF,$24,$02

b $8223 Jump Table: Level Script Conditions
@ $8223 label=JumpTable_LevelScriptConditions
D $8223 The routine for each condition in the level scripts.
W $8223,$02 Always.
W $8225,$02 Zero.
W $8227,$02 Not zero.
W $8229,$02 Carry.
W $822B,$02 No carry.
W $822D,$02 Positive.
W $822F,$02 Negative.

b $8231 Points
@ $8231 label=Table_Points
D $8231 The number of points for each award, as eight BCD digits.
  $8231,$30,$04

b $8261 Messaging
@ $8261 label=Messaging_HighScores
D $8261 The high scores, followed by the text for the rest of the game. The
. text is shown as it looks when it's printed by #R$A321, which makes the ROM
. font bolder. On some screens, #R$A512 also gives each line of the picture its
. own colour.
N $8261 Each high score starts with control codes for the position, followed
. by the initials and the score. The #N$1B and #N$08 print message #N($08),
. which is the line of full stops.
  $8261,$02 Row: #N(#PEEK(#PC+$01)).
  $8263,$02 Column: #N(#PEEK(#PC+$01)).
T $8265,$03
. #FONT#($D000,attr=$46,chars=$00(#STR(#PC,$04,$03)))(text-ego)
  $8268,$02 Print message #N(#PEEK(#PC+$01)).
  $826A,$01 Terminator.
  $826B,$04 Score.
  $826F,$02 Row: #N(#PEEK(#PC+$01)).
  $8271,$02 Column: #N(#PEEK(#PC+$01)).
T $8273,$03
. #FONT#($D000,attr=$46,chars=$00(#STR(#PC,$04,$03)))(text-dfr)
  $8276,$02 Print message #N(#PEEK(#PC+$01)).
  $8278,$01 Terminator.
  $8279,$04 Score.
  $827D,$02 Row: #N(#PEEK(#PC+$01)).
  $827F,$02 Column: #N(#PEEK(#PC+$01)).
T $8281,$03
. #FONT#($D000,attr=$46,chars=$00(#STR(#PC,$04,$03)))(text-bav)
  $8284,$02 Print message #N(#PEEK(#PC+$01)).
  $8286,$01 Terminator.
  $8287,$04 Score.
  $828B,$02 Row: #N(#PEEK(#PC+$01)).
  $828D,$02 Column: #N(#PEEK(#PC+$01)).
T $828F,$03
. #FONT#($D000,attr=$46,chars=$00(#STR(#PC,$04,$03)))(text-hnr)
  $8292,$02 Print message #N(#PEEK(#PC+$01)).
  $8294,$01 Terminator.
  $8295,$04 Score.
  $8299,$02 Row: #N(#PEEK(#PC+$01)).
  $829B,$02 Column: #N(#PEEK(#PC+$01)).
T $829D,$03
. #FONT#($D000,attr=$46,chars=$00(#STR(#PC,$04,$03)))(text-bmr)
  $82A0,$02 Print message #N(#PEEK(#PC+$01)).
  $82A2,$01 Terminator.
  $82A3,$04 Score.
N $82A7 The colours for the first rows of a screen of text, one for each line.
. A value of #N$80 or more means that the next colour is used for that many
. lines, after taking away #N$80. The patterns all repeat after their
. terminators.
@ $82A7 label=Data_TextColours_Title
  $82A7,$26
  $82CD,$01 Terminator.
N $82CE The colours for the rest of the screen.
@ $82CE label=Data_TextColours_Main
  $82CE,$08
  $82D6,$01 Terminator.
N $82D7 The colours for the "SELECTIONS" screen, and for a key which has been
. defined.
@ $82D7 label=Data_TextColours_Selected
  $82D7,$08
  $82DF,$01 Terminator.
N $82E0 The colours which move behind the number of players.
@ $82E0 label=Data_TextColours_Moving
  $82E0,$0D
N $82ED The messages are numbered from #N($00), and are separated by
. terminators.
@ $82ED label=Messaging_FirstTerminator
  $82ED,$01 Terminator.
N $82EE Message #N$00: the Zynaps logo.
@ $82EE label=Messaging_Logo
  $82EE,$02 Column: #N(#PEEK(#PC+$01)).
  $82F0,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $82F2,$04
  $82F6,$02 Move across: #N(#PEEK(#PC+$01)).
  $82F8,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $82FA,$08
  $8302,$02 Move across: #N(#PEEK(#PC+$01)).
  $8304,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $8306,$07
T $830D,$01
  $830E,$02 Move across: #N(#PEEK(#PC+$01)).
  $8310,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $8312,$02
T $8314,$02
  $8316,$01
  $8317,$01 Terminator.
N $8318 Message #N$01: the logo at the top of the screen.
@ $8318 label=Messaging_LogoAtTop
  $8318,$02 Row: #N(#PEEK(#PC+$01)).
  $831A,$02 Print message #N(#PEEK(#PC+$01)).
  $831C,$01 Terminator.
N $831D Message #N$02: the Hewson logo.
@ $831D label=Messaging_HewsonLogo
  $831D,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $831F,$02 Column: #N(#PEEK(#PC+$01)).
  $8321,$08
  $8329,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $832B,$02 Column: #N(#PEEK(#PC+$01)).
  $832D,$02 Move down: #N(#PEEK(#PC+$01)).
  $832F,$08
  $8337,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $8339,$02 Column: #N(#PEEK(#PC+$01)).
  $833B,$02 Move down: #N(#PEEK(#PC+$01)).
  $833D,$08
  $8345,$01 Terminator.
N $8346 Message #N$03: part of a chain, leaning to the left.
@ $8346 label=Messaging_ChainLeft
  $8346,$02
  $8348,$02 Move across: #N(#PEEK(#PC+$01)).
  $834A,$02 Move down: #N(#PEEK(#PC+$01)).
  $834C,$02
  $834E,$02 Move across: #N(#PEEK(#PC+$01)).
  $8350,$02 Move down: #N(#PEEK(#PC+$01)).
  $8352,$01 Terminator.
N $8353 Message #N$04: part of a chain, leaning to the right.
@ $8353 label=Messaging_ChainRight
  $8353,$02
  $8355,$02 Move across: #N(#PEEK(#PC+$01)).
  $8357,$02 Move down: #N(#PEEK(#PC+$01)).
  $8359,$02
T $835B,$01
  $835C,$02 Move across: #N(#PEEK(#PC+$01)).
  $835E,$02 Move down: #N(#PEEK(#PC+$01)).
  $8360,$01 Terminator.
N $8361 Message #N$05: a whole chain, leaning to the left.
@ $8361 label=Messaging_WholeChainLeft
  $8361,$02 Print message #N(#PEEK(#PC+$01)).
  $8363,$02 Print message #N(#PEEK(#PC+$01)).
  $8365,$02 Print message #N(#PEEK(#PC+$01)).
  $8367,$02 Print message #N(#PEEK(#PC+$01)).
  $8369,$02 Print message #N(#PEEK(#PC+$01)).
  $836B,$01 Terminator.
N $836C Message #N$06: a whole chain, leaning to the right.
@ $836C label=Messaging_WholeChainRight
  $836C,$02 Print message #N(#PEEK(#PC+$01)).
  $836E,$02 Print message #N(#PEEK(#PC+$01)).
  $8370,$02 Print message #N(#PEEK(#PC+$01)).
  $8372,$02 Print message #N(#PEEK(#PC+$01)).
  $8374,$02 Print message #N(#PEEK(#PC+$01)).
  $8376,$01 Terminator.
N $8377 Message #N$07: the background for the title screen and high scores,
. with both logos and the chains.
@ $8377 label=Messaging_Background
  $8377,$02 Column: #N(#PEEK(#PC+$01)).
  $8379,$02 Row: #N(#PEEK(#PC+$01)).
  $837B,$02 Print message #N(#PEEK(#PC+$01)).
  $837D,$02 Column: #N(#PEEK(#PC+$01)).
  $837F,$02 Row: #N(#PEEK(#PC+$01)).
  $8381,$02 Print message #N(#PEEK(#PC+$01)).
  $8383,$02 Column: #N(#PEEK(#PC+$01)).
  $8385,$02 Row: #N(#PEEK(#PC+$01)).
  $8387,$02 Print message #N(#PEEK(#PC+$01)).
  $8389,$02 Column: #N(#PEEK(#PC+$01)).
  $838B,$02 Row: #N(#PEEK(#PC+$01)).
  $838D,$02 Print message #N(#PEEK(#PC+$01)).
  $838F,$02 Print message #N(#PEEK(#PC+$01)).
  $8391,$02 Row: #N(#PEEK(#PC+$01)).
  $8393,$02 Print message #N(#PEEK(#PC+$01)).
  $8395,$01 Terminator.
N $8396 Message #N$08: the line of full stops for each high score.
@ $8396 label=Messaging_ScoreFullStops
  $8396,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
T $8398,$05
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$05)))(text-full-stops)
  $839D,$01 Terminator.
N $839E Message #N$09: the name of CAPS SHIFT.
@ $839E label=Messaging_CapsShift
T $839E,$02
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$02)))(text-cs)
  $83A0,$01 Terminator.
N $83A1 Message #N$0A: the name of SYMBOL SHIFT.
@ $83A1 label=Messaging_SymbolShift
T $83A1,$02
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$02)))(text-ss)
  $83A3,$01 Terminator.
N $83A4 Message #N$0B: the name of SPACE.
@ $83A4 label=Messaging_Space
T $83A4,$02
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$02)))(text-sp)
  $83A6,$01 Terminator.
N $83A7 Message #N$0C: the name of ENTER.
@ $83A7 label=Messaging_Enter
T $83A7,$02
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$02)))(text-en)
  $83A9,$01 Terminator.
N $83AA Message #N$0D: the heading for defining the keys.
@ $83AA label=Messaging_KeyboardDefinition
  $83AA,$02 Row: #N(#PEEK(#PC+$01)).
  $83AC,$02 Print message #N(#PEEK(#PC+$01)).
  $83AE,$02 Column: #N(#PEEK(#PC+$01)).
  $83B0,$02 Row: #N(#PEEK(#PC+$01)).
T $83B2,$14
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$14)))(text-keyboard-definition)
  $83C6,$01 Terminator.
N $83C7 Message #N$0E: fire.
@ $83C7 label=Messaging_Fire
  $83C7,$02 Column: #N(#PEEK(#PC+$01)).
  $83C9,$02 Move down: #N(#PEEK(#PC+$01)).
T $83CB,$04
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$04)))(text-fire)
  $83CF,$02 Column: #N(#PEEK(#PC+$01)).
  $83D1,$01 Terminator.
N $83D2 Message #N$0F: up.
@ $83D2 label=Messaging_Up
  $83D2,$02 Column: #N(#PEEK(#PC+$01)).
  $83D4,$02 Move down: #N(#PEEK(#PC+$01)).
T $83D6,$02
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$02)))(text-up)
  $83D8,$02 Column: #N(#PEEK(#PC+$01)).
  $83DA,$01 Terminator.
N $83DB Message #N$10: down.
@ $83DB label=Messaging_Down
  $83DB,$02 Column: #N(#PEEK(#PC+$01)).
  $83DD,$02 Move down: #N(#PEEK(#PC+$01)).
T $83DF,$04
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$04)))(text-down)
  $83E3,$02 Column: #N(#PEEK(#PC+$01)).
  $83E5,$01 Terminator.
N $83E6 Message #N$11: left.
@ $83E6 label=Messaging_Left
  $83E6,$02 Column: #N(#PEEK(#PC+$01)).
  $83E8,$02 Move down: #N(#PEEK(#PC+$01)).
T $83EA,$04
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$04)))(text-left)
  $83EE,$02 Column: #N(#PEEK(#PC+$01)).
  $83F0,$01 Terminator.
N $83F1 Message #N$12: right.
@ $83F1 label=Messaging_Right
  $83F1,$02 Column: #N(#PEEK(#PC+$01)).
  $83F3,$02 Move down: #N(#PEEK(#PC+$01)).
T $83F5,$05
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$05)))(text-right)
  $83FA,$02 Column: #N(#PEEK(#PC+$01)).
  $83FC,$01 Terminator.
N $83FD Message #N$13: the number of players.
@ $83FD label=Messaging_Selections
  $83FD,$02 Row: #N(#PEEK(#PC+$01)).
  $83FF,$02 Print message #N(#PEEK(#PC+$01)).
  $8401,$02 Column: #N(#PEEK(#PC+$01)).
  $8403,$02 Row: #N(#PEEK(#PC+$01)).
T $8405,$0A
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$0A)))(text-selections)
  $840F,$02 Row: #N(#PEEK(#PC+$01)).
  $8411,$02 Column: #N(#PEEK(#PC+$01)).
T $8413,$08
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$08)))(text-1-player)
  $841B,$02 Row: #N(#PEEK(#PC+$01)).
  $841D,$02 Column: #N(#PEEK(#PC+$01)).
T $841F,$0A
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$0A)))(text-2-players)
  $8429,$01 Terminator.
N $842A Message #N$14: the name under "BY" on the title screen.
@ $842A label=Messaging_DominicRobinson
  $842A,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $842C,$02 Column: #N(#PEEK(#PC+$01)).
  $842E,$02 Move down: #N(#PEEK(#PC+$01)).
T $8430,$10
. #FONT#($D000,attr=$46,chars=$00(#STR(#PC,$04,$10)))(text-dominic-robinson)
  $8440,$01 Terminator.
N $8441 Message #N$15: the title screen.
@ $8441 label=Messaging_TitleScreen
  $8441,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $8443,$02 Print message #N(#PEEK(#PC+$01)).
  $8445,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $8447,$02 Column: #N(#PEEK(#PC+$01)).
  $8449,$02 Row: #N(#PEEK(#PC+$01)).
T $844B,$02
. #FONT#($D000,attr=$05,chars=$00(#STR(#PC,$04,$02)))(text-by)
  $844D,$02 Print message #N(#PEEK(#PC+$01)).
  $844F,$02 Row: #N(#PEEK(#PC+$01)).
  $8451,$02 Print message #N(#PEEK(#PC+$01)).
  $8453,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $8455,$02 Column: #N(#PEEK(#PC+$01)).
  $8457,$02 Row: #N(#PEEK(#PC+$01)).
T $8459,$08
. #FONT#($D000,attr=$05,chars=$00(#STR(#PC,$04,$08)))(text-graphics)
  $8461,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $8463,$02 Column: #N(#PEEK(#PC+$01)).
  $8465,$02 Move down: #N(#PEEK(#PC+$01)).
T $8467,$0A
. #FONT#($D000,attr=$46,chars=$00(#STR(#PC,$04,$0A)))(text-steve-crow)
  $8471,$02 Print message #N(#PEEK(#PC+$01)).
  $8473,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $8475,$02 Column: #N(#PEEK(#PC+$01)).
  $8477,$02 Row: #N(#PEEK(#PC+$01)).
T $8479,$05
. #FONT#($D000,attr=$05,chars=$00(#STR(#PC,$04,$05)))(text-music)
  $847E,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $8480,$02 Column: #N(#PEEK(#PC+$01)).
  $8482,$02 Move down: #N(#PEEK(#PC+$01)).
T $8484,$0C
. #FONT#($D000,attr=$46,chars=$00(#STR(#PC,$04,$0C)))(text-steve-turner)
  $8490,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $8492,$02 Column: #N(#PEEK(#PC+$01)).
  $8494,$02 Row: #N(#PEEK(#PC+$01)).
T $8496,$09
. #FONT#($D000,attr=$03,chars=$00(#STR(#PC,$04,$09)))(text-copyright)
  $849F,$02 Column: #N(#PEEK(#PC+$01)).
T $84A1,$0B
. #FONT#($D000,attr=$03,chars=$00(#STR(#PC,$04,$0B)))(text-hewson-1987)
  $84AC,$01 Terminator.
N $84AD Message #N$16: the high scores screen.
@ $84AD label=Messaging_HighScoreScreen
  $84AD,$02 COLOUR: #COLOUR(#PEEK(#PC+$01)).
  $84AF,$02 Print message #N(#PEEK(#PC+$01)).
  $84B1,$01 Terminator.
N $84B2 Message #N$17: the player number.
@ $84B2 label=Messaging_Player
  $84B2,$02 Column: #N(#PEEK(#PC+$01)).
T $84B4,$07
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$07)))(text-player)
N $84BB The number is replaced by #R$B023.
@ $84BB label=Messaging_PlayerNumber
T $84BB,$01
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$01)))(text-player-number)
  $84BC,$01 Terminator.
N $84BD Message #N$18: shown before each life.
@ $84BD label=Messaging_PrepareForCombat
  $84BD,$02 Row: #N(#PEEK(#PC+$01)).
  $84BF,$02 Column: #N(#PEEK(#PC+$01)).
T $84C1,$12
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$12)))(text-prepare-for-combat)
  $84D3,$02 Row: #N(#PEEK(#PC+$01)).
  $84D5,$02 Print message #N(#PEEK(#PC+$01)).
  $84D7,$01 Terminator.
N $84D8 Message #N$19: the heading for a new high score.
@ $84D8 label=Messaging_RoleOfHonour
  $84D8,$02 Print message #N(#PEEK(#PC+$01)).
  $84DA,$02 Row: #N(#PEEK(#PC+$01)).
  $84DC,$02 Column: #N(#PEEK(#PC+$01)).
T $84DE,$0E
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$0E)))(text-role-of-honour)
  $84EC,$02 Row: #N(#PEEK(#PC+$01)).
  $84EE,$02 Print message #N(#PEEK(#PC+$01)).
  $84F0,$01 Terminator.
N $84F1 Message #N$1A: when a score isn't good enough.
@ $84F1 label=Messaging_Unranked
  $84F1,$02 Row: #N(#PEEK(#PC+$01)).
  $84F3,$02 Column: #N(#PEEK(#PC+$01)).
T $84F5,$08
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$08)))(text-unranked)
  $84FD,$01 Terminator.
N $84FE Message #N$1B: when a score is good enough.
@ $84FE label=Messaging_EnterYourInitials
  $84FE,$02 Row: #N(#PEEK(#PC+$01)).
  $8500,$02 Column: #N(#PEEK(#PC+$01)).
T $8502,$13
. #FONT#($D000,attr=$45,chars=$00(#STR(#PC,$04,$13)))(text-enter-your-initials)
  $8515,$01 Terminator.

c $8516 Set Up Interrupts
@ $8516 label=SetUp_Interrupts
D $8516 Points the interrupts at #R$A9E4, and seeds the random number generator.
  $8516,$01 Disable interrupts while they're being changed.
  $8517,$04 Set the interrupt page to #N$FE.
  $851B,$02 Switch to interrupt mode 2.
N $851D Every entry in the vector table is the same byte, so whatever is on
. the data bus, the interrupt always goes to #R$FDFD.
  $851D,$05 Fill the vector table at #R$FE00 with #N$FD.
N $8522 The table needs an entry for every value that could be on the data bus.
@ $8522 label=SetUp_Interrupts_Loop
  $8522,$04 Repeat until #N$0100 bytes have been written.
  $8526,$02 Write the last byte of the vector table.
  $8528,$05 Write the opcode for a jump instruction to *#R$FDFD.
  $852D,$06 Point the jump to #R$A9E4.
N $8533 Combine the first five bytes of the ROM with the refresh register,
. which is different each time.
  $8533,$03 Point #REGhl at the start of the ROM, #SKOOLKID$0000(START).
  $8536,$03 Point #REGde at #R$7F71.
  $8539,$02 Set a counter for #N$05 seeds.
N $853B Each of the seeds uses a different ROM byte.
@ $853B label=SetUp_Seeds_Loop
  $853B,$04 Write the refresh register combined with the ROM byte to the seed.
  $853F,$02 Move to the next ROM byte and the next seed.
  $8541,$02 Decrease the counter and loop back to #R$853B until all of the seeds
. are set.
  $8543,$01 Return.

c $8544 Get Random Number
@ $8544 label=Get_RandomNumber
D $8544 Generates a random number from the five seeds at #R$7F71. All of the
. other registers are preserved.
R $8544 O:A Random number
  $8544,$0B Store #REGhl, #REGde and #REGbc in the instructions which restore
. them at the end.
  $854F,$05 Rotate the last seed right, through the carry flag.
  $8554,$05 Fetch the fourth seed, and store half of it in #REGd.
  $8559,$08 Fetch the third seed, and store it multiplied by #N$10 in #REGb.
  $8561,$04 Move the second seed into the third.
  $8565,$08 Keep only the upper half of the second seed, moved into the lower
. half.
  $856D,$03 Combine the three values to make the new random number.
  $8570,$03 Move the old third seed into the fourth.
  $8573,$06 Move the first seed into the second.
  $8579,$04 Write the random number to the first seed.
  $857D,$03 Move the old fourth seed into the fifth.
  $8580,$01 Copy the random number into #REGa.
  $8581,$09 Restore #REGbc, #REGde and #REGhl. The values are written here at
. the start of the routine.
  $858A,$01 Return.

c $858B Clear Screen
@ $858B label=Clear_Screen
D $858B Fades out whatever is on the screen, then clears it to black.
  $858B,$03 Call #R$85AD.
  $858E,$09 Prepare to clear all #N$0300 bytes from #N$5800 (attribute buffer).
  $8597,$02 Wait for the next frame.
  $8599,$03 Set the border colour to #INK$00.
  $859C,$04 Write #COLOUR$00 to the whole attribute buffer.
  $85A0,$0C Clear all #N$1800 bytes from #N$4000 (screen buffer).
  $85AC,$01 Return.

c $85AD Fade Screen
@ $85AD label=Fade_Screen
D $85AD Fades the screen to black in four steps, by removing more of each
. colour every time.
  $85AD,$02 Set a counter for #N$04 steps.
  $85AF,$02 Start by keeping all of the INK, but no PAPER, BRIGHT or FLASH.
  $85B1,$01 Enable interrupts.
N $85B2 Each step goes over all of the colours, taking out more of the INK
. than the last one.
@ $85B2 label=Fade_Screen_Step
  $85B2,$02 Set a counter for the #N$03 sections of the attribute buffer.
  $85B4,$03 Point #REGhl at #N$5800 (attribute buffer).
  $85B7,$03 Wait for three frames.
N $85BA There are #N$0100 colours in each section.
@ $85BA label=Fade_Screen_Loop
  $85BA,$03 Keep only the parts of the colour which are left at this step.
  $85BD,$04 Move along the section, and loop back to #R$85BA until it's
. finished.
  $85C1,$03 Move to the next section, and loop back to #R$85BA until all three
. are finished.
  $85C4,$02 Remove one more bit of the INK for the next step.
  $85C6,$03 Decrease the step counter and loop back to #R$85B2 until it's zero.
  $85C9,$01 Return.

c $85CA Draw Playing Area
@ $85CA label=Draw_PlayingArea
D $85CA Draws all #N$12 rows of the playing area. Each row is drawn completely
. before the next one, in the order of colours, landscape, sprites and star, and
. always takes about the same time.
N $85CA The stack pointer is used to read the data, so interrupts have to stay
. off until this has finished.
  $85CA,$04 Store the stack pointer in the instruction which restores it at
. #R$85E0.
  $85CE,$04 Clear the time left over from the row before.
  $85D2,$05 Write #N$12 to *#R$7F6F.
  $85D7,$04 Point #REGix at the first row in #R$F12C.
  $85DB,$02 Point the stack pointer at the row as well.
  $85DD,$03 Jump to #R$86CE.
N $85E0 All of the rows are finished.
@ $85E0 label=Draw_PlayingArea_Finish
  $85E0,$03 Restore the stack pointer. The value is written here at the start of
. the routine.
  $85E3,$01 Return.
N $85E4 A run of landscape tiles which doesn't draw anything. Every row's list
. ends here, and it carries on with the sprites.
@ $85E4 label=LandscapeRun_End
W $85E4,$02 The address of the code which follows.
B $85E6,$01
N $85E7 The landscape is finished, so draw the sprites which are on this row.
@ $85E7 label=Draw_Row_Sprites
  $85E7,$02 Load the time left over from the row before. The value is written
. here at #R$86BD.
  $85E9,$04 Add the number of landscape tiles on this row, and keep the total in
. #REGa'.
  $85ED,$07 Jump to #R$867B if there aren't any sprites on this row.
  $85F4,$02 Copy the high byte of the screen address into #REGc, and set a
. counter for the sprites.
  $85F6,$07 Point the stack pointer at the first sprite.
  $85FD,$05 Load the high byte of the attribute buffer address into #REGh'.
N $8602 Every sprite entry starts with the address of the next instruction, so
. this return carries straight on.
@ $8602 label=Draw_Row_SpriteLoop
  $8602,$01 Fetch the address from the entry and jump to it.
N $8603 Draw one character row of a sprite.
@ $8603 label=Draw_Sprite
  $8603,$02 Fetch the address of the graphics.
  $8605,$03 Fetch the colour and the width.
  $8608,$01 Fetch the size of each column and the screen column.
  $8609,$04 Store the size of each column in the instruction at #R$866C.
  $860D,$03 Load the screen column into both sets of registers.
  $8610,$01 Fetch the address of the next sprite.
N $8611 Look at the colour which is already there, to decide how to draw this
. character block.
@ $8611 label=Draw_Sprite_BlockLoop
  $8611,$02 Point the stack pointer at the graphics.
  $8613,$01 Fetch the current colour.
  $8614,$02,b$01 Keep only bits 0-5, for the INK and PAPER.
  $8616,$03 Jump to #R$8621 if the block is empty.
  $8619,$08 Jump to #R$8643 if the PAPER isn't black, as there's another sprite
. here. Otherwise it's landscape, so jump to #R$863E.
N $8621 Nothing is here, so the graphics can just be copied. The sprites are
. inverted, with the colour in the PAPER.
@ $8621 label=Draw_Sprite_Empty
  $8621,$03 Count another character block.
  $8624,$01 Write the sprite's colour.
  $8625,$01 Move to the next column in the attribute buffer.
  $8626,$02 Set the high byte of the screen address.
  $8628,$04 Copy the first two lines.
  $862C,$05 Copy the third and fourth lines.
  $8631,$05 Copy the fifth and sixth lines.
  $8636,$05 Copy the last two lines.
  $863B,$03 Jump to #R$866C.
N $863E Landscape is in front of the sprites, so don't draw anything.
@ $863E label=Draw_Sprite_Behind
  $863E,$02 Move to the next column in the attribute buffer.
  $8640,$03 Jump to #R$866C.
N $8643 There's another sprite here, so combine the two and leave the colour
. alone.
@ $8643 label=Draw_Sprite_Combine
  $8643,$03 Count another character block.
  $8646,$01 Move to the next column in the attribute buffer.
  $8647,$02 Set the high byte of the screen address.
  $8649,$09 Combine the first two lines.
  $8652,$09 Combine the third and fourth lines.
  $865B,$09 Combine the fifth and sixth lines.
  $8664,$08 Combine the last two lines.
N $866C Every character block ends up here, whether or not anything was drawn
. in it.
@ $866C label=Draw_Sprite_NextBlock
  $866C,$05 Move to the next column of the graphics. The size is written here at
. #R$8609.
  $8671,$02 Move to the next screen column.
  $8673,$02 Decrease the width counter and loop back to #R$8611 until the sprite
. is finished.
  $8675,$04 Point the stack pointer at the next sprite, and switch to the shadow
. registers.
  $8679,$02 Decrease the sprite counter and loop back to #R$8602 until all of
. the sprites are drawn.
N $867B Draw the star for this row.
@ $867B label=Draw_Row_Star
  $867B,$08 Point the stack pointer at the star. The row's address is written
. here at #R$86E2.
  $8683,$02 Fetch the position, colour and flags of the star.
  $8685,$02 Jump to #R$86B0 if it's behind the landscape.
  $8687,$02 Copy the colour into #REGc and the pixel into #REGb.
  $8689,$07 Jump to #R$86A7 if there's a sprite here.
  $8690,$01 Write the star's colour.
  $8691,$04 Point #REGhl at the screen, and load an empty byte.
  $8695,$06 Clear the first three lines.
  $869B,$02 Write the star to the fourth line.
  $869D,$07 Clear the last four lines.
  $86A4,$03 Jump to #R$86B0.
N $86A7 There's a sprite here, so only change the star's own pixel.
@ $86A7 label=Draw_Row_StarOverSprite
  $86A7,$06 Point #REGhl at the fourth line of the character block.
  $86AD,$03 Flip the pixel.
N $86B0 Every row needs to take the same time, to stay ahead of the television
. picture. Wait if there wasn't much to draw.
@ $86B0 label=Draw_Row_TestTime
  $86B0,$06 Jump to #R$86BD if at least #N$04 character blocks were drawn.
N $86B6 This row was quicker than usual, so use up the time which the missing
. blocks would have taken.
@ $86B6 label=Draw_Row_Wait
  $86B6,$02 Set a short delay.
N $86B8 This does nothing except use up time.
@ $86B8 label=Draw_Row_Wait_Loop
  $86B8,$02 Decrease the delay and loop back to #R$86B8 until it's zero.
  $86BA,$03 Loop back to #R$86B6 for each character block which wasn't drawn.
N $86BD This row is finished.
@ $86BD label=Draw_Row_Next
  $86BD,$03 Carry any extra time over to the next row, at #R$85E7.
  $86C0,$07 Move to the next row.
  $86C7,$07 Jump to #R$85E0 if that was the last row.
N $86CE Get everything that's needed for the next row, and draw its colours
. before anything else.
@ $86CE label=Draw_Row
M $86CE,$0B Make a noise if *#R$7F7F is set for this interrupt.
  $86CE,$04 Fetch *#R$7F7E.
  $86D2,$02,b$01 Flip bits 3-4, for the speaker.
  $86D4,$01 Write it back.
  $86D5,$04 Combine it with *#R$7F7F and send it to the speaker.
  $86D9,$04 Keep *#R$7F6A in #REGa'.
  $86DD,$05 Fetch the row's colours, attribute buffer address, screen address
. and first run of tiles.
  $86E2,$04 Store the position in the row in the instruction which restores it
. at #R$867B.
N $86E6 Copy the #N$20 colours from right to left. There's no loop, as this
. has to be as fast as possible.
  $86E6,$02 Point the stack pointer after the last column.
  $86E8,$01 Point #REGhl at the last colour.
  $86E9,$4F Copy all of the colours to the attribute buffer.
  $8738,$01 Load the low byte of the screen address into #REGa.
  $8739,$02 Set #REGc so that copying a line of tiles doesn't change #REGb.
N $873B Each run of tiles starts with the address of the routine which draws
. it, so jumping to a run is just a return.
  $873B,$02 Point the stack pointer at the first run.
  $873D,$01 Fetch the address from the run and jump to it.

c $873E Draw Four Tiles
@ $873E label=Draw_FourTiles
D $873E Draws a run of four landscape tiles, going from left to right and back
. again on alternate lines.
R $873E A Low byte of the screen address
R $873E A' High byte of the tiles
R $873E B High byte of the screen address
R $873E SP Pointer to the rest of the run
  $873E,$04 Fetch the first tile and the gap before it, and point #REGde at the
. screen.
  $8742,$03 Point #REGhl at the first tile.
  $8745,$0A Copy the first line.
  $874F,$0A Copy the second line.
  $8759,$0A Copy the third line.
  $8763,$0A Copy the fourth line.
  $876D,$0A Copy the fifth line.
  $8777,$0A Copy the sixth line.
  $8781,$0A Copy the seventh line.
  $878B,$01 Keep the last column for the next run.
  $878C,$08 Copy the last line.
  $8794,$02 Point the stack pointer at the next run.
  $8796,$01 Fetch the address from the run and jump to it.

c $8797 Draw Three Tiles
@ $8797 label=Draw_ThreeTiles
D $8797 The same as #R$873E, but for a run of three tiles.
  $8797,$04 Fetch the first tile and the gap before it, and point #REGde at the
. screen.
  $879B,$03 Point #REGhl at the first tile.
  $879E,$08 Copy the first line.
  $87A6,$08 Copy the second line.
  $87AE,$08 Copy the third line.
  $87B6,$08 Copy the fourth line.
  $87BE,$08 Copy the fifth line.
  $87C6,$08 Copy the sixth line.
  $87CE,$08 Copy the seventh line.
  $87D6,$01 Keep the last column for the next run.
  $87D7,$06 Copy the last line.
  $87DD,$02 Point the stack pointer at the next run.
  $87DF,$01 Fetch the address from the run and jump to it.

c $87E0 Draw Two Tiles
@ $87E0 label=Draw_TwoTiles
D $87E0 The same as #R$873E, but for a run of two tiles.
  $87E0,$04 Fetch the first tile and the gap before it, and point #REGde at the
. screen.
  $87E4,$03 Point #REGhl at the first tile.
  $87E7,$06 Copy the first line.
  $87ED,$06 Copy the second line.
  $87F3,$06 Copy the third line.
  $87F9,$06 Copy the fourth line.
  $87FF,$06 Copy the fifth line.
  $8805,$06 Copy the sixth line.
  $880B,$06 Copy the seventh line.
  $8811,$01 Keep the last column for the next run.
  $8812,$04 Copy the last line.
  $8816,$02 Point the stack pointer at the next run.
  $8818,$01 Fetch the address from the run and jump to it.

c $8819 Draw One Tile
@ $8819 label=Draw_OneTile
D $8819 The same as #R$873E, but for a single tile.
  $8819,$04 Fetch the tile and the gap before it, and point #REGde at the
. screen.
  $881D,$03 Point #REGhl at the tile.
  $8820,$1C Copy the first seven lines.
  $883C,$01 Keep the column for the next run.
  $883D,$02 Copy the last line.
  $883F,$02 Point the stack pointer at the next run.
  $8841,$01 Fetch the address from the run and jump to it.

c $8842 Draw No Tiles
@ $8842 label=Draw_NoTiles
D $8842 Used for a run which has only just been started, and doesn't have any
. tiles yet.
  $8842,$01 Skip the tile and the gap.
  $8843,$02 Point the stack pointer at the next run.
  $8845,$01 Fetch the address from the run and jump to it.

c $8846 Create Stars
@ $8846 label=Create_Stars
D $8846 Gives each row of the playing area a star, with a random position,
. speed and colour.
  $8846,$04 Store the stack pointer in the instruction which restores it at
. #R$8880.
  $884A,$04 Set the parts of the position and speed which are the same for every
. star.
  $884E,$03 Start with the low byte of the screen address for the first row.
  $8851,$01 Switch to the shadow registers.
  $8852,$02 Set a counter for #N$12 rows.
  $8854,$06 Point #REGhl at the end of the first row in #R$F12C, and set the
. size of a row in #REGde.
N $885A The stack is used to write each star backwards.
@ $885A label=Create_Stars_Loop
  $885A,$02 Point the stack pointer at the end of the row, and #REGhl at the end
. of the next one.
  $885C,$05 Get a random number from #R$8544, and keep it in #REGe.
M $8861,$04 Choose a random INK from #INK$04 to #INK($07), with BRIGHT on.
  $8861,$02,b$01 Keep only bits 0-1.
  $8863,$02,b$01 Flip bits 0-2 and 6.
  $8865,$02 Write the colour and the screen address.
  $8867,$03 Move the screen address to the next row.
  $886A,$03 Call #R$8544.
M $886D,$04 Choose a random column.
  $886D,$02,b$01 Keep only bits 0-4.
  $886F,$02 Add #N($10), as that's the left-hand edge of the screen.
  $8871,$02 Write the position.
M $8873,$08 Choose a random speed, which is always to the left.
  $8873,$04 Fetch the first random number, and use different bits of it.
  $8877,$02,b$01 Keep only bits 4-7.
  $8879,$02,b$01 Set bit 7.
  $887B,$02 Write the speed.
  $887D,$01 Switch the registers back.
  $887E,$02 Decrease the counter and loop back to #R$885A until every row has a
. star.
N $8880 Every row has its own star now.
@ $8880 label=Create_Stars_Finish
  $8880,$03 Restore the stack pointer. The value is written here at the start of
. the routine.
  $8883,$01 Return.

u $8884
D $8884 Turns the stars on or off, and creates new ones.
R $8884 A #N$01 to turn the stars on
C $8884,$06 Jump to #R$888E if the stars should be on.
C $888A,$02 Reset bit 7 of *#R$81DA, to hide the stars.
C $888C,$02 Jump to #R$8890.
N $888E The stars should be on.
@ $888E label=Set_Stars_On
C $888E,$02 Set bit 7 of *#R$81DA, to show the stars.
N $8890 The old stars are replaced in both cases.
@ $8890 label=Set_Stars_Create
C $8890,$03 Call #R$8846.
C $8893,$01 Return.

c $8894 Move Stars
@ $8894 label=Move_Stars
D $8894 Moves every star to the left while the landscape is scrolling, and
. works out how to draw it.
N $8894 The stars can be turned off, by changing the instruction which sets
. their pixel to one which resets it.
  $8894,$07 Test bit 7 of *#R$81DA.
  $889B,$04 Use "SET" if the stars are on, or "RES" if they're off.
N $889F The instruction is changed once here, instead of testing the flag for
. every star.
@ $889F label=Move_Stars_SetInstruction
  $889F,$03 Store the choice in the instruction at #R$88F4.
  $88A2,$04 Store the stack pointer in the instruction which restores it at
. #R$890E.
  $88A6,$04 Fetch *#R$81DA.
  $88AA,$02 Set a counter for #N$12 rows.
  $88AC,$09 Point #REGhl at the first star and the stack pointer at the first
. row, in #R$F12C.
N $88B5 There's one star in each row.
@ $88B5 label=Move_Stars_Loop
  $88B5,$03 Fetch the address of the row's colours.
  $88B8,$02 Point the stack pointer at the star, and #REGhl at the next one.
  $88BA,$03 Test if the landscape is scrolling.
  $88BD,$02 Fetch the speed and position of the star.
  $88BF,$03 Add the speed to the position if the landscape is scrolling.
N $88C2 Positions below #N$10 are past the left-hand edge.
@ $88C2 label=Move_Stars_TestEdge
  $88C2,$05 Jump to #R$88E7 if the star is still on the screen.
N $88C7 This star has gone off the left-hand edge, so replace it with a new
. one on the right.
  $88C7,$04 Get a random number from #R$8544, and keep it in #REGc.
  $88CB,$04 Write the new position.
M $88CF,$0A Write a random speed.
  $88CF,$03 Use different bits of the random number.
  $88D2,$02,b$01 Keep only bits 4-7.
  $88D4,$02,b$01 Set bit 7.
  $88D6,$03 Write the speed.
M $88D9,$05 Choose a random INK from #INK$04 to #INK($07), with BRIGHT on.
  $88D9,$01 Fetch the random number.
  $88DA,$02,b$01 Keep only bits 0-1.
  $88DC,$02,b$01 Flip bits 0-2 and 6.
  $88DE,$03 Fetch the position and the screen address.
  $88E1,$04 Write the colour, and put the screen address back.
  $88E5,$02 Set the column to the right-hand edge of the screen.
N $88E7 Work out the star's screen address and pixel.
@ $88E7 label=Move_Stars_Position
  $88E7,$01 Fetch the old screen address.
M $88E8,$05 Change the column in the screen address.
  $88E8,$01 Combine the new column with the old address.
  $88E9,$02,b$01 Keep only bits 0-4.
  $88EB,$02 Write the new low byte of the address.
  $88ED,$03 Start with an empty byte, and fetch the low byte of the position.
  $88F0,$02,b$01 Keep only bits 5-7, for the pixel.
  $88F2,$02 Move them to where the instruction needs them.
N $88F4 The pixel number is part of the instruction, so it has to be written
. into the code.
@ $88F4 label=Move_Stars_Instruction
  $88F4,$02,b$01 Make the instruction for this pixel. The value is changed at
. #R$889F.
  $88F6,$03 Write it to the next instruction.
  $88F9,$02 Set the star's pixel.
N $88FB Stars are behind everything, so they're only drawn where there isn't
. any landscape.
  $88FB,$04 Point #REGde at the colour for the star's column.
  $88FF,$04 Set the carry flag if the column is empty.
  $8903,$02 Fetch the star's colour.
  $8905,$03 Write the colour and flags, the screen address and the position.
  $8908,$03 Move past the star, to the next row.
  $890B,$01 Switch the registers back.
  $890C,$02 Decrease the counter and loop back to #R$88B5 until all of the stars
. are moved.
N $890E All of the stars have been moved.
@ $890E label=Move_Stars_Finish
  $890E,$03 Restore the stack pointer. The value is written here near the start
. of the routine.
  $8911,$01 Return.

c $8912 Find Free Tiles
@ $8912 label=Find_FreeTiles
D $8912 Finds the next unused tiles, to hold the graphics for some new
. landscape.
R $8912 C Number of tiles needed
R $8912 O:DE Address of the first tile
R $8912 O:H Bit for the first tile
R $8912 O:L Low byte of the address for the first tile in #R$FFE0
  $8912,$04 Fetch the position from *#R$8016.
  $8916,$04 Fetch the tile number from *#R$8015.
  $891A,$02 Point #REGhl at the byte with the first tile's bit.
N $891C The bits for neighbouring tiles are in neighbouring bytes, so go
. through all #N$20 bytes before moving to the next bit.
@ $891C label=Find_FreeTiles_Loop
  $891C,$04 Jump to #R$892C if this tile isn't being used.
  $8920,$05 Move to the next tile, and loop back to #R$891C unless that was the
. last byte.
  $8925,$04 Go back to the first byte, and move to the next bit.
  $8929,$03 Jump to #R$891C.
N $892C This tile is free.
@ $892C label=Find_FreeTiles_Found
  $892C,$04 Jump to #R$8945 if there aren't enough tiles left before the end.
  $8930,$02 Stash the position of the first tile on the stack.
  $8932,$03 Write the tile after the last one to *#R$8015.
  $8935,$04 Jump to #R$893D if its bit is in the same set of bytes.
  $8939,$04 Go back to the first byte, and move to the next bit.
N $893D Remember where to start looking the next time.
@ $893D label=Find_FreeTiles_Store
  $893D,$04 Write the new position to *#R$8016.
  $8941,$01 Restore the position of the first tile from the stack.
  $8942,$02 Set the high byte of the tile's address.
  $8944,$01 Return.
N $8945 Go back to the first tile and start again.
@ $8945 label=Find_FreeTiles_Restart
  $8945,$06 Start from the first tile and the first byte, with the next bit.
  $894B,$02 Jump to #R$891C.

c $894D Start New Column
@ $894D label=Start_NewColumn
D $894D Gets ready to make the tiles for the next column of the landscape. The
. work is done by #R$896D, which is called three times for each column.
  $894D,$06 Return if the landscape isn't scrolling.
  $8953,$06 Start with the bottom row in #R$F12C.
  $8959,$0E Point the routine at the bottom row of the new column, from
. *#R$801C.
  $8967,$05 Set the counter for #N$12 rows.
  $896C,$01 Return.

c $896D Make New Column
@ $896D label=Make_NewColumn
D $896D Makes the tiles for up to six rows of the new column, from the bottom
. upwards. The position is kept in the instructions themselves.
  $896D,$04 Load the address of the row.
  $8971,$03 Load the address of the new column in the landscape map.
  $8974,$03 Set a counter for #N$06 rows, and load the number of rows left.
  $8977,$03 Return if all of the rows are done.
N $897A The rows are made one at a time, as each of them has its own run of
. tiles.
@ $897A label=Make_NewColumn_Loop
  $897A,$05 Call #R$899E, keeping the counters.
  $897F,$05 Move up to the next row.
  $8984,$04 Move up a row in the landscape map.
  $8988,$03 Jump to #R$8999 if that was the last row.
  $898B,$05 Move to the page above after every second row.
N $8990 There are six rows in each part of the work.
@ $8990 label=Make_NewColumn_Next
  $8990,$02 Decrease the counter and loop back to #R$897A until all six rows are
. done.
  $8992,$07 Store the position for the next time.
N $8999 Stop for now. The next call carries on from the number of rows which
. are left.
@ $8999 label=Make_NewColumn_Finish
  $8999,$04 Store the number of rows left.
  $899D,$01 Return.

c $899E Add Tile To Row
@ $899E label=Add_TileToRow
D $899E Adds the new column to one row of the landscape.
R $899E HL Pointer to the tile in the landscape map
R $899E IX Pointer to the row in #R$F12C
  $899E,$04 Jump to #R$89C9 if there's a tile here.
  $89A2,$06 Jump to #R$89B1 if a run of tiles has just ended.
  $89A8,$05 Return if the gap is already as wide as the screen.
  $89AD,$03 Make the gap one column wider.
  $89B0,$01 Return.
N $89B1 The tiles are drawn between columns as they scroll, so the last one
. needs an extra tile to finish it off.
@ $89B1 label=Add_TileToRow_EndRun
  $89B1,$06 Jump to #R$89C0 if there's a tile in the next column.
  $89B7,$09 Mark the colour of the column after that, to show that the run has
. ended.
N $89C0 The run always needs one more tile, as the last one is drawn partly in
. the next column.
@ $89C0 label=Add_TileToRow_LastTile
  $89C0,$04 Call #R$89C9 to add the extra tile.
  $89C4,$04 Show that this row isn't in a run any more.
  $89C8,$01 Return.

c $89C9 Make Scrolling Tile
@ $89C9 label=Make_ScrollingTile
D $89C9 Makes a landscape tile at four different positions, two pixels apart.
. Each one joins the right-hand side of the previous tile to the left-hand side
. of this one.
R $89C9 HL Pointer to the tile in the landscape map
R $89C9 IX Pointer to the row in #R$F12C
  $89C9,$09 Point #REGbc' at the previous tile, and #REGde' at the one after it.
  $89D2,$0A Use the empty tile from *#R$7F6D for the previous one if this is the
. start of a run.
N $89DC The previous tile is ready, so make sure that there's somewhere to put
. the new one.
@ $89DC label=Make_ScrollingTile_TestSpace
  $89DC,$05 Show that this row is in a run.
  $89E1,$06 Call #R$8A5A if there isn't any space left in the run.
  $89E7,$02 Stash the landscape map pointer on the stack, and fetch the tile
. number.
  $89E9,$05 Fetch the tile's colour and flags.
  $89EE,$04 Point #REGhl at the tile's graphics, using *#R$7F6D.
N $89F2 The flags are handled by changing the instructions in the loop below.
  $89F2,$05 Read the lines from top to bottom.
  $89F7,$04 Don't mirror the tile.
  $89FB,$04 Jump to #R$8A08 unless the tile should be upside down.
  $89FF,$04 Start with the last line.
  $8A03,$05 Read the lines from bottom to top.
N $8A08 The flip and mirror flags are independent, so a tile can have both.
@ $8A08 label=Make_ScrollingTile_TestMirror
  $8A08,$05 Jump to #R$8A15 unless the tile should be mirrored.
  $8A0D,$05 Change the instruction to one which reads from #REGhl.
  $8A12,$03 Point #REGhl at #R$FB00.
N $8A15 The instructions are ready, so set everything up for copying the tile.
@ $8A15 label=Make_ScrollingTile_Prepare
  $8A15,$05 Remember this tile as the previous one.
  $8A1A,$02 Set a counter for #N$08 lines.
N $8A1C Every line of the tile is needed at all four of its positions.
@ $8A1C label=Make_ScrollingTile_Loop
  $8A1C,$01 Fetch the line of the tile.
N $8A1D The direction depends on whether the tile is upside down.
@ $8A1D label=Make_ScrollingTile_Direction
  $8A1D,$01 Move to the next line. This is changed to go up for a tile which is
. upside down.
  $8A1E,$01 Copy the line into #REGl.
N $8A1F What happens here depends on whether the tile is mirrored.
@ $8A1F label=Make_ScrollingTile_Mirror
  $8A1F,$01 Do nothing. This is changed to fetch the mirrored line for a
. mirrored tile.
  $8A20,$02 Write the line to the first position.
  $8A22,$03 Put the previous tile's line on the left of this one.
  $8A25,$06 Move both lines two pixels, and write the second position.
  $8A2B,$06 Move both lines two more pixels, and write the third position.
  $8A31,$06 Move both lines two more pixels, and write the fourth position.
  $8A37,$04 Go back to the first position, and move to the next line of both
. tiles.
  $8A3B,$03 Decrease the counter and loop back to #R$8A1C until all of the lines
. are done.
N $8A3E Mark the tile as being used, and move on to the next one.
  $8A3E,$0A Set the bit for this tile.
  $8A48,$03 Move to the next byte, and jump to #R$8A51 unless that was the last
. one.
  $8A4B,$06 Go back to the first byte, and move to the next bit.
N $8A51 The next tile in the run always uses the next bit.
@ $8A51 label=Make_ScrollingTile_Finish
  $8A51,$03 Store the new position.
  $8A54,$04 Tell #R$8AED that a tile has been added.
  $8A58,$01 Restore the landscape map pointer from the stack.
  $8A59,$01 Return.

c $8A5A Start New Run
@ $8A5A label=Start_NewRun
D $8A5A Adds a new run of up to four tiles to the end of a row.
R $8A5A HL Pointer to the tile in the landscape map
R $8A5A IX Pointer to the row in #R$F12C
R $8A5A O:DE' Address of the first tile
  $8A5A,$01 Stash the landscape map pointer on the stack.
  $8A5B,$0D Fetch the end of the list from the last run in the row.
  $8A68,$03 Call #R$8AD0.
  $8A6B,$04 Point #REGiy at the new run (using the stack), and stash the address
. of the old link.
  $8A6F,$06 Make this the last run in the row.
  $8A75,$07 Put the end of the list after it.
  $8A7C,$06 Set the gap before the run.
  $8A82,$04 Start with no tiles in the run.
  $8A86,$04 Start the next gap at one column.
  $8A8A,$09 Use #R$8842 to draw the run for now.
  $8A93,$03 Count another run in the row.
N $8A96 An interrupt could draw the row at any time, so it mustn't see half of
. an address.
  $8A96,$01 Restore the address of the old link from the stack.
  $8A97,$04 Disable interrupts and link the new run to the end of the row.
  $8A9B,$08 Enable interrupts again, unless *#R$7F65 shows that this is the last
. interrupt of the four.
N $8AA3 Look ahead in the landscape map, to see how many tiles the run will
. need.
@ $8AA3 label=Start_NewRun_CountTiles
  $8AA3,$02 Fetch the landscape map pointer.
  $8AA5,$02 Set a counter for the largest number of tiles.
N $8AA7 A run is never more than four tiles long.
@ $8AA7 label=Start_NewRun_CountLoop
  $8AA7,$04 Jump to #R$8AB2 if there isn't a tile here.
  $8AAB,$01 Move to the next column.
N $8AAC Both kinds of column count towards the length of the run.
@ $8AAC label=Start_NewRun_CountNext
  $8AAC,$02 Decrease the counter and loop back to #R$8AA7 until all four columns
. are checked.
  $8AAE,$04 Use all #N$04 tiles and jump to #R$8ABA.
N $8AB2 This might only be a gap of one column, which doesn't end the run.
@ $8AB2 label=Start_NewRun_TestGap
  $8AB2,$05 Jump to #R$8AAC if there's a tile in the next column.
  $8AB7,$03 Work out how many tiles there are, with one more to finish off the
. run.
N $8ABA The length of the run is known, so find somewhere to keep that many
. tiles.
@ $8ABA label=Start_NewRun_FindTiles
  $8ABA,$03 Store the number of tiles in the run.
  $8ABD,$07 Call #R$8912 to find space for them, keeping the pointer to the
. previous tile.
  $8AC4,$06 Store the position of the first tile's bit.
  $8ACA,$03 Store the first tile in the run.
  $8ACD,$02 Restore the landscape map pointer from the stack.
  $8ACF,$01 Return.

c $8AD0 Get Free Run
@ $8AD0 label=Get_FreeRun
D $8AD0 Takes the first unused run from the list at *#R$7F68.
R $8AD0 O:DE Pointer to the run
  $8AD0,$01 Stash #REGhl on the stack.
  $8AD1,$06 Fetch the first unused run, and the one after it.
  $8AD7,$04 Write the next one to *#R$7F68.
  $8ADB,$03 Return the first one in #REGde, and restore #REGhl from the stack.
  $8ADE,$01 Return.

c $8ADF Release Run
@ $8ADF label=Release_Run
D $8ADF Puts a run back on the list of unused ones at *#R$7F68.
R $8ADF HL Pointer to the run
  $8ADF,$01 Stash #REGde on the stack.
  $8AE0,$07 Make this the first unused run.
  $8AE7,$04 Point it at the one which used to be first.
  $8AEB,$01 Restore #REGde from the stack.
  $8AEC,$01 Return.

c $8AED Scroll Landscape
@ $8AED label=Scroll_Landscape
D $8AED Moves every row of the landscape one column to the left.
  $8AED,$06 Return if the landscape isn't scrolling.
  $8AF3,$07 Add #N$01 to *#R$81DB.
  $8AFA,$04 Add #N$01 to *#R$801F.
  $8AFE,$04 Write #N$00 to *#R$7F70.
  $8B02,$04 Point #REGix at #R$F12C.
  $8B06,$02 Set a counter for #N$12 rows.
N $8B08 Each row scrolls separately, as they all have different runs of tiles.
@ $8B08 label=Scroll_Landscape_Row
  $8B08,$07 Jump to #R$8BA8 if this row doesn't have any runs of tiles.
N $8B0F Everything in the row is positioned after the first run, so only its
. gap needs to change.
@ $8B0F label=Scroll_Landscape_FirstRun
  $8B0F,$09 Point #REGiy at the first run (using the stack).
  $8B18,$06 Make the gap before it one column smaller, and jump to #R$8B3D if
. there wasn't one.
  $8B1E,$02 Jump to #R$8B8A if there's still a gap.
N $8B20 The first tile has reached the left-hand edge, so it will be the next
. one to go. Work out where its bit is.
  $8B20,$04 Fetch the first tile of the run.
  $8B24,$02,b$01 Keep only bits 0-4.
  $8B26,$05 Store the low byte of the address.
  $8B2B,$01 Fetch the tile again.
  $8B2C,$02,b$01 Keep only bits 5-7.
  $8B2E,$05 Set a counter for the bit.
  $8B33,$02 Start before bit 0.
N $8B35 Turn the bit number into a single bit.
@ $8B35 label=Scroll_Landscape_FindBit
  $8B35,$03 Move to the next bit, and loop back to #R$8B35 until it's the right
. one.
  $8B38,$03 Store the bit.
  $8B3B,$02 Jump to #R$8B8A.
N $8B3D The first tile has gone off the left-hand edge, so it can be used again.
@ $8B3D label=Scroll_Landscape_ReleaseTile
  $8B3D,$04 Put the gap back to zero.
  $8B41,$0B Reset the bit for the tile in #R$FFE0.
  $8B4C,$03 Move to the next byte, and jump to #R$8B55 unless that was the last
. one.
  $8B4F,$06 Go back to the first byte, and move to the next bit.
N $8B55 The tile is no longer needed, so take it out of the run as well.
@ $8B55 label=Scroll_Landscape_RemoveTile
  $8B55,$03 Store the new position.
  $8B58,$03 Take one from the number of tiles in the row.
  $8B5B,$05 Take one from the number of tiles in the run, and jump to #R$8B84 if
. there are any left.
N $8B60 That was the last tile in the run.
  $8B60,$0C Make the next run the first in the row.
  $8B6C,$06 Call #R$8ADF to release this one.
  $8B72,$05 Take one from the number of runs, and jump back to #R$8B0F to move
. the next one if there is one.
  $8B77,$0B Set the row up to have a new run added.
  $8B82,$02 Jump to #R$8BAC.
N $8B84 The run is one tile shorter.
@ $8B84 label=Scroll_Landscape_ShortenRun
  $8B84,$03 Call #R$8C1C.
  $8B87,$03 Start the run at the next tile.
N $8B8A See if #R$89C9 has made a new tile for this row.
@ $8B8A label=Scroll_Landscape_TestNewTile
  $8B8A,$06 Jump to #R$8BAC if there isn't a new tile.
  $8B90,$09 Point #REGiy at the last run (using the stack).
  $8B99,$06 Add one to the number of tiles in the row and the run.
  $8B9F,$03 Call #R$8C1C.
  $8BA2,$04 Show that the new tile has been added.
  $8BA6,$02 Jump to #R$8BAC.
N $8BA8 This row is empty.
@ $8BA8 label=Scroll_Landscape_EmptyRow
  $8BA8,$04 Add #N$01 to *#R$7F70.
N $8BAC The new column shows parts of two tiles, so its colour depends on both
. of them.
@ $8BAC label=Scroll_Landscape_Colour
  $8BAC,$09 Fetch the colours of the last two columns.
  $8BB5,$04 Jump to #R$8BD4 if the new column doesn't have a tile.
  $8BB9,$04 Jump to #R$8BCE if the run has ended.
  $8BBD,$08 Use the BRIGHT setting from the new tile.
N $8BC5 The landscape map keeps its colours in the PAPER, which leaves the
. lower bits free for flags.
@ $8BC5 label=Scroll_Landscape_SetInk
  $8BC5,$04 Move the new tile's colour from the PAPER to the INK.
  $8BC9,$02,b$01 Keep only bits 0-2.
  $8BCB,$01 Combine it with the old colour.
  $8BCC,$02 Jump to #R$8BDC.
N $8BCE Use the new tile's colour for the PAPER.
@ $8BCE label=Scroll_Landscape_SetPaper
  $8BCE,$01 Combine the two colours.
  $8BCF,$02,b$01 Keep only bits 3-6.
  $8BD1,$01 Combine it with the old colour.
  $8BD2,$02 Jump to #R$8BDC.
N $8BD4 There isn't a new tile, but there might be the end of the previous one.
@ $8BD4 label=Scroll_Landscape_NoTile
  $8BD4,$07 Keep all of the old colour, or none of it if the run has ended.
N $8BDB There's nothing left to colour once the run has ended.
@ $8BDB label=Scroll_Landscape_KeepColour
  $8BDB,$01 Apply this to the old colour.
N $8BDC The colour is ready, whichever way it was chosen.
@ $8BDC label=Scroll_Landscape_StoreColour
  $8BDC,$01 Write the colour for the new column.
  $8BDD,$03 Move the row's colours along by one column.
  $8BE0,$09 Move to the next row, and loop back to #R$8B08 until all of the rows
. are done.
  $8BE9,$08 Add #N$01 to *#R$801C and *#R$8022.
N $8BF1 The landscape map goes round and round, so clear a column which will
. soon be used again.
  $8BF1,$06 Look #N$1F columns ahead of *#R$801C.
  $8BF7,$02,b$01 Keep only bits 0-5, which is one row of the map.
  $8BF9,$03 Store the column, and load an empty byte.
  $8BFC,$02 Set a counter for #N$09 pages, with two rows in each.
N $8BFE Each page of the landscape map holds two of the rows.
@ $8BFE label=Scroll_Landscape_ClearLoop
  $8BFE,$0C Clear the tile and colour for both rows.
  $8C0A,$03 Move to the next page, and loop back to #R$8BFE until the whole
. column is clear.
N $8C0D Empty rows take less time, so make up the difference.
  $8C0D,$07 Return if *#R$7F70 isn't more than #N$09.
N $8C14 There's time to use up for each empty row after the first #N($09).
@ $8C14 label=Scroll_Landscape_Wait
  $8C14,$02 Set a short delay.
N $8C16 This does nothing except use up time.
@ $8C16 label=Scroll_Landscape_WaitLoop
  $8C16,$02 Decrease the delay and loop back to #R$8C16 until it's zero.
  $8C18,$03 Loop back to #R$8C14 for each extra row.
  $8C1B,$01 Return.

c $8C1C Set Run Routine
@ $8C1C label=Set_RunRoutine
D $8C1C Chooses the routine to draw a run, depending on how many tiles are in
. it.
R $8C1C IY Pointer to the run
  $8C1C,$0B Look up the number of tiles in #R$8C31.
  $8C27,$09 Store the address of the routine in the run.
  $8C30,$01 Return.

b $8C31 Jump Table: Draw Tiles
@ $8C31 label=JumpTable_DrawTiles
D $8C31 The routine to draw each length of run, from #N$00 to #N$04 tiles.
W $8C31,$0A,$02

c $8C3B Clear Landscape
@ $8C3B label=Clear_Landscape
D $8C3B Empties the landscape, ready to draw it from the beginning of a level.
. This also resets the enemies and the stars.
N $8C3B Link all of the runs together, as none of them are being used.
  $8C3B,$06 Point *#R$7F68 at #R$F800.
  $8C41,$03 Set a counter for #N$5F runs.
N $8C44 Spare runs are kept in a list, so each one needs the address of the
. next.
@ $8C44 label=Clear_Landscape_RunLoop
  $8C44,$08 Point each run at the next one.
  $8C4C,$02 Decrease the counter and loop back to #R$8C44 until the last run.
  $8C4E,$06 Mark the end of the list.
  $8C54,$0D Clear #R$F12C.
  $8C61,$02 Set a counter for #N$12 rows.
  $8C63,$04 Point #REGix at #R$F12C.
  $8C67,$06 Load the screen address of the first row, and the end of a list of
. runs.
  $8C6D,$01 Switch to the shadow registers.
  $8C6E,$06 Load the attribute buffer address of the first row, and the size of
. a row.
  $8C74,$03 Point #REGbc at the colours for the first row.
  $8C77,$01 Switch the registers back.
N $8C78 Set up every row with no runs, and a gap as wide as the screen.
@ $8C78 label=Clear_Landscape_RowLoop
  $8C78,$02 Stash the row counter on the stack, and switch to the shadow
. registers.
  $8C7A,$07 Store the attribute buffer address, and move it to the next row.
  $8C81,$0E Store the address of the colours, and move it to the next row.
  $8C8F,$07 Switch the registers back, and store the screen address.
  $8C96,$06 Start with an empty list of runs.
  $8C9C,$0B Set the row up to have its first run added.
  $8CA7,$04 Start with a gap as wide as the screen.
  $8CAB,$04 Make the first tile start a new run.
  $8CAF,$05 Move the screen address to the next row.
  $8CB4,$02,b$01 Keep only bits 3-7, as each row starts on the first line of a
. character block.
  $8CB6,$06 Move to the next row in #R$F12C.
  $8CBC,$04 Restore the row counter from the stack, and loop back to #R$8C78
. until it's zero.
  $8CC0,$0D Clear the landscape map from #R$B6FF(#N$B700).
  $8CCD,$06 Point *#R$801C at the column after the right-hand edge of the
. screen.
  $8CD3,$06 Reset *#R$8022.
  $8CD9,$0D Mark every tile as unused, from #R$FFE0.
N $8CE6 Fill a table with every byte written backwards, for mirrored graphics.
  $8CE6,$03 Point #REGhl at #R$FB00.
N $8CE9 The table has an entry for every possible byte.
@ $8CE9 label=Clear_Landscape_MirrorByte
  $8CE9,$02 Load a marker, to show when all eight bits have been moved.
N $8CEB The bits come out of one end of the byte and go into the other, which
. puts them in the opposite order.
@ $8CEB label=Clear_Landscape_MirrorLoop
  $8CEB,$05 Move one bit across, and loop back to #R$8CEB until the marker comes
. out.
  $8CF0,$04 Store the byte, and loop back to #R$8CE9 until the table is full.
N $8CF4 Reset everything about the enemies.
  $8CF4,$08 Point #REGhl at #R$8075, and set a counter for #N$06 waves.
N $8CFC New waves look for an unused entry, so all of them have to start that
. way.
@ $8CFC label=Clear_Landscape_WaveLoop
  $8CFC,$05 Mark the wave as unused, and loop back to #R$8CFC until they're all
. done.
  $8D01,$05 Write #N$05 to *#R$8072.
  $8D06,$05 Write #N$06 to *#R$8073.
  $8D0B,$05 Write #N$03 to *#R$8074.
  $8D10,$0A Write #N$00 to *#R$8087, *#R$8024 and *#R$8025.
  $8D1A,$06 Clear both bytes at #R$80BD.
  $8D20,$08 Set a counter for #N$06 sprites, and point #REGhl at the number of
. enemies using the first one in #R$7EF2.
N $8D28 There aren't any enemies now, so nothing can be using the sprites.
@ $8D28 label=Clear_Landscape_SpriteLoop
  $8D28,$04 Mark the sprite as unused, and loop back to #R$8D28 until they're
. all done.
  $8D2C,$01 Disable interrupts, as these routines use the stack pointer to write
. data.
  $8D2D,$03 Call #R$91C6.
  $8D30,$03 Call #R$8846.
  $8D33,$01 Enable interrupts.
  $8D34,$01 Return.

c $8D35 Start Landscape
@ $8D35 label=Start_Landscape
D $8D35 Starts drawing the landscape from the beginning. The routine at
. #R$8D72 has its own stack, so it can stop in the middle and carry on later.
  $8D35,$06 Point *#R$801A at a new stack.
  $8D3B,$06 Put #R$8D72 on it, so that's where it will start.
  $8D41,$04 Clear *#R$8020.
N $8D45 This is called regularly to draw a bit more of the landscape. It draws
. one block each time, until the piece is finished.
@ $8D45 label=Continue_Landscape
  $8D45,$07 Jump to #R$8D60 if a piece is already being drawn.
  $8D4C,$09 Fetch *#R$801F, and return if fewer than #N$10 columns have scrolled
. since the last piece.
  $8D55,$08 Add #N$10 to *#R$801E.
  $8D5D,$03 Set *#R$8020, as a new piece is being drawn.
N $8D60 The drawing code runs on its own stack, so that it can stop at any
. point.
@ $8D60 label=Continue_Landscape_SwitchStack
  $8D60,$04 Store the stack pointer in *#R$8018.
  $8D64,$04 Switch to the stack from *#R$801A.
  $8D68,$01 Return to wherever #R$8D69 was called.

c $8D69 Pause Landscape
@ $8D69 label=Pause_Landscape
D $8D69 Switches back to the normal stack, which returns to whatever called
. #R$8D45.
  $8D69,$04 Store the stack pointer in *#R$801A.
  $8D6D,$04 Restore the normal stack from *#R$8018.
  $8D71,$01 Return.

c $8D72 Draw Landscape
@ $8D72 label=Draw_Landscape
D $8D72 Draws the landscape for the level, over and over again.
  $8D72,$06 Call #R$8D7A with the layout from *#R$81DD.
  $8D78,$02 Jump to #R$8D72.

c $8D7A Draw Landscape Layout
@ $8D7A label=Draw_LandscapeLayout
D $8D7A Works through one of the layouts from #R$732F.
R $8D7A A Layout number
  $8D7A,$0C Look up the layout in #R$72E1.
N $8D86 A layout is a list of pieces, with some instructions mixed in.
@ $8D86 label=Draw_LandscapeLayout_Loop
  $8D86,$06 Fetch the next byte, and jump to #R$8D9A if it isn't a piece number.
  $8D8C,$04 Call #R$8DCA, keeping the layout pointer.
  $8D90,$04 Clear *#R$8020, as the piece is finished.
  $8D94,$03 Call #R$8D69 to wait until the next piece is needed.
  $8D97,$03 Restore the layout pointer from the stack and jump to #R$8D86.
N $8D9A This is an instruction rather than a piece.
@ $8D9A label=Draw_LandscapeLayout_Instruction
  $8D9A,$03 Return if this is the end of the layout.
  $8D9D,$02,b$01 Keep only bits 0-6.
  $8D9F,$02 Jump to #R$8DB9 if this uses another layout.
  $8DA1,$04 Jump to #R$8DB0 if this chooses some colours.
  $8DA5,$02,b$01 Keep only bits 0-3, for the optional parts.
  $8DA7,$07 Move them to the upper half of the byte, and write them to *#R$8021.
  $8DAE,$02 Jump to #R$8D86.
N $8DB0 Choose a set of colours.
@ $8DB0 label=Draw_LandscapeLayout_Colours
  $8DB0,$02,b$01 Keep only bits 0-2, for the set number.
  $8DB2,$05 Call #R$8EC5, keeping the layout pointer.
  $8DB7,$02 Jump to #R$8D86.
N $8DB9 Use another layout, then carry on with this one.
@ $8DB9 label=Draw_LandscapeLayout_Nested
  $8DB9,$03 Fetch the layout number, and stash the pointer on the stack.
  $8DBC,$04 Stash *#R$8021 on the stack.
  $8DC0,$03 Call #R$8D7A.
  $8DC3,$05 Restore *#R$8021 and the pointer from the stack.
  $8DC8,$02 Jump to #R$8D86.

c $8DCA Draw Landscape Piece
@ $8DCA label=Draw_LandscapePiece
D $8DCA Draws all of the blocks in a piece of the landscape into the landscape
. map.
R $8DCA A Piece number
  $8DCA,$06 Return if *#R$7F76 is set.
  $8DD0,$0B Look up the piece in #R$749A.
N $8DDB A piece is made of blocks, but it can use other pieces as well.
@ $8DDB label=Draw_LandscapePiece_Loop
  $8DDB,$06 Fetch the next byte, and jump to #R$8DF4 if this is a block.
  $8DE1,$03 Return if this is the end of the piece.
  $8DE4,$05 Compare the optional parts it belongs to with *#R$8021.
  $8DE9,$02 Fetch the number of the other piece.
  $8DEB,$02 Jump to #R$8DDB if it shouldn't be drawn.
  $8DED,$05 Call #R$8DCA, keeping the pointer.
  $8DF2,$02 Jump to #R$8DDB.
N $8DF4 Draw one block.
@ $8DF4 label=Draw_LandscapePiece_Block
  $8DF4,$02 Copy the row and flags into #REGe.
  $8DF6,$02,b$01 Keep only bits 0-4, for the row.
  $8DF8,$02 Store the row in #REGd, and leave the flags.
  $8DFA,$07 Move the flags to bits 0-2, and store them in the instruction at
. #R$8EAC.
  $8E01,$06 Jump to #R$8E0C if this block should be drawn, using *#R$8021.
  $8E07,$03 Move past the rest of the block.
  $8E0A,$02 Jump to #R$8DDB.
N $8E0C Work out where the block goes. The changes for flipped blocks are made
. to the instructions in #R$8EA1.
@ $8E0C label=Draw_LandscapePiece_Position
  $8E0C,$02 Fetch the column.
  $8E0E,$02,b$01 Keep only bits 0-3.
  $8E10,$04 Store the column, fetch the block number and stash the piece pointer
. on the stack.
  $8E14,$0E Look up the block in #R$7783.
  $8E22,$06 Draw from left to right, and jump to #R$8E2E unless the block is
. mirrored.
  $8E28,$06 Start #N$07 columns further along, and draw from right to left.
N $8E2E The same change is made to two instructions, one for the tiles and one
. for the colours.
@ $8E2E label=Draw_LandscapePiece_SetDirection
  $8E2E,$08 Change the instructions which move to the next column.
  $8E36,$06 Jump to #R$8E4A if the block is upside down.
  $8E3C,$03 Draw from top to bottom.
  $8E3F,$07 Jump to #R$8E47 if the block goes past the bottom of the landscape.
  $8E46,$01 All of the rows fit.
N $8E47 The part of the block which is below the landscape is left out.
@ $8E47 label=Draw_LandscapePiece_CropRows
  $8E47,$03 Use only the rows which fit, and jump to #R$8E54.
N $8E4A An upside down block starts at the bottom.
@ $8E4A label=Draw_LandscapePiece_UpsideDown
  $8E4A,$04 Start with the last row.
  $8E4E,$05 Draw from bottom to top.
  $8E53,$01 Fetch the number of rows.
N $8E54 The size and direction are known, so work out where to start.
@ $8E54 label=Draw_LandscapePiece_FindAddress
  $8E54,$03 Set a counter for the rows.
  $8E57,$04 Work out whether to start with an odd or an even row, and stash it
. on the stack.
  $8E5B,$0A Point #REGde at the row in the landscape map.
  $8E65,$05 Add the column, using *#R$801E.
  $8E6A,$04 Point #REGbc at the colours for the same position.
  $8E6E,$02 Restore the first row from the stack, and move past the number of
. rows.
  $8E70,$03 Point #REGhl' at #R$FFD8.
  $8E73,$02 Jump to #R$8E87 if it's the second row of a page.
N $8E75 There are two rows in every page, so they're drawn in pairs.
@ $8E75 label=Draw_LandscapePiece_RowLoop
  $8E75,$06 Call #R$8EA1, keeping the position.
  $8E7B,$07 Move to the other row.
  $8E82,$03 Decrease the row counter, and jump to #R$8E87 if there are more.
  $8E85,$02 Jump to #R$8E99.
N $8E87 Draw the other row of the pair.
@ $8E87 label=Draw_LandscapePiece_SecondRow
  $8E87,$06 Call #R$8EA1, keeping the position.
  $8E8D,$07 Move to the other row.
N $8E94 The direction depends on whether the block is upside down.
@ $8E94 label=Draw_LandscapePiece_NextPage
  $8E94,$02 Move to the next page. This is changed to go up for a block which is
. upside down.
  $8E96,$03 Decrease the row counter and loop back to #R$8E75 until the block is
. finished.
N $8E99 That's enough work for now.
@ $8E99 label=Draw_LandscapePiece_Pause
  $8E99,$04 Call #R$8D69 to wait until the next time.
  $8E9D,$04 Restore the piece pointer from the stack and jump to #R$8DDB.

c $8EA1 Draw Landscape Block Row
@ $8EA1 label=Draw_LandscapeBlockRow
D $8EA1 Draws one row of a block into the landscape map.
R $8EA1 BC Pointer to the colours in the landscape map
R $8EA1 DE Pointer to the tiles in the landscape map
R $8EA1 HL Pointer to the row
R $8EA1 O:HL Pointer to the next row
  $8EA1,$06 Fetch the colour, and jump to #R$8EAC if it can be used as it is.
  $8EA7,$05 Look up the colour in the current set.
N $8EAC The flags for flipping the tiles are kept in the same byte as the
. colour.
@ $8EAC label=Draw_LandscapeBlockRow_AddFlags
  $8EAC,$02,b$01 Add the flags. The value is written here at #R$8DFA.
  $8EAE,$03 Store the result in the instruction which writes it.
  $8EB1,$02 Fetch the byte which says where the tiles are.
N $8EB3 The byte has one bit for each column of the block.
@ $8EB3 label=Draw_LandscapeBlockRow_Loop
  $8EB3,$03 Jump to #R$8EBE if there isn't a tile here.
  $8EB6,$04 Copy the tile into the landscape map, keeping the other bits.
  $8EBA,$04 Write the colour and flags.
N $8EBE The byte is empty once all of its tiles have been drawn.
@ $8EBE label=Draw_LandscapeBlockRow_Next
  $8EBE,$01 Return if there aren't any more tiles in the row.
N $8EBF The direction depends on whether the block is mirrored.
@ $8EBF label=Draw_LandscapeBlockRow_MoveTile
  $8EBF,$01 Move to the next tile. This is changed to go left for a mirrored
. block.
N $8EC0 The colours have to go the same way as the tiles.
@ $8EC0 label=Draw_LandscapeBlockRow_MoveColour
  $8EC0,$01 Move to the next colour. This is changed in the same way.
  $8EC1,$03 Jump to #R$8EB3.
N $8EC4 Nothing gets here, as the row always ends above.
  $8EC4,$01 Return.

c $8EC5 Set Landscape Colours
@ $8EC5 label=Set_LandscapeColours
D $8EC5 Copies a set of colours from #R$72A9 to #R$FFD8.
R $8EC5 A Set number
  $8EC5,$04 Multiply the set number by #N$08.
  $8EC9,$02,b$01 Keep only bits 0-2, for the high byte.
  $8ECB,$07 Point #REGhl at the set.
  $8ED2,$08 Copy the #N$08 colours.
  $8EDA,$01 Return.

c $8EDB Copy Enemy Tiles
@ $8EDB label=Copy_EnemyTiles
D $8EDB Copies the tiles for an enemy into its sprite, inverting them and
. leaving an empty row and column to move into.
R $8EDB B Height in tiles
R $8EDB C Width in tiles
R $8EDB DE Pointer to the sprite's memory
R $8EDB HL Pointer to the tiles
N $8EDB The empty tile before the graphics shows when the sprite isn't lined
. up with a character row.
  $8EDB,$0A Clear the tile before the graphics, keeping the tile pointer.
N $8EE5 The tiles go down each column in turn, so copy them in the same order.
@ $8EE5 label=Copy_EnemyTiles_ColumnLoop
  $8EE5,$01 Stash the size on the stack.
N $8EE6 Each column is copied from top to bottom.
@ $8EE6 label=Copy_EnemyTiles_TileLoop
  $8EE6,$03 Stash the tile counter on the stack, and set a counter for #N$08
. lines.
N $8EE9 The tiles are stored normally, but sprites have to be inverted.
@ $8EE9 label=Copy_EnemyTiles_LineLoop
  $8EE9,$07 Copy and invert the line, and loop back to #R$8EE9 until the tile is
. done.
  $8EF0,$03 Restore the tile counter from the stack, and loop back to #R$8EE6
. until the column is done.
  $8EF3,$03 Call #R$8EFF for the empty row.
  $8EF6,$04 Restore the size from the stack, and loop back to #R$8EE5 until all
. of the columns are done.
N $8EFA The sprite also needs an empty column on the right, to move into.
@ $8EFA label=Copy_EnemyTiles_EmptyLoop
  $8EFA,$05 Call #R$8EFF for all but the last tile of the empty column.
N $8EFF This is also used on its own, to write a single empty tile.
@ $8EFF label=Write_EmptyTile
  $8EFF,$04 Keep #REGaf, stash #REGbc on the stack and set a counter for #N$08
. lines.
  $8F03,$02 Load an empty line, which has every bit set as sprites are inverted.
N $8F05 The memory could still hold an older sprite, so even an empty tile has
. to be written.
@ $8F05 label=Write_EmptyTile_Loop
  $8F05,$04 Write the line, and loop back to #R$8F05 until the tile is done.
  $8F09,$02 Restore #REGbc from the stack, then restore #REGaf.
  $8F0B,$01 Return.

c $8F0C Copy Large Enemy
@ $8F0C label=Copy_LargeEnemy
D $8F0C Copies one of the two large enemies to where the landscape tiles
. normally go.
R $8F0C A #N$01 for the first large enemy, or #N$02 for the second
  $8F0C,$06 Clear the tile before the graphics.
  $8F12,$03 Jump to #R$8F23 if this is the second large enemy.
  $8F15,$04 Point #REGhl' at the tiles for the first large enemy.
  $8F19,$05 These tiles are stored one after another, so set the instructions to
. move along one byte.
  $8F1E,$05 Point #REGhl at #R$8098 and jump to #R$8F2F.
N $8F23 The second large enemy is stored with the landscape tiles, where the
. lines are a page apart.
@ $8F23 label=Copy_LargeEnemy_Second
  $8F23,$04 Point #REGhl' at the tiles for the second large enemy.
  $8F27,$05 Set the instructions to move along one page, then go back for the
. next tile.
  $8F2C,$03 Point #REGhl at #R$80A1.
N $8F2F Both enemies are copied in the same way from here.
@ $8F2F label=Copy_LargeEnemy_Prepare
  $8F2F,$07 Change the instructions in #R$8F4B.
  $8F36,$02 Set a counter for #N$09 columns.
N $8F38 Each column has a byte for its shape, with one bit for each tile.
@ $8F38 label=Copy_LargeEnemy_ColumnLoop
  $8F38,$04 Fetch the shape of the column, and set a counter for #N$07 rows.
N $8F3C Empty tiles aren't stored, so the shape shows where they go.
@ $8F3C label=Copy_LargeEnemy_TileLoop
  $8F3C,$02 Move the next bit of the shape into the carry flag.
  $8F3E,$03 Call #R$8EFF if this tile is empty.
  $8F41,$03 Call #R$8F4B if it isn't.
  $8F44,$03 Decrease the row counter and loop back to #R$8F3C until the column
. is done.
  $8F47,$03 Decrease the column counter and loop back to #R$8F38 until all of
. the columns are done.
  $8F4A,$01 Return.

c $8F4B Copy Large Enemy Tile
@ $8F4B label=Copy_LargeEnemyTile
D $8F4B Copies and inverts one tile of a large enemy.
R $8F4B DE Pointer to the sprite's memory
R $8F4B HL Pointer to the tile
R $8F4B O:HL Pointer to the next tile
  $8F4B,$03 Keep #REGaf, and set a counter for #N$08 lines.
  $8F4E,$01 Keep the page, for finding the next tile.
N $8F4F The tiles are stored normally, but sprites have to be inverted.
@ $8F4F label=Copy_LargeEnemyTile_Loop
  $8F4F,$03 Copy and invert the line.
N $8F52 The lines are either one byte apart or one page apart, depending on
. the enemy.
@ $8F52 label=Copy_LargeEnemyTile_NextLine
  $8F52,$01 Move to the next line. This is changed by #R$8F0C.
  $8F53,$03 Move to the next byte of the sprite, and loop back to #R$8F4F until
. the tile is done.
N $8F56 This is where the two enemies' tiles are stored differently.
@ $8F56 label=Copy_LargeEnemyTile_NextTile
  $8F56,$02 Move to the next tile. This is changed by #R$8F0C.
  $8F58,$01 Restore #REGaf.
  $8F59,$01 Return.

c $8F5A Move Graphics Right
@ $8F5A label=Move_GraphicsRight
D $8F5A Moves the graphics for a sprite one pixel to the right. Anything which
. goes off the right-hand side comes back on the left.
R $8F5A B Width in character blocks
R $8F5A C Bytes in each column
R $8F5A HL Pointer to the graphics
  $8F5A,$03 Set the distance between the columns.
N $8F5D Each line is moved on its own, starting from the left-hand column.
@ $8F5D label=Move_GraphicsRight_LineLoop
  $8F5D,$02 Stash the counters and the line's address on the stack.
  $8F5F,$01 Start with an empty pixel.
N $8F60 The pixel which leaves one column goes into the next one.
@ $8F60 label=Move_GraphicsRight_ColumnLoop
  $8F60,$04 Move the byte one pixel right, bringing in the last pixel of the one
. before.
  $8F64,$03 Move to the next column, and loop back to #R$8F60 until the line is
. done.
  $8F67,$03 Put the last pixel into the first column.
  $8F6A,$05 Move to the next line, and loop back to #R$8F5D until all of the
. lines are done.
  $8F6F,$01 Return.

c $8F70 Clear Row Sprites
@ $8F70 label=Clear_RowSprites
D $8F70 Clears the number of sprites on each of the #N$12 rows in #R$F12C.
  $8F70,$07 Point #REGhl at the number for the first row, and set the size of a
. row in #REGde.
  $8F77,$23 Clear the number for every row.
  $8F9A,$01 Return.

c $8F9B Place Sprites
@ $8F9B label=Place_Sprites
D $8F9B Works out which rows every active object is on, ready for #R$85CA to
. draw them.
  $8F9B,$03 Call #R$8F70.
  $8F9E,$06 Start with the last object, at #R$F600, and set a counter for #N$10
. objects.
N $8FA4 Only active objects are drawn, so skip the others.
@ $8FA4 label=Place_Sprites_Loop
  $8FA4,$06 Jump to #R$8FAF if the object isn't active.
  $8FAA,$05 Call #R$8FC2, keeping the counter.
N $8FAF The objects are placed from the last to the first, so the ship is
. drawn first and keeps its own colour.
@ $8FAF label=Place_Sprites_Next
  $8FAF,$05 Move to the object before this one.
M $8FB4,$0B Make a noise if *#R$7F83 is set for this interrupt.
  $8FB4,$04 Fetch *#R$7F82.
  $8FB8,$02,b$01 Flip bits 3-4, for the speaker.
  $8FBA,$01 Write it back.
  $8FBB,$04 Combine it with *#R$7F83 and send it to the speaker.
  $8FBF,$02 Decrease the counter and loop back to #R$8FA4 until all of the
. objects are done.
  $8FC1,$01 Return.

c $8FC2 Place Sprite
@ $8FC2 label=Place_Sprite
D $8FC2 Adds an object to every row that it touches in #R$F12C, after cutting
. off anything beyond the edges of the screen.
R $8FC2 IY Pointer to the object
  $8FC2,$02 Stash the object pointer on the stack.
  $8FC4,$04 Store the stack pointer in the instruction which restores it at
. #R$90A4.
  $8FC8,$07 Point the stack pointer at the object's sprite.
  $8FCF,$05 Fetch the address of the graphics, the distance between frames and
. the frame number.
N $8FD4 The frames are all the same size, and stored one after another.
@ $8FD4 label=Place_Sprite_FrameLoop
  $8FD4,$03 Move to the next frame, and loop back to #R$8FD4 until it's the
. right one.
  $8FD7,$02 Fetch the distance between the pixel positions.
  $8FD9,$06 Fetch the pixel within the column.
  $8FDF,$02 Keep only the positions that this sprite has.
  $8FE1,$03 Jump to #R$8FE7 if it's the first position.
N $8FE4 There's a separate copy of the graphics for each pixel position.
@ $8FE4 label=Place_Sprite_PositionLoop
  $8FE4,$03 Move to the next position, and loop back to #R$8FE4 until it's the
. right one.
N $8FE7 Columns are counted from #N($10), so that objects can be partly off
. the left-hand edge.
@ $8FE7 label=Place_Sprite_TestLeft
  $8FE7,$05 Work out the screen column.
  $8FEC,$04 Fetch the size of each column and the width.
  $8FF0,$03 Jump to #R$9004 unless the left-hand side is off the screen.
  $8FF3,$06 Jump to #R$90AA if all of it is off the screen.
  $8FF9,$01 Set a counter for the columns which can't be seen.
N $8FFA The hidden columns come first in the graphics.
@ $8FFA label=Place_Sprite_LeftLoop
  $8FFA,$03 Skip a column of the graphics, and loop back to #R$8FFA until the
. first one which can be seen.
  $8FFD,$04 Take the hidden columns off the width.
  $9001,$03 Start at the left-hand edge and jump to #R$9013.
N $9004 See if it goes past the right-hand edge.
@ $9004 label=Place_Sprite_TestRight
  $9004,$06 Jump to #R$9012 if all of it is on the screen.
  $900A,$04 Jump to #R$90AA if all of it is off the screen.
  $900E,$04 Take the hidden columns off the width.
N $9012 The left-hand side is on the screen, so the sprite starts in its own
. column.
@ $9012 label=Place_Sprite_SetColumn
  $9012,$01 Fetch the screen column.
N $9013 At least some of the sprite can be seen.
@ $9013 label=Place_Sprite_OnScreen
  $9013,$04 Mark the object as being on the screen.
  $9017,$03 Store the width, the size of each column and the screen column.
M $901A,$0F Move the graphics down by the line within the row.
  $901A,$06 Fetch the vertical position.
  $9020,$02,b$01 Keep only bits 0-2, for the line.
  $9022,$07 Take it away from the address of the graphics.
N $9029 The screen address is made from the row and the column.
@ $9029 label=Place_Sprite_ScreenAddress
M $9029,$0D Work out the low byte of the screen address.
  $9029,$06 Fetch the row, and add one for the row above the playing area.
  $902F,$02,b$01 Keep only bits 0-2.
  $9031,$05 Combine it with the column.
  $9036,$05 Fetch the row again and the object's colour, then switch to the
. shadow registers.
  $903B,$07 Point the stack pointer at the object's entries in #R$F62C.
  $9042,$0C Point #REGhl at the number of sprites for the row in #R$F12C.
  $904E,$07 Fetch the byte which says which of the sprite's rows to draw, and
. set the distance to the next row.
  $9055,$03 Jump to #R$90A4 if there aren't any.
  $9058,$03 Jump to #R$9067 if the first one is drawn.
N $905B Rows which aren't drawn still have an entry, so move past those.
@ $905B label=Place_Sprite_SkipRow
  $905B,$04 Move to the next entry.
  $905F,$03 Move to the next row.
  $9062,$05 Loop back to #R$905B until there's a row which should be drawn.
N $9067 The entries are written backwards, so start from the end.
@ $9067 label=Place_Sprite_FirstEntry
  $9067,$08 Point the stack pointer at the end of the entry.
N $906F Each character row that the sprite touches gets its own entry.
@ $906F label=Place_Sprite_RowLoop
  $906F,$02 Add one to the number of sprites on this row.
  $9071,$05 Write the address of the sprite which was already first on this row.
  $9076,$04 Write the position, the width and colour, and the address of the
. graphics.
  $907A,$04 Move the screen address to the next row.
  $907E,$07 Move the graphics to the next row.
N $9085 The entry is filled in, so add it to the list for this row.
@ $9085 label=Place_Sprite_LinkEntry
  $9085,$09 Skip the address of the drawing code, and jump to #R$9095 if the
. entry isn't needed.
  $908E,$03 Store the address of the row in the next instruction.
  $9091,$04 Make this the first sprite on the row.
N $9095 The next entry is the one for the row underneath.
@ $9095 label=Place_Sprite_NextRow
  $9095,$01 Move to the next row.
  $9096,$04 Fetch the address of the next entry.
  $909A,$07 Point the stack pointer at the end of it.
  $90A1,$03 Jump to #R$906F until all of the rows are done.
N $90A4 The sprite has been added to all of its rows.
@ $90A4 label=Place_Sprite_Finish
  $90A4,$03 Restore the stack pointer. The value is written here near the start
. of the routine.
  $90A7,$02 Restore the object pointer from the stack.
  $90A9,$01 Return.
N $90AA The object can't be seen at all.
@ $90AA label=Place_Sprite_OffScreen
  $90AA,$04 Mark the object as being off the screen.
  $90AE,$04 Restore the stack pointer from the instruction at #R$90A4.
  $90B2,$02 Restore the object pointer from the stack.
  $90B4,$01 Return.

u $90B5
D $90B5 Looks for an object which isn't active.
R $90B5 O:F Carry flag set if every object is active
R $90B5 O:IY Pointer to the object
C $90B5,$0A Point #REGiy at #R$F36C, and set a counter for #N$10 objects.
N $90BF Any object which isn't active will do.
@ $90BF label=Find_FreeObject_Loop
C $90BF,$06 Jump to #R$90CA if this object isn't active.
C $90C5,$04 Move to the next object, and loop back to #R$90BF until they've all
. been checked.
C $90C9,$01 Set the carry flag, as they're all active.
N $90CA The carry flag is already clear if one was found.
@ $90CA label=Find_FreeObject_Return
C $90CA,$01 Return.

c $90CB Mark Enemy Positions
@ $90CB label=Mark_EnemyPositions
D $90CB Marks every column and row which the enemies and their shots are in,
. so that #R$9150 can see what the player's objects are touching. Each of them
. has its own bit.
  $90CB,$04 Store the stack pointer in the instruction which restores it at
. #R$9143.
  $90CF,$03 Start with bit 0, for the first enemy.
  $90D2,$09 Point #REGiy at #R$F398, and set a counter for #N$08 objects.
N $90DB Only objects which are on the screen can touch anything.
@ $90DB label=Mark_EnemyPositions_Loop
  $90DB,$0D Jump to #R$913C unless the object is active and on the screen.
N $90E8 Mark the columns first, in #R$FC00. There are four bytes for each one.
  $90E8,$05 Fetch the object's sprite.
  $90ED,$02 Fetch the horizontal position.
  $90EF,$02,b$01 Keep only bits 6-7, for the part of the column.
  $90F1,$03 Combine it with the column to make the first position.
  $90F4,$04 Set a counter from the width of the sprite.
  $90F8,$05 Point #REGhl at the position, and set the distance between columns.
N $90FD An object can be several columns wide, so mark all of them.
@ $90FD label=Mark_EnemyPositions_ColumnLoop
  $90FD,$03 Set the object's bit.
  $9100,$05 Move to the next column, and loop back to #R$90FD until the last
. one.
  $9105,$04 Set the bit just before the end as well.
N $9109 Now mark the rows in #R$FD00. There are eight bytes for each one.
  $9109,$02 Fetch the vertical position.
  $910B,$02,b$01 Keep only bits 5-7, for the line.
  $910D,$04 Combine it with the row to make the first position.
  $9111,$04 Set a counter from the height of the sprite.
  $9115,$05 Point #REGhl at the position, and set the distance between rows.
  $911A,$08 Fetch the byte which says which rows are drawn, and jump to #R$9130
. if the first one is.
  $9122,$02 Jump to #R$913C if none of them are.
N $9124 Look for the first row of the sprite which is drawn.
@ $9124 label=Mark_EnemyPositions_SkipRow
  $9124,$05 Skip the row, and jump to #R$9130 if the next one is drawn.
  $9129,$03 Jump to #R$9124.
N $912C Carry on with the rest of the rows.
@ $912C label=Mark_EnemyPositions_RowLoop
  $912C,$04 Jump to #R$9147 if this row isn't drawn.
N $9130 This row is part of the sprite.
@ $9130 label=Mark_EnemyPositions_SetRow
  $9130,$03 Set the object's bit.
  $9133,$05 Move to the next row, and loop back to #R$912C until the last one.
N $9138 Sprites can start partway down a row, so they cover a little of the
. one below.
@ $9138 label=Mark_EnemyPositions_LastRow
  $9138,$04 Set the bit just before the end as well.
N $913C This object is finished, or doesn't need to be marked.
@ $913C label=Mark_EnemyPositions_Next
  $913C,$03 Use the next bit for the next object.
  $913F,$04 Move to the next object, and loop back to #R$90DB until all of them
. are done.
N $9143 All of the enemies and their shots are marked.
@ $9143 label=Mark_EnemyPositions_Finish
  $9143,$03 Restore the stack pointer. The value is written here at the start of
. the routine.
  $9146,$01 Return.
N $9147 This row isn't drawn, but there might be more after it.
@ $9147 label=Mark_EnemyPositions_EmptyRow
  $9147,$02 Jump to #R$9138 if there aren't any more.
  $9149,$05 Move to the next row, and loop back to #R$912C until the last one.
  $914E,$02 Jump to #R$9138.

c $9150 Test Collisions
@ $9150 label=Test_Collisions
D $9150 Finds which enemies are touching the ship, its laser shots and the
. special weapons, using the positions marked by #R$90CB. Two objects are
. touching if they share both a column and a row.
  $9150,$04 Store the stack pointer in the instruction which restores it at
. #R$91C2.
  $9154,$04 Start with #R$F36C (the ship).
  $9158,$05 Set the distance from the ship to the first laser shot, and clear
. the enemies hit.
  $915D,$02 Set a counter for #N$08 objects.
N $915F The ship is first, then its laser shots and the special weapons.
@ $915F label=Test_Collisions_Loop
  $915F,$08 Fetch the object's sprite and its width.
  $9167,$08 Take one from the width unless this is a laser shot.
N $916F Look at every column which this object covers, to see what else is
. there.
@ $916F label=Test_Collisions_Columns
  $916F,$04 Fetch the horizontal and vertical positions.
  $9173,$02,b$01 Keep only bits 6-7, for the part of the column.
  $9175,$08 Point the stack pointer at the position in #R$FC00.
N $917D Each position has a bit for every enemy or shot which is there.
@ $917D label=Test_Collisions_ColumnLoop
  $917D,$08 Collect the bits from all of the columns which this object covers.
N $9185 Now look at every row in the same way, as an enemy has to share both.
  $9185,$05 Keep the result, and set a counter from the height of the sprite.
  $918A,$01 Fetch the vertical position.
  $918B,$02,b$01 Keep only bits 5-7, for the line.
  $918D,$09 Point the stack pointer at the position in #R$FD00.
N $9196 The rows have a bit for every enemy or shot as well.
@ $9196 label=Test_Collisions_RowLoop
  $9196,$0E Collect the bits from all of the rows which this object covers.
  $91A4,$04 Store only the enemies which are in both.
N $91A8 The enemies hit by the ship and its laser shots only count if the
. object is active. The special weapons aren't added to the total.
  $91A8,$03 Add this object's enemies to the total.
  $91AB,$0C Keep the new total, unless this is a special weapon or isn't active.
N $91B7 This object is finished.
@ $91B7 label=Test_Collisions_Next
  $91B7,$07 Move to the next object, which is always the next one in memory
. after the first time.
  $91BE,$04 Write the total to *#R$80BB.
N $91C2 All of the player's objects have been checked.
@ $91C2 label=Test_Collisions_Finish
  $91C2,$03 Restore the stack pointer. The value is written here at the start of
. the routine.
  $91C5,$01 Return.

c $91C6 Clear Enemy Positions
@ $91C6 label=Clear_EnemyPositions
D $91C6 Clears all #N$0190 bytes of #R$FC00 and #R$FD00 which are used for
. collisions, using the stack pointer as it's the quickest way.
  $91C6,$04 Store the stack pointer in the instruction which restores it at
. #R$91DE.
  $91CA,$06 Point the stack pointer at the end of the positions, and load two
. empty bytes.
  $91D0,$02 Set a counter for #N$14 blocks of #N$14 bytes.
N $91D2 Every value put on the stack clears two bytes.
@ $91D2 label=Clear_EnemyPositions_Loop
  $91D2,$0C Clear a block, and loop back to #R$91D2 until they're all clear.
N $91DE All of the positions are clear.
@ $91DE label=Clear_EnemyPositions_Finish
  $91DE,$03 Restore the stack pointer. The value is written here at the start of
. the routine.
  $91E1,$01 Return.

c $91E2 Run Routine From Table
@ $91E2 label=Run_RoutineFromTable
D $91E2 Jumps to one of the routines in a jump table.
R $91E2 A Routine number
R $91E2 HL Pointer to the jump table
  $91E2,$09 Fetch the address of the routine from the table.
  $91EB,$01 Jump to it.

c $91EC Create Enemy Wave
@ $91EC label=Create_EnemyWave
D $91EC Creates a wave of enemies from #R$6943. If there isn't room for all of
. them, the rest are left out.
R $91EC A Wave number
R $91EC B Vertical position
R $91EC C Horizontal position
R $91EC O:F Carry flag set if the wave was created
  $91EC,$02 Stash the position and the wave number on the stack.
  $91EE,$07 Jump to #R$9389 if *#R$8072 shows that there isn't room for any more
. enemies.
  $91F5,$07 Jump to #R$9389 if *#R$8073 shows that there isn't room for another
. wave.
  $91FC,$03 Write the new number of waves to *#R$8073.
N $91FF Find an unused entry for the wave.
  $91FF,$08 Point #REGix at #R$8075, and start with wave #N$00.
N $9207 There's always a free entry, as the number of waves was checked first.
@ $9207 label=Create_EnemyWave_FindEntry
  $9207,$06 Jump to #R$9212 if this entry isn't being used.
  $920D,$03 Move to the next entry.
  $9210,$02 Jump to #R$9207.
N $9212 This entry is free.
@ $9212 label=Create_EnemyWave_FoundEntry
  $9212,$04 Start with no enemies in the wave.
  $9216,$02 Keep the entry number in #REGa'.
  $9218,$0C Restore the wave number from the stack, and look it up in #R$6926
. and #R$6943.
  $9224,$05 Copy the bonus for destroying all of the wave.
  $9229,$04 Fetch the enemy type and the number of enemies.
  $922D,$01 Stash the number of enemies on the stack.
  $922E,$0A Store the enemy type, and point #REGde at #R$806A.
  $9238,$02 Jump to #R$9245 if the movement pattern is the same as the enemy
. type.
  $923A,$04 Fetch the movement pattern, and move past the two bytes.
N $923E The wave chose this pattern, so all of its enemies move in the same way.
@ $923E label=Create_EnemyWave_PatternLoop
  $923E,$04 Use the pattern for every enemy.
  $9242,$03 Fetch the enemy type and jump to #R$9249.
N $9245 The enemy type chooses the pattern.
@ $9245 label=Create_EnemyWave_TypePatternLoop
  $9245,$04 Use the pattern for every enemy.
N $9249 Fill in #R$803E with everything which is the same for all of the
. enemies.
@ $9249 label=Create_EnemyWave_FillTemplate
  $9249,$0E Stash the wave pointer on the stack, and clear #R$803E.
  $9257,$06 Point the template at #R$F36C (the ship) as its target.
  $925D,$0B Point #REGhl at the enemy type in #R$6A65.
  $9268,$05 Copy the first byte.
  $926D,$03 Fetch how the enemy fires.
  $9270,$05 Add *#R$80E9, so that it fires differently at a more powerful
. player.
  $9275,$02,b$01 Keep only bits 2-4.
  $9277,$0B Look up the way of firing in #R$6B15.
  $9282,$0A Copy the first two bytes of it.
  $928C,$02,b$01 Keep only bits 0-1 and 5-7 of the original value.
  $928E,$09 Write that, and copy the third byte.
  $9297,$01 Fetch the third byte of the enemy type.
  $9298,$02,b$01 Keep only bits 0-3, for the points.
  $929A,$0B Write both halves of the byte separately.
  $92A5,$19 Copy the last five bytes, which include the object type, the colour
. and the hits needed.
  $92BE,$04 Call #R$93A7 to get a sprite for this enemy type.
  $92C2,$03 Write the address of the sprite.
  $92C5,$08 Copy the byte which shows what memory the sprite is using.
  $92CD,$08 Copy the byte which says which of the sprite's rows to draw.
  $92D5,$05 Start with the first frame.
  $92DA,$04 Write the wave's entry number.
  $92DE,$03 Restore the wave pointer, the number of enemies and the position
. from the stack.
  $92E1,$09 Set the delay between the enemies, with a delay of one for the
. first, and set a counter for the enemies.
  $92EA,$06 Point the instruction at #R$931A to #R$806A.
N $92F0 Create the enemies one at a time, by copying #R$803E.
@ $92F0 label=Create_EnemyWave_Loop
  $92F0,$07 Call #R$938D, and jump to #R$9386 if there isn't room for another
. enemy.
  $92F7,$03 Add one to the number of enemies in the wave.
  $92FA,$06 Copy the object's own bit, as it's always the same.
  $9300,$0C Copy the first #N$09 bytes of #R$803E to the object.
  $930C,$09 Skip the address of its drawing entries, and copy the rest.
  $9315,$04 Point the template at this enemy, so that it becomes the target for
. the next one.
  $9319,$01 Restore the enemy counter.
N $931A The address of the pattern is kept in the instruction.
@ $931A label=Create_EnemyWave_Pattern
  $931A,$08 Fetch the movement pattern for this enemy, and move to the next one.
  $9322,$0C Look it up in #R$6800 and #R$681C.
  $932E,$06 Point the object at the start of the pattern.
  $9334,$04 Set the delay before it starts to move.
  $9338,$03 Add to the delay for the next enemy.
  $933B,$08 Mark the enemy as active and on the screen.
  $9343,$08 Work out the horizontal position.
  $934B,$01 Keep a copy.
  $934C,$02,b$01 Keep only bits 6-7.
  $934E,$07 Write the horizontal position.
  $9355,$06 Jump to #R$9362 unless the vertical position should be random.
  $935B,$03 Call #R$8544.
  $935E,$02,b$01 Keep only bits 0-6.
  $9360,$02 Jump to #R$9363.
N $9362 The position is relative to where the wave was created.
@ $9362 label=Create_EnemyWave_AddPosition
  $9362,$01 Add the vertical position of the wave.
N $9363 Both kinds of position end up here, in lines from the top.
@ $9363 label=Create_EnemyWave_SetVertical
  $9363,$04 Move the position to the right bits, and keep a copy.
  $9367,$02,b$01 Keep only bits 0-4.
  $9369,$07 Write the vertical position.
  $9370,$05 Decrease the counter and loop back to #R$92F0 until all of the
. enemies are created.
N $9375 Remember how many enemies are using the sprite, so that it isn't
. replaced too soon.
@ $9375 label=Create_EnemyWave_Finish
  $9375,$0C Add the number of enemies to the number using the sprite.
  $9381,$03 Set the border colour to #INK$00.
  $9384,$01 Set the carry flag, as the wave was created.
  $9385,$01 Return.
N $9386 There isn't room for all of the enemies.
@ $9386 label=Create_EnemyWave_TooMany
  $9386,$03 Restore the stack pointer to where it should be, and jump to
. #R$9375.
N $9389 The wave can't be created at all.
@ $9389 label=Create_EnemyWave_NoRoom
  $9389,$02 Restore the wave number and position from the stack.
  $938B,$01 Clear the carry flag, as the wave wasn't created.
  $938C,$01 Return.

c $938D Get Free Enemy
@ $938D label=Get_FreeEnemy
D $938D Finds an enemy which isn't being used.
R $938D O:F Carry flag set if there was one
R $938D O:IY Pointer to the enemy
  $938D,$06 Return if *#R$8072 is zero.
  $9393,$01 Take one from it.
  $9394,$07 Start with the first enemy, at #R$F398.
N $939B There's always a free enemy, as the number available was checked first.
@ $939B label=Get_FreeEnemy_Loop
  $939B,$06 Jump to #R$93A5 if this enemy isn't active.
  $93A1,$04 Move to the next enemy and jump to #R$939B.
N $93A5 This enemy is free.
@ $93A5 label=Get_FreeEnemy_Found
  $93A5,$01 Set the carry flag.
  $93A6,$01 Return.

c $93A7 Get Enemy Sprite
@ $93A7 label=Get_EnemySprite
D $93A7 Finds the sprite for an enemy type, or asks for a new one to be made
. if it isn't in memory.
R $93A7 A Enemy type
R $93A7 O:HL Pointer to the sprite
  $93A7,$05 Jump to #R$93B3 unless this is one of the large enemies.
  $93AC,$06 Call #R$9441 for #R$7EE2, as the large enemies only have one sprite.
  $93B2,$01 Return.
N $93B3 See if one of the sprites already has the right graphic.
@ $93B3 label=Get_EnemySprite_Search
  $93B3,$08 Point #REGhl at the number of enemies using the first sprite, and
. set a counter for #N$06 sprites.
N $93BB A sprite which isn't being used doesn't count, as its memory might have
. been used for something else.
@ $93BB label=Get_EnemySprite_SearchLoop
  $93BB,$05 Jump to #R$93CE if this sprite isn't being used.
  $93C0,$02 Fetch the graphic which it holds.
  $93C2,$02,b$01 Keep only bits 0-6.
  $93C4,$03 Jump to #R$93CE if it's a different one.
  $93C7,$04 Turn the counter into a sprite number.
  $93CB,$03 Restore the stack pointer to where it should be, and jump to
. #R$940A.
N $93CE This isn't the one.
@ $93CE label=Get_EnemySprite_SearchNext
  $93CE,$04 Move to the next sprite, and loop back to #R$93BB until they've all
. been checked.
N $93D2 It isn't in memory, so find room for it.
@ $93D2 label=Get_EnemySprite_FindRoom
  $93D2,$0B Look up *#R$8087 in #R$8088, to see which sprite could be used.
  $93DD,$08 Use the upper half of the byte for a wide enemy.
N $93E5 The sprite number is now in the lower half of the byte.
@ $93E5 label=Get_EnemySprite_TestRoom
  $93E5,$02,b$01 Keep only bits 0-3.
  $93E7,$05 Call #R$9414 if there isn't room, and jump back to #R$93D2 to try
. again.
  $93EC,$04 Call #R$940A.
  $93F0,$04 Call #R$9441, keeping the sprite pointer.
  $93F4,$05 Write the graphic it will hold.
  $93F9,$02 Set bit 7, as it isn't ready yet.
  $93FB,$05 Add #N$10 to the byte which shows the memory it uses, so that it's
. different every time.
  $9400,$02,b$01 Keep only bits 0-3, for the memory.
  $9402,$05 Mark the memory as being used in *#R$8087.
  $9407,$01 Restore the sprite pointer from the stack.
  $9408,$02 Jump to #R$9413.

c $940A Get Sprite Address
@ $940A label=Get_SpriteAddress
D $940A Finds the address of one of the enemy sprites.
R $940A B Sprite number, from #N$01
R $940A O:HL Pointer to the sprite
  $940A,$06 Point #REGhl at #R$7EE2, and set the size of a sprite in #REGde.
N $9410 The sprites are all the same size, and stored one after another.
@ $9410 label=Get_SpriteAddress_Loop
  $9410,$03 Move to the next sprite, and loop back to #R$9410 until it's the
. right one.
N $9413 The sprite address is ready.
@ $9413 label=Get_SpriteAddress_Return
  $9413,$01 Return.

c $9414 Release Enemy Sprite
@ $9414 label=Release_EnemySprite
D $9414 Makes room for a new sprite, by releasing the one which the fewest
. enemies are using.
  $9414,$02 Stash #REGaf and #REGbc on the stack.
  $9416,$0A Point #REGhl at the number of enemies using the first sprite, and
. set a counter for #N$06 sprites.
N $9420 Taking away the least used sprite affects the fewest enemies.
@ $9420 label=Release_EnemySprite_Loop
  $9420,$04 Jump to #R$942B if this sprite isn't being used.
  $9424,$03 Jump to #R$942B unless it's used by fewer enemies than any so far.
  $9427,$04 Remember this one, in the instruction at #R$942E.
N $942B This sprite isn't the best choice so far.
@ $942B label=Release_EnemySprite_Next
  $942B,$03 Move to the next sprite, and loop back to #R$9420 until they've all
. been checked.
N $942E The best choice has been found, so take it away from the enemies which
. are using it.
@ $942E label=Release_EnemySprite_Release
  $942E,$05 Mark the sprite as unused. The address is written here by the
. instruction at #R$9427.
  $9433,$03 Fetch the byte which shows the memory it uses.
  $9436,$02,b$01 Keep only bits 0-3.
  $9438,$06 Mark the memory as unused in *#R$8087.
  $943E,$02 Restore #REGbc and #REGaf from the stack.
  $9440,$01 Return.

c $9441 Queue Enemy Graphics
@ $9441 label=Queue_EnemyGraphics
D $9441 Asks for some enemy graphics to be prepared by #R$ACA6, when there's
. time.
R $9441 C Graphic number
R $9441 HL Pointer to the sprite
  $9441,$02 Stash #REGaf on the stack, and move the sprite pointer to #REGde.
  $9443,$07 Fetch the next free entry from *#R$8025, and move it along (going
. back to the start after #N$08 entries).
  $944A,$0C Point #REGhl at the entry in #R$8026.
  $9456,$05 Write the graphic number and the sprite pointer.
  $945B,$05 Set bit 7 of *#R$81C5, to run #R$ACA6.
  $9460,$02 Restore the sprite pointer, and #REGaf from the stack.
  $9462,$01 Return.

c $9463 Update Objects
@ $9463 label=Update_Objects
D $9463 Runs the routine for every active object, which moves it and deals
. with anything it's hit.
  $9463,$05 Reset bit 7 of *#R$974C.
N $9468 The ship is always updated first, even if it isn't active.
  $9468,$04 Point #REGiy at #R$F36C.
  $946C,$09 Call #R$91E2 to run its routine from #R$80FA.
N $9475 The other objects are updated from last to first.
  $9475,$07 Start the others with the last one, at #R$F600, and set the counters
. for #N$0F objects.
N $947C Active objects are counted, to work out how much time is left at the
. end.
@ $947C label=Update_Objects_Loop
  $947C,$06 Jump to #R$948E if the object isn't active.
  $9482,$01 Count another active object.
  $9483,$0B Call #R$91E2 to run its routine from #R$80FA, keeping the counters.
N $948E This object is finished, or wasn't active.
@ $948E label=Update_Objects_Next
  $948E,$05 Move to the object before this one.
M $9493,$0B Make a noise if *#R$7F87 is set for this interrupt.
  $9493,$04 Fetch *#R$7F86.
  $9497,$02,b$01 Flip bits 3-4, for the speaker.
  $9499,$01 Write it back.
  $949A,$04 Combine it with *#R$7F87 and send it to the speaker.
  $949E,$02 Decrease the counter and loop back to #R$947C until all of the
. objects are done.
N $94A0 Objects which aren't active don't take any time, so wait if there were
. a lot of them.
  $94A0,$07 Jump to #R$94AE if fewer than #N$08 objects weren't active, or work
. out how many extra there were.
N $94A7 There's time to use up for each of the extra objects.
@ $94A7 label=Update_Objects_Wait
  $94A7,$02 Set a short delay.
N $94A9 This does nothing except use up time.
@ $94A9 label=Update_Objects_WaitLoop
  $94A9,$02 Decrease the delay and loop back to #R$94A9 until it's zero.
  $94AB,$03 Loop back to #R$94A7 for each extra object.
N $94AE Everything has dealt with what it hit, so clear all of the collisions.
@ $94AE label=Update_Objects_ClearHits
  $94AE,$0D Write #N$00 to *#R$80BB and the three bytes at #R$80E0(#N$80E3).
  $94BB,$03 Clear the enemies hit by the ship.
  $94BE,$08 Point #REGhl at the enemies hit by the first laser shot, and set a
. counter for #N$07 objects.
N $94C6 Each object has its own record of the enemies it's touching.
@ $94C6 label=Update_Objects_ClearLoop
  $94C6,$04 Clear the enemies hit, and loop back to #R$94C6 until all of the
. objects are done.
  $94CA,$01 Return.

c $94CB Move Enemy
@ $94CB label=Move_Enemy
D $94CB Moves an enemy by following its movement pattern from #R$681C.
R $94CB IY Pointer to the enemy
N $94CB A timer of #N$00 never runs out by itself, so the command has to say
. when it's finished.
  $94CB,$05 Take one from the timer, and jump to #R$94E6 if the command has
. finished.
  $94D0,$06 Put the timer back to #N$00 if it was already there.
N $94D6 The current command still has some time left, or doesn't have a time
. limit.
@ $94D6 label=Move_Enemy_CurrentCommand
  $94D6,$03 Fetch the current command.
N $94D9 New commands join in here, so that they start straight away.
@ $94D9 label=Move_Enemy_RunCommand
  $94D9,$01 Keep the whole command in #REGc.
  $94DA,$02,b$01 Keep only bits 0-2.
  $94DC,$06 Call #R$91E2 to run the routine from #R$8114.
  $94E2,$01 Return if that was enough for this time.
  $94E3,$03 Jump to #R$94CB.
N $94E6 Fetch the next command. It only lasts for one turn, unless there's a
. timer before it.
@ $94E6 label=Move_Enemy_NextCommand
  $94E6,$04 Set the timer to one turn.
  $94EA,$06 Point #REGhl at the position in the pattern.
N $94F0 A command can have a timer in front of it, so there might be two bytes
. to fetch.
@ $94F0 label=Move_Enemy_FetchCommand
  $94F0,$06 Fetch the next byte, and jump to #R$94FD if it's a command.
  $94F6,$02,b$01 Keep only bits 0-6, for the timer.
  $94F8,$05 Set the timer and jump to #R$94F0.
N $94FD This is the command.
@ $94FD label=Move_Enemy_StoreCommand
  $94FD,$09 Store the command and the new position in the pattern.
  $9506,$03 Jump to #R$94D9.

c $9509 Movement: More Commands
@ $9509 label=Movement_MoreCommands
D $9509 Runs one of the extra movement commands.
R $9509 C Movement command
  $9509,$01 Fetch the command.
  $950A,$02,b$01 Keep only bits 3-6.
  $950C,$09 Call #R$91E2 to run the routine from #R$8124.
  $9515,$01 Return.

c $9516 Get Movement Word
@ $9516 label=Get_MovementWord
D $9516 Fetches the next two bytes from an enemy's movement pattern.
R $9516 IY Pointer to the enemy
R $9516 O:DE The word
  $9516,$01 Stash #REGhl on the stack.
  $9517,$0A Fetch the word from the pattern.
  $9521,$06 Store the new position in the pattern.
  $9527,$01 Restore #REGhl from the stack.
  $9528,$01 Return.

c $9529 Movement: Accelerate
@ $9529 label=Movement_Accelerate
D $9529 Changes the speed of an object, then moves it.
R $9529 C Directions to accelerate in (bit 3 for right, bit 4 for left, bit 5 for down, bit 6 for up)
R $9529 IY Pointer to the object
  $9529,$06 Fetch the horizontal speed.
  $952F,$04 Jump to #R$953C unless it should accelerate to the right.
  $9533,$09 Add the acceleration and jump to #R$9549.
N $953C See if it's going the other way.
@ $953C label=Movement_Accelerate_TestLeft
  $953C,$04 Jump to #R$954F unless it should accelerate to the left.
  $9540,$09 Take away the acceleration.
N $9549 The speed has changed in one direction or the other.
@ $9549 label=Movement_Accelerate_StoreHorizontal
  $9549,$06 Store the new horizontal speed.
N $954F The object still moves if its speed hasn't changed.
@ $954F label=Movement_Accelerate_MoveHorizontal
  $954F,$0D Add the speed to the horizontal position.
  $955C,$06 Fetch the vertical speed.
  $9562,$04 Jump to #R$956F unless it should accelerate downwards.
  $9566,$09 Add the acceleration and jump to #R$957C.
N $956F See if it's going the other way.
@ $956F label=Movement_Accelerate_TestUp
  $956F,$04 Jump to #R$9582 unless it should accelerate upwards.
  $9573,$09 Take away the acceleration.
N $957C The speed has changed in one direction or the other.
@ $957C label=Movement_Accelerate_StoreVertical
  $957C,$06 Store the new vertical speed.
N $9582 The object still moves if its speed hasn't changed.
@ $9582 label=Movement_Accelerate_MoveVertical
  $9582,$0D Add the speed to the vertical position.
  $958F,$01 Clear the carry flag, as that's enough for this time.
  $9590,$01 Return.

c $9591 Movement: Set Repeat Counter
@ $9591 label=Movement_SetRepeatCounter
D $9591 Sets how many times #R$9679 will repeat part of the pattern.
R $9591 C Movement command
R $9591 IY Pointer to the enemy
  $9591,$01 Fetch the command.
  $9592,$02,b$01 Keep only bits 3-6.
  $9594,$06 Store it as the repeat counter.
  $959A,$01 Set the carry flag, to carry on with the next command.
  $959B,$01 Return.

c $959C Movement: Set Turning Delay
@ $959C label=Movement_SetTurningDelay
D $959C Sets how often the enemy can turn while it's chasing something.
R $959C C Movement command
R $959C IY Pointer to the enemy
  $959C,$01 Fetch the command.
  $959D,$02,b$01 Keep only bits 3-6.
  $959F,$09 Store it as both the delay and the timer.
  $95A8,$01 Set the carry flag, to carry on with the next command.
  $95A9,$01 Return.

c $95AA Movement: Bounce Along Landscape
@ $95AA label=Movement_BounceAlongLandscape
D $95AA Falls onto the landscape and bounces off it.
R $95AA IY Pointer to the enemy
  $95AA,$05 Call #R$99D5, and jump to #R$95C4 if the enemy isn't touching the
. landscape.
  $95AF,$13 Add the speed to the horizontal position only.
  $95C2,$01 Clear the carry flag, as that's enough for this time.
  $95C3,$01 Return.
N $95C4 It's in the open, so make it fall.
@ $95C4 label=Movement_BounceAlongLandscape_Fall
  $95C4,$0E Stash the vertical position and speed on the stack.
  $95D2,$05 Call #R$9529 to accelerate downwards.
  $95D7,$08 Jump to #R$95E2 if it's reached the bottom of the playing area.
  $95DF,$03 Call #R$99D5.
N $95E2 The carry flag shows if the enemy has hit the ground or the bottom of
. the playing area.
@ $95E2 label=Movement_BounceAlongLandscape_TestHit
  $95E2,$02 Restore the old speed and position from the stack.
  $95E4,$03 Return if it didn't hit anything.
  $95E7,$0C Reverse the vertical speed.
  $95F3,$07 Move it from the old position instead.
  $95FA,$01 Clear the carry flag, as that's enough for this time.
  $95FB,$01 Return.

c $95FC Movement: Chase Ship
@ $95FC label=Movement_ChaseShip
D $95FC Moves towards the ship, turning a little at a time.
R $95FC C Movement command
R $95FC IY Pointer to the enemy
  $95FC,$09 Make #R$F36C (the ship) the target.
N $9605 This is also used by #R$9625 when there's another target.
@ $9605 label=Movement_ChaseTarget
  $9605,$01 Fetch the command.
  $9606,$02,b$01 Keep only bits 3-6, for how far to turn each time.
  $9608,$06 Store it.
  $960E,$03 Call #R$96E2.
  $9611,$01 Clear the carry flag, as that's enough for this time.
  $9612,$01 Return.

c $9613 Movement: Set Direction
@ $9613 label=Movement_SetDirection
D $9613 Sets the direction from the command, then moves.
R $9613 C Movement command
R $9613 IY Pointer to the enemy
  $9613,$01 Fetch the command.
  $9614,$02,b$01 Keep only bits 3-6.
  $9616,$04 Store the direction, which can be one of sixteen.
  $961A,$06 Call #R$98F1 with the enemy's speed.
  $9620,$03 Call #R$96A8.
  $9623,$01 Clear the carry flag, as that's enough for this time.
  $9624,$01 Return.

c $9625 Movement: Follow Leader
@ $9625 label=Movement_FollowLeader
D $9625 Chases the enemy which was created before this one, so that a wave
. moves like a snake. If the leader is destroyed it chases the ship instead.
R $9625 C Movement command
R $9625 IY Pointer to the enemy
  $9625,$09 Point #REGix at the target (using the stack).
  $962E,$07 Jump to #R$95FC if the target isn't active.
  $9635,$08 Jump to #R$95FC if the target is exploding.
  $963D,$03 Jump to #R$9605.

c $9640 Movement: Stay With Landscape
@ $9640 label=Movement_StayWithLandscape
D $9640 Moves an object along with the landscape.
R $9640 IY Pointer to the object
  $9640,$06 Return if *#R$7F6C shows that the landscape didn't move.
  $9646,$10 Move the object two pixels to the left.
  $9656,$01 Clear the carry flag, as that's enough for this time.
  $9657,$01 Return.

c $9658 Movement: Stop
@ $9658 label=Movement_Stop
D $9658 Clears an enemy's speed in both directions.
R $9658 IY Pointer to the enemy
  $9658,$0D Write #N$00 to the horizontal and vertical speeds.
  $9665,$01 Return.

c $9666 Movement: Random Direction
@ $9666 label=Movement_RandomDirection
D $9666 Sets a random direction, then moves.
R $9666 IY Pointer to the enemy
  $9666,$03 Call #R$8544.
  $9669,$02,b$01 Keep only bits 0-5, for the direction.
  $966B,$03 Store it.
  $966E,$06 Call #R$98F1 with the enemy's speed.
  $9674,$03 Call #R$96A8.
  $9677,$01 Clear the carry flag, as that's enough for this time.
  $9678,$01 Return.

c $9679 Movement: Repeat
@ $9679 label=Movement_Repeat
D $9679 Goes back to an earlier part of the pattern, until the repeat counter
. from #R$9591 runs out.
R $9679 IY Pointer to the enemy
  $9679,$03 Call #R$9516 to fetch the address.
  $967C,$05 Decrease the repeat counter, and return with the carry flag set if
. it's zero.
  $9681,$06 Move the pattern to the address.
  $9687,$01 Set the carry flag, to carry on with the next command.
  $9688,$01 Return.

c $9689 Movement: Weave
@ $9689 label=Movement_Weave
D $9689 Accelerates towards the middle row all of the time, so that the enemy
. weaves up and down.
R $9689 IY Pointer to the enemy
  $9689,$09 Accelerate downwards if the enemy is in the top half, and jump to
. #R$9694.
  $9692,$02 Otherwise, accelerate upwards.
N $9694 The direction has been chosen.
@ $9694 label=Movement_Weave_Accelerate
  $9694,$03 Call #R$9529.
  $9697,$01 Clear the carry flag, as that's enough for this time.
  $9698,$01 Return.

c $9699 Movement: Aim At Ship
@ $9699 label=Movement_AimAtShip
D $9699 Points the enemy straight at the ship.
R $9699 IY Pointer to the enemy
  $9699,$07 Call #R$989F to find the direction of #R$F36C (the ship).
  $96A0,$06 Call #R$98F1 with the enemy's speed.
  $96A6,$01 Set the carry flag, to carry on with the next command.
  $96A7,$01 Return.

c $96A8 Movement: Move
@ $96A8 label=Movement_Move
D $96A8 Moves an object by its current speed.
R $96A8 IY Pointer to the object
  $96A8,$13 Add the horizontal speed to the horizontal position.
  $96BB,$13 Add the vertical speed to the vertical position.
  $96CE,$01 Clear the carry flag, as that's enough for this time.
  $96CF,$01 Return.

c $96D0 Movement: Move Left
@ $96D0 label=Movement_MoveLeft
D $96D0 Moves at the same speed as the landscape, even if it isn't scrolling.
. None of the patterns use this.
R $96D0 IY Pointer to the enemy
  $96D0,$10 Move the enemy two pixels to the left.
  $96E0,$01 Clear the carry flag, as that's enough for this time.
  $96E1,$01 Return.

c $96E2 Movement: Chase
@ $96E2 label=Movement_Chase
D $96E2 Turns an object towards its target when it's due, then moves it.
R $96E2 IY Pointer to the object
  $96E2,$05 Take one from the turning timer, and jump to #R$9729 if it isn't
. time to turn.
  $96E7,$06 Reset the timer.
  $96ED,$0C Call #R$989F to find the direction of the target.
  $96F9,$04 Keep the direction, and fetch how far the object can turn.
  $96FD,$05 Jump to #R$9729 if it's already going the right way.
  $9702,$04 Keep the difference, and jump to #R$9708 if it's positive.
  $9706,$02 Make it positive.
N $9708 The difference is now how far there is to turn, whichever way it goes.
@ $9708 label=Movement_Chase_TestDifference
  $9708,$03 Jump to #R$970E if it can't turn that far in one go.
  $970B,$03 Use the direction of the target and jump to #R$9720.
N $970E Turn whichever way is shorter.
@ $970E label=Movement_Chase_ChooseTurn
  $970E,$03 Find how far it is to turn anticlockwise.
  $9711,$02,b$01 Keep only bits 0-5.
  $9713,$07 Fetch the current direction, and jump to #R$971D if it's shorter to
. go clockwise.
  $971A,$03 Turn anticlockwise and jump to #R$971E.
N $971D Go the other way.
@ $971D label=Movement_Chase_Clockwise
  $971D,$01 Turn clockwise.
N $971E Directions go round in a circle, so #N$40 is the same as #N$00.
@ $971E label=Movement_Chase_WrapDirection
  $971E,$02,b$01 Keep only bits 0-5.
N $9720 The new direction is ready, so work out the speed for it.
@ $9720 label=Movement_Chase_SetDirection
  $9720,$03 Store the new direction.
  $9723,$06 Call #R$98F1 with the object's speed.
N $9729 The object keeps moving whether or not it turned.
@ $9729 label=Movement_Chase_Move
  $9729,$03 Call #R$96A8.
  $972C,$01 Clear the carry flag, as that's enough for this time.
  $972D,$01 Return.

c $972E Movement: Circle
@ $972E label=Movement_Circle
D $972E Accelerates towards the middle of the playing area in both directions,
. so that the enemy circles around it.
R $972E IY Pointer to the enemy
  $972E,$09 Accelerate to the right if the enemy is in the left-hand half, and
. jump to #R$9739.
  $9737,$02 Otherwise, accelerate to the left.
N $9739 The two directions are chosen separately.
@ $9739 label=Movement_Circle_Vertical
  $9739,$0A Accelerate downwards as well if it's in the top half, and jump to
. #R$9745.
  $9743,$02 Otherwise, accelerate upwards.
N $9745 Both of the directions have been chosen.
@ $9745 label=Movement_Circle_Accelerate
  $9745,$05 Call #R$9529 with both directions.
  $974A,$01 Clear the carry flag, as that's enough for this time.
  $974B,$01 Return.

g $974C Landing Attempts
@ $974C label=LandingAttempts
D $974C How many times #R$974D has failed to find somewhere to put an enemy.
. Bit 7 is set once it's been tried in this turn, as it's slow.
  $974C,$01

c $974D Movement: Land On Landscape
@ $974D label=Movement_LandOnLandscape
D $974D Puts an enemy on a flat piece of the landscape. If there isn't one it
. tries again next time, and gives up after eight attempts.
R $974D IY Pointer to the enemy
  $974D,$07 Jump to #R$97A9 if another enemy has already tried in this turn.
  $9754,$08 Clear the attempts, and jump to #R$97A9 if this is the eighth one.
  $975C,$02,b$01 Set bit 7, as it's been tried in this turn.
  $975E,$01 Write the number of attempts to *#R$974C.
  $975F,$04 Line the enemy up with the bottom of a character row.
N $9763 Start by moving out of any landscape which is at the top.
@ $9763 label=Movement_LandOnLandscape_FindSpace
  $9763,$07 Jump to #R$97AD if it's reached the bottom.
  $976A,$05 Call #R$99D5, and jump to #R$9774 if the enemy isn't touching the
. landscape.
  $976F,$05 Move down a row and jump to #R$9763.
N $9774 Now keep going down until there's some landscape underneath.
@ $9774 label=Movement_LandOnLandscape_FindGround
  $9774,$07 Jump to #R$97AD if it's reached the bottom.
  $977B,$03 Move down a row.
  $977E,$05 Call #R$99FF, and point #REGhl at the tile to the left of the enemy,
. two rows further down.
  $9783,$02 Start without any tiles.
  $9785,$03 Set a bit if there's a tile here.
  $9788,$04 Do the same for the second tile.
  $978C,$04 Do the same for the third tile.
  $9790,$04 Do the same for the fourth tile.
  $9794,$03 Jump back to #R$9774 if there aren't any tiles.
  $9797,$04 Jump to #R$97AD unless all four are there, as it isn't flat.
  $979B,$03 Move back up a row.
  $979E,$04 Set the timer to one turn, so that the next command follows.
  $97A2,$05 Clear the attempts for the next enemy.
  $97A7,$01 Clear the carry flag, as that's enough for this time.
  $97A8,$01 Return.
N $97A9 Give up. Putting the enemy off the left-hand edge will remove it.
@ $97A9 label=Movement_LandOnLandscape_GiveUp
  $97A9,$04 Move the enemy off the screen.
N $97AD This attempt didn't work.
@ $97AD label=Movement_LandOnLandscape_TryAgain
  $97AD,$04 Go back to the top, for the next attempt.
  $97B1,$01 Clear the carry flag, as that's enough for this time.
  $97B2,$01 Return.

c $97B3 Movement: Random Speed
@ $97B3 label=Movement_RandomSpeed
D $97B3 Makes an enemy a little faster, a little slower or leaves it alone, at
. random.
R $97B3 IY Pointer to the enemy
  $97B3,$06 Get a random number from #R$8544, and return a third of the time.
  $97B9,$06 Use #N$01 half of the time that's left, and jump to #R$97C1.
  $97BF,$02 Otherwise, use #N($FF).
N $97C1 The speed changes by one either way.
@ $97C1 label=Movement_RandomSpeed_Add
  $97C1,$03 Add it to the speed.
  $97C4,$02,b$01 Keep only bits 0-2.
  $97C6,$05 Store the new speed, unless it's zero.
N $97CB This doesn't move the enemy, so it doesn't use up its turn.
@ $97CB label=Movement_RandomSpeed_Return
  $97CB,$01 Set the carry flag, to carry on with the next command.
  $97CC,$01 Return.

c $97CD Movement: Bounce
@ $97CD label=Movement_Bounce
D $97CD Moves an enemy, and bounces it off the landscape and the edges of the
. playing area.
R $97CD IY Pointer to the enemy
  $97CD,$08 Fetch the horizontal position, and keep a copy.
  $97D5,$0D Add the horizontal speed.
  $97E2,$07 Jump to #R$97F0 if it's gone off either side.
  $97E9,$07 Call #R$99D5, and jump to #R$9802 if it isn't touching the
. landscape.
N $97F0 The way ahead is blocked.
@ $97F0 label=Movement_Bounce_ReverseHorizontal
  $97F0,$0C Reverse the horizontal speed.
  $97FC,$06 Go back to the old position.
N $9802 Now do the same for the vertical direction.
@ $9802 label=Movement_Bounce_Vertical
  $9802,$08 Fetch the vertical position, and keep a copy.
  $980A,$0D Add the vertical speed.
  $9817,$05 Jump to #R$9823 if it's gone off the top or bottom.
  $981C,$07 Call #R$99D5, and jump to #R$9835 if it isn't touching the
. landscape.
N $9823 The way ahead is blocked.
@ $9823 label=Movement_Bounce_ReverseVertical
  $9823,$0C Reverse the vertical speed.
  $982F,$06 Go back to the old position.
N $9835 The enemy has either moved or bounced.
@ $9835 label=Movement_Bounce_Return
  $9835,$01 Clear the carry flag, as that's enough for this time.
  $9836,$01 Return.

c $9837 Movement: Wait To Launch
@ $9837 label=Movement_WaitToLaunch
D $9837 Sits on the landscape until the ship is close enough to be hit on the
. way up, then usually takes off.
R $9837 IY Pointer to the enemy
  $9837,$03 Call #R$9640.
  $983A,$04 Point #REGix at #R$F36C (the ship).
N $983E The enemy will go up two rows for every column it moves left, so
. compare half of the height with the distance across.
  $983E,$11 Jump to #R$986B if the ship hasn't reached that point yet.
  $984F,$07 Get a random number from #R$8544, and jump to #R$986B if it's #N$C8
. or higher.
  $9856,$04 Set the timer to one turn, so that the next command follows.
  $985A,$08 Set the vertical speed to four pixels upwards.
  $9862,$08 Set the horizontal speed to two pixels to the left.
  $986A,$01 Return.
N $986B It hasn't taken off.
@ $986B label=Movement_WaitToLaunch_Stay
  $986B,$04 Call #R$99D5, and return if it isn't touching the landscape.
  $986F,$03 Call #R$9892.
  $9872,$01 Clear the carry flag, as that's enough for this time.
  $9873,$01 Return.

c $9874 Movement: Fly Until Hit
@ $9874 label=Movement_FlyUntilHit
D $9874 Moves an enemy, and destroys it if it hits the landscape or leaves the
. playing area.
R $9874 IY Pointer to the enemy
  $9874,$03 Call #R$96A8.
  $9877,$07 Jump to #R$988B if it's gone off the top or bottom.
  $987E,$09 Jump to #R$988B if it's gone off either side.
  $9887,$04 Call #R$99D5, and return if it isn't touching the landscape.
N $988B The enemy has hit something, or gone too far.
@ $988B label=Movement_FlyUntilHit_Destroy
  $988B,$03 Call #R$9892.
  $988E,$01 Clear the carry flag, as that's enough for this time.
  $988F,$01 Return.

c $9890 Movement: Wait
@ $9890 label=Movement_Wait
D $9890 Doesn't move at all.
  $9890,$01 Clear the carry flag, as that's enough for this time.
  $9891,$01 Return.

c $9892 Destroy Enemy
@ $9892 label=Destroy_Enemy
D $9892 Makes an enemy explode, by pretending that the player has hit it.
R $9892 IY Pointer to the enemy
  $9892,$04 Leave the enemy with one hit to go.
  $9896,$08 Set its bit in *#R$80BB.
  $989E,$01 Return.

c $989F Get Direction
@ $989F label=Get_Direction
D $989F Finds the direction from one object to another.
R $989F IX Pointer to the object to point at
R $989F IY Pointer to the object to point from
R $989F O:A Direction, from #N$00 to #N$3F
  $989F,$0D Find the horizontal distance in columns, to the nearest column.
  $98AC,$0D Find the vertical distance in rows, to the nearest row.
N $98B9 Work with positive distances, and remember how to change the answer
. back in #REGd.
  $98B9,$07 Jump to #R$98C5 if the target is below.
  $98C0,$05 Make the distance positive, and turn the answer upside down.
N $98C5 The vertical distance is positive now, so do the same for the
. horizontal distance.
@ $98C5 label=Get_Direction_TestLeft
  $98C5,$05 Jump to #R$98D2 if the target is to the right.
  $98CA,$04 Make the distance positive.
  $98CE,$02,b$01 Flip bits 0-4, to mirror the answer.
  $98D0,$02 Store that, and fetch the distance again.
N $98D2 Both distances are positive, so only one eighth of the circle needs to
. be worked out.
@ $98D2 label=Get_Direction_TestSteep
  $98D2,$03 Jump to #R$98DB if it's further across than it is up or down.
  $98D5,$03 Swap the two distances.
  $98D8,$02,b$01 Flip bits 0-3, to turn the answer on its side.
  $98DA,$01 Store that.
N $98DB The answer is now between #N$00 and #N($07), depending on how many
. times the longer distance goes into eight of the shorter one.
@ $98DB label=Get_Direction_Divide
  $98DB,$02 Start one above the highest answer.
  $98DD,$06 Multiply the shorter distance by #N$08.
  $98E3,$04 Multiply the longer distance by #N$08.
N $98E7 Each pass takes off the longer distance once more.
@ $98E7 label=Get_Direction_DivideLoop
  $98E7,$03 Take one from the answer, and jump to #R$98EE if it's zero.
  $98EA,$04 Take away the longer distance, and loop back to #R$98E7 while
. there's at least as much left as the shorter one.
N $98EE The answer is right for one eighth of the circle, so move it to the
. right part.
@ $98EE label=Get_Direction_Finish
  $98EE,$02 Turn the answer back the right way round.
  $98F0,$01 Return.

c $98F1 Set Speed
@ $98F1 label=Set_Speed
D $98F1 Works out how far an object should move across and down, from its
. direction and speed.
R $98F1 A Direction
R $98F1 B Speed
R $98F1 IY Pointer to the object
  $98F1,$02 Keep the speed, and stash the direction on the stack.
  $98F3,$0C Fetch the distance for this direction from #R$8144.
  $98FF,$03 Start from zero.
N $9902 The speed is how many times to add the distance.
@ $9902 label=Set_Speed_HorizontalLoop
  $9902,$03 Add the distance, and loop back to #R$9902 for each step of the
. speed.
  $9905,$06 Store the horizontal speed.
  $990B,$02 Fetch the speed again, and restore the direction from the stack.
  $990D,$02 Go back a quarter of a turn.
  $990F,$02,b$01 Keep only bits 0-5.
  $9911,$0C Fetch the distance for this direction from #R$8144.
  $991D,$03 Start from zero.
N $9920 The vertical speed is worked out in the same way.
@ $9920 label=Set_Speed_VerticalLoop
  $9920,$03 Add the distance, and loop back to #R$9920 for each step of the
. speed.
  $9923,$06 Store the vertical speed.
  $9929,$01 Return.

c $992A Remove Enemy
@ $992A label=Remove_Enemy
D $992A Makes an enemy object available to use again.
R $992A IY Pointer to the enemy
  $992A,$04 Add #N$01 to *#R$8072.
  $992E,$0E Clear its bit in *#R$80BD and *#R$80BE.
  $993C,$04 Make it inactive.
  $9940,$01 Return.

c $9941 Remove Enemy Shot
@ $9941 label=Remove_EnemyShot
D $9941 Makes an enemy shot available to use again.
R $9941 IY Pointer to the shot
  $9941,$04 Make it inactive.
  $9945,$04 Add #N$01 to *#R$8074.
  $9949,$01 Return.

c $994A Count Escaped Enemy
@ $994A label=Count_EscapedEnemy
D $994A Takes an enemy out of its wave when it leaves the screen. The player
. can't get the bonus for the wave any more.
R $994A IY Pointer to the enemy
  $994A,$04 Remember that this one escaped, and jump to #R$9954.

c $994E Count Destroyed Enemy
@ $994E label=Count_DestroyedEnemy
D $994E Takes an enemy out of its wave when it's destroyed. If that was the
. last one and none of them escaped, the player gets the bonus for the wave.
R $994E IY Pointer to the enemy
  $994E,$04 Start without a power-up.
  $9952,$02 Remember that this one was destroyed.
N $9954 The rest is the same for enemies which escaped and those which were
. destroyed.
@ $9954 label=Count_Enemy
  $9954,$0A Point #REGhl at the byte which shows the memory its sprite uses.
  $995E,$06 Jump to #R$9971 if it's changed, as the sprite is being used for
. something else.
  $9964,$05 Take one from the number of enemies using the sprite, and jump to
. #R$9971 if there are any left.
  $9969,$02,b$01 Keep only bits 0-3, for the memory.
  $996B,$06 Mark the memory as unused in *#R$8087.
N $9971 The sprite has been dealt with, so take the enemy out of its wave.
@ $9971 label=Count_Enemy_Wave
  $9971,$0D Point #REGhl at its wave in #R$8075.
  $997E,$06 Set bit 7 of the number left if the enemy escaped.
N $9984 Bit 7 stays set for the rest of the wave, even if the other enemies
. are destroyed.
@ $9984 label=Count_Enemy_TakeOne
  $9984,$02 Take one from the number left.
  $9986,$02,b$01 Keep only bits 0-6.
  $9988,$01 Return if there are any more in the wave.
  $9989,$07 Add #N$01 to *#R$8073.
  $9990,$03 Mark the wave as unused.
  $9993,$03 Return if any of the enemies escaped.
  $9996,$02 Fetch the bonus.
  $9998,$02,b$01 Keep only bits 6-7, for the power-up.
  $999A,$05 Store it, so that the explosion will turn into one.
  $999F,$01 Fetch the bonus again.
  $99A0,$02,b$01 Keep only bits 0-5, for the points.
  $99A2,$01 Return if there aren't any.
  $99A3,$05 Call #R$A489 to add them.
  $99A8,$01 Return.

c $99A9 Test Landscape One Block
@ $99A9 label=Test_Landscape_OneBlock
D $99A9 Checks if there's any landscape in the character block at an object's
. position.
R $99A9 IY Pointer to the object
R $99A9 O:F Carry flag set if there is
  $99A9,$03 Call #R$99FF.
  $99AC,$04 Set the carry flag if there's a tile here.
  $99B0,$01 Return.

c $99B1 Test Landscape Two Blocks
@ $99B1 label=Test_Landscape_TwoBlocks
D $99B1 The same as #R$99A9, but for two character blocks next to each other.
R $99B1 IY Pointer to the object
R $99B1 O:F Carry flag set if there's any landscape
  $99B1,$03 Call #R$99FF.
  $99B4,$06 Set the carry flag if there's a tile in either of them.
  $99BA,$01 Return.

c $99BB Test Landscape Four Blocks
@ $99BB label=Test_Landscape_FourBlocks
D $99BB The same as #R$99A9, but for an area two character blocks wide and two
. high.
R $99BB IY Pointer to the object
R $99BB O:F Carry flag set if there's any landscape
  $99BB,$03 Call #R$99FF.
  $99BE,$04 Combine both tiles in the first row.
  $99C2,$0B Move to the row below, which is on the next page if this row is odd.
N $99CD Any tile at all counts as a collision.
@ $99CD label=Test_Landscape_FourBlocks_SecondRow
  $99CD,$07 Add the second row, and set the carry flag if there were any tiles.
  $99D4,$01 Return.

c $99D5 Test Landscape Six Blocks
@ $99D5 label=Test_Landscape_SixBlocks
D $99D5 The same as #R$99A9, but for an area two character blocks wide and
. three high.
R $99D5 IY Pointer to the object
R $99D5 O:F Carry flag set if there's any landscape
  $99D5,$03 Call #R$99FF.
  $99D8,$04 Combine both tiles in the first row.
  $99DC,$0B Move to the row below, which is on the next page if this row is odd.
N $99E7 The object covers three rows, as it isn't always lined up with them.
@ $99E7 label=Test_Landscape_SixBlocks_SecondRow
  $99E7,$05 Add both tiles in the second row.
  $99EC,$0B Move to the row below, which is on the next page if the first row
. was even.
N $99F7 This is the last of the three rows.
@ $99F7 label=Test_Landscape_SixBlocks_ThirdRow
  $99F7,$07 Add the third row, and set the carry flag if there were any tiles.
  $99FE,$01 Return.

c $99FF Get Landscape Address
@ $99FF label=Get_LandscapeAddress
D $99FF Finds an object's position in the landscape map.
R $99FF IY Pointer to the object
R $99FF O:HL Pointer to the tile
  $99FF,$04 Fetch the left-hand column from *#R$8022.
  $9A03,$0F Add the object's row and column, as there are two rows in each page.
  $9A12,$01 Return.

c $9A13 Limit Vertical Position
@ $9A13 label=Limit_VerticalPosition
D $9A13 Stops an object from leaving the top or bottom of the playing area.
R $9A13 IY Pointer to the object
  $9A13,$07 Jump to #R$9A23 unless it's gone off the top.
  $9A1A,$08 Put it at the top.
  $9A22,$01 Return.
N $9A23 See if it's gone off the bottom.
@ $9A23 label=Limit_VerticalPosition_TestBottom
  $9A23,$03 Return if it hasn't.
  $9A26,$08 Put it at the bottom.
  $9A2E,$01 Return.

c $9A2F Limit Horizontal Position
@ $9A2F label=Limit_HorizontalPosition
D $9A2F Stops an object from leaving either side of the playing area.
R $9A2F IY Pointer to the object
  $9A2F,$08 Jump to #R$9A40 unless it's gone off the left-hand side.
  $9A37,$08 Put it at the left-hand side.
  $9A3F,$01 Return.
N $9A40 See if it's gone off the right-hand side.
@ $9A40 label=Limit_HorizontalPosition_TestRight
  $9A40,$03 Return if it hasn't.
  $9A43,$08 Put it at the right-hand side.
  $9A4B,$01 Return.

c $9A4C Flash Object
@ $9A4C label=Flash_Object
D $9A4C Changes an object to the next PAPER colour, leaving out #INK$00.
R $9A4C IY Pointer to the object
  $9A4C,$05 Move to the next colour.
  $9A51,$02,b$01 Keep only bits 3-5.
  $9A53,$04 Skip #INK$00.
N $9A57 The colour is never black, so the object can always be seen.
@ $9A57 label=Flash_Object_Store
  $9A57,$03 Store the new colour.
  $9A5A,$01 Return.

c $9A5B Object: Ship
@ $9A5B label=Object_UpdateShip
D $9A5B Moves the ship, fires its weapons and destroys it if it hits something.
R $9A5B IY Pointer to the ship
  $9A5B,$08 Jump to #R$9B54 if *#R$7F7B shows that it's already been destroyed.
  $9A63,$04 Point #REGix at the current player's data.
  $9A67,$0D Take one from *#R$80E6 on one interrupt in eight, and call #R$9C03
. if it's run out.
N $9A74 The ship's power has been dealt with, so move it.
@ $9A74 label=Object_UpdateShip_Controls
  $9A74,$03 Call #R$A6B6.
  $9A77,$04 Fetch the controls from *#R$8186.
  $9A7B,$02,b$01 Keep only bits 0-1, for left and right.
  $9A7D,$02 Jump to #R$9A8E if either of them is being pressed.
N $9A7F The player isn't pressing left or right, so slow the ship down by
. pushing it the other way.
  $9A7F,$09 Push to the left if the ship is moving right, or to the right if
. it's moving left.
N $9A88 The ship should only be slowed down if it's moving.
@ $9A88 label=Object_UpdateShip_TestStopped
  $9A88,$06 Jump to #R$9A90 unless the ship has stopped.
N $9A8E The player is steering, or the ship isn't moving.
@ $9A8E label=Object_UpdateShip_NoSlowing
  $9A8E,$02 Don't push the ship.
N $9A90 The horizontal controls are ready, so look at the vertical ones.
@ $9A90 label=Object_UpdateShip_Vertical
  $9A90,$03 Add this to the controls.
  $9A93,$06 Fetch the vertical position.
  $9A99,$02,b$01 Keep only bits 2-3, for up and down.
  $9A9B,$04 Jump to #R$9AAF with no vertical speed if neither of them is being
. pressed.
N $9A9F Work out the vertical speed. Also work out the furthest the ship can
. go in its current row, in case it's about to hit the landscape.
  $9A9F,$05 Fetch the player's speed, less #N$20.
  $9AA4,$06 Jump to #R$9AAF with the bottom of the row if down is being pressed.
  $9AAA,$05 Use the top of the row, and make the speed go upwards.
N $9AAF The ship doesn't build up speed vertically, so this replaces the old
. value.
@ $9AAF label=Object_UpdateShip_SetVertical
  $9AAF,$06 Store the vertical speed.
N $9AB5 Don't let the horizontal speed go over the limit.
  $9AB5,$06 Set the limit to the player's speed plus #N$20.
  $9ABB,$0E Fetch the horizontal speed as a positive number, and which direction
. it's in.
N $9AC9 The ship can always slow down, but it can't go any faster than its
. limit.
@ $9AC9 label=Object_UpdateShip_TestLimit
  $9AC9,$05 Forget the direction if the ship isn't at the limit.
N $9ACE The controls now only have the directions in which the ship can go.
@ $9ACE label=Object_UpdateShip_Move
  $9ACE,$03 Remove that direction from the controls.
  $9AD1,$04 Move the controls to the bits used by #R$9529.
  $9AD5,$04 Call #R$9529, keeping the furthest vertical position on the stack.
  $9AD9,$03 Call #R$9A13.
  $9ADC,$03 Call #R$9A2F.
  $9ADF,$06 Call #R$99D5, and restore the furthest vertical position from the
. stack.
  $9AE5,$06 Use it if the ship is touching the landscape.
N $9AEB The ship has moved as far as it can.
@ $9AEB label=Object_UpdateShip_Trail
  $9AEB,$08 Jump to #R$9B0F if the ship isn't moving.
N $9AF3 Add the new position to the trail, which the corner markers follow.
  $9AF3,$07 Move *#R$80BF to the next entry (going back to the start after #N$08
. entries).
  $9AFA,$0A Point #REGde at the entry in #R$80C0.
  $9B04,$0B Copy the ship's position.
N $9B0F Holding fire makes the ship flash, to show that it will use the next
. power-up it touches rather than moving on the selection.
@ $9B0F label=Object_UpdateShip_Colour
  $9B0F,$09 Use #COLOUR$70 and jump to #R$9B20 if *#R$8184 is less than #N$08.
  $9B18,$08 Otherwise, use the changing colour from *#R$7F79.
N $9B20 The colour has been chosen.
@ $9B20 label=Object_UpdateShip_SetColour
  $9B20,$03 Store the ship's colour.
  $9B23,$0B Jump to #R$9B34 if the player doesn't have a special weapon.
  $9B2E,$06 Call #R$91E2 to run its routine from #R$80EA.
N $9B34 The laser fires when fire is pressed, and again when it's released.
@ $9B34 label=Object_UpdateShip_Laser
  $9B34,$07 Call #R$9C1D if *#R$8185 is set.
N $9B3B See #POKE(invulnerable,Invulnerable).
@ $9B3B label=Object_UpdateShip_TestHit
  $9B3B,$05 Call #R$99D5, and jump to #R$9B4C if the ship has hit the landscape.
  $9B40,$0C Return unless the ship is touching an enemy, or one of their shots.
. Explosions and power-ups don't count.
N $9B4C Nothing in the game changes this byte, so the ship is always destroyed.
@ $9B4C label=Object_UpdateShip_TestSafe
  $9B4C,$05 Return if *#R$FFD7 isn't zero.
  $9B51,$03 Jump to #R$9B5F.
N $9B54 The ship has already been destroyed, so wait for the explosion to
. finish.
@ $9B54 label=Object_UpdateShip_Exploding
  $9B54,$05 Take one from *#R$7F7B, and return unless it's zero.
  $9B59,$05 Write #N$01 to *#R$7F7C, as the ship was destroyed.
  $9B5E,$01 Return.
N $9B5F See #POKE(immunity,Immunity).
@ $9B5F label=Object_UpdateShip_Destroy
  $9B5F,$05 Write #N$16 to *#R$7F7B.
  $9B64,$08 Point #REGhl at the flags of #R$F36C, and set a counter for #N$10
. objects.
N $9B6C Everything disappears, to make way for the explosion.
@ $9B6C label=Object_UpdateShip_RemoveLoop
  $9B6C,$05 Make the object inactive, and loop back to #R$9B6C until they're all
. gone.
  $9B71,$03 Call #R$9BAB.
  $9B74,$01 Return.

c $9B75 Set Difficulty
@ $9B75 label=Set_Difficulty
D $9B75 Makes the enemies fire more often when the player has more laser
. power, speed and weapons.
  $9B75,$04 Start with no firing column, and no change to how the enemies fire.
  $9B79,$0A Add the current player's laser power to their special weapon.
  $9B83,$06 Use firing column #N$30 if the total is at least #N$04.
N $9B89 Very powerful players also get enemies which fire in a different way.
@ $9B89 label=Set_Difficulty_TestSeven
  $9B89,$06 Change how the enemies fire if the total is at least #N($07).
N $9B8F The speed counts as well, but only for how often the enemies fire.
@ $9B8F label=Set_Difficulty_AddSpeed
  $9B8F,$0A Add the player's speed to the total, and multiply it by #N$04.
  $9B99,$02,b$01 Keep only bits 4-7.
  $9B9B,$07 Add *#R$81DE, and write the result to *#R$80E8.
  $9BA2,$04 Write the firing column to *#R$80E7.
  $9BA6,$04 Write the change to *#R$80E9.
  $9BAA,$01 Return.

c $9BAB Create Big Explosion
@ $9BAB label=Create_BigExplosion
D $9BAB Turns all five enemies into explosions around an object, when the ship
. or a large enemy is destroyed.
R $9BAB IY Pointer to the object
  $9BAB,$0D Fetch the object's position, less one column and one row.
  $9BB8,$08 Stash the object pointer on the stack, point #REGiy at #R$F398 and
. set a counter for #N$05 enemies.
N $9BC0 Each explosion goes to a random place near the object.
@ $9BC0 label=Create_BigExplosion_Loop
  $9BC0,$06 Get a random number from #R$8544, keeping the counter on the stack.
  $9BC6,$02,b$01 Keep only bits 0-1.
  $9BC8,$04 Place the explosion up to three columns across.
  $9BCC,$05 Use different bits of the random number.
  $9BD1,$02,b$01 Keep only bits 0-1.
  $9BD3,$0A Place the explosion up to three rows down.
  $9BDD,$05 Don't turn it into a power-up.
  $9BE2,$04 Make it active.
  $9BE6,$03 Call #R$A293.
  $9BE9,$03 Call #R$9A13.
  $9BEC,$03 Call #R$8544.
  $9BEF,$02,b$01 Keep only bits 0-1.
  $9BF1,$03 Use it for a delay, so that they don't all start together.
  $9BF4,$08 Move to the next enemy, and loop back to #R$9BC0 until they're all
. explosions.
  $9BFC,$02 Restore the object pointer from the stack.
  $9BFE,$04 Write #N$00 to *#R$8072, as they're all being used.
  $9C02,$01 Return.

c $9C03 Reduce Power
@ $9C03 label=Reduce_Power
D $9C03 Takes away some of a player's laser power and speed.
R $9C03 IX Pointer to the player's data
  $9C03,$05 Write #N$5A to *#R$80E6.
  $9C08,$09 Take one from the laser power, unless it's already zero.
N $9C11 The speed is reduced even if there isn't any laser power left.
@ $9C11 label=Reduce_Power_Speed
  $9C11,$08 Take #N$20 from the speed, and return if it would go below #N$40.
  $9C19,$03 Store the new speed.
  $9C1C,$01 Return.

c $9C1D Fire Laser
@ $9C1D label=Fire_Laser
D $9C1D Fires a shot from the ship's laser. The player can have one shot
. on-screen, plus one more for each level of laser power.
R $9C1D IY Pointer to the ship
  $9C1D,$06 Return if *#R$80BA is zero.
  $9C23,$0A Return if the player already has as many shots as their laser power
. allows.
  $9C2D,$01 Take one from the shots available.
  $9C2E,$09 Point #REGix at #R$F4F8, and set a counter for #N$04 shots.
N $9C37 The laser has four objects, whatever the laser power is.
@ $9C37 label=Fire_Laser_FindShot
  $9C37,$06 Jump to #R$9C42 if this shot isn't active.
  $9C3D,$04 Move to the next shot, and loop back to #R$9C37 until they've all
. been checked.
  $9C41,$01 Return.
N $9C42 This shot is free. One in every three comes from the top of the ship,
. and the others come from the bottom.
@ $9C42 label=Fire_Laser_Create
  $9C42,$04 Make the shot active.
  $9C46,$09 Fetch the ship's vertical position, and the distance to the bottom.
  $9C4F,$08 Count the shot, and jump to #R$9C5B unless it's the third.
  $9C57,$04 Go back to the first, and use the distance to the top.
N $9C5B The shot starts from the top or the bottom of the ship.
@ $9C5B label=Fire_Laser_SetPosition
  $9C5B,$0A Store the count, and set the vertical position of the shot.
  $9C65,$10 Start one column in front of the ship's position.
  $9C75,$05 Call #R$B2F0 for sound #N$02.
  $9C7A,$08 Write #N$06 to *#R$7F77, unless there's already a pulse on the
. status panel.
  $9C82,$01 Return.

c $9C83 Fire Bomb
@ $9C83 label=Fire_Bomb
D $9C83 Drops a bomb if fire has been held down for long enough. Collecting
. the power-up again lets the player have two at once.
R $9C83 IX Pointer to the current player's data
  $9C83,$03 Fetch the strength of the special weapon.
  $9C86,$06 Return unless *#R$8184 is exactly #N$03.
  $9C8C,$0A Jump to #R$9CA1 if #R$F5D4 isn't active.
  $9C96,$02 Return unless the player can have two bombs.
  $9C98,$09 Return if #R$F5A8 is active as well.
N $9CA1 One of the two bombs is ready to drop.
@ $9CA1 label=Fire_Bomb_Create
  $9CA1,$04 Make the bomb active.
  $9CA5,$07 Clear the vertical speed.
  $9CAC,$04 Allow it to bounce until it's hit the landscape #N$03 times.
N $9CB0 The missiles use this as well.
@ $9CB0 label=Set_WeaponPosition
  $9CB0,$08 Copy the low byte of the ship's horizontal position from
. #R$F36C(#N$F36F).
  $9CB8,$07 Start two columns further along.
  $9CBF,$05 Copy the low byte of the vertical position.
  $9CC4,$05 Start one row further down.
  $9CC9,$01 Return.

c $9CCA Fire Homing Missile
@ $9CCA label=Fire_HomingMissile
D $9CCA Fires a homing missile if it's locked on to an enemy.
  $9CCA,$05 Return if fire isn't being pressed.
  $9CCF,$09 Return if #R$F5D4 is already active.
  $9CD8,$05 Return if *#R$80E2 shows that there isn't a target.
  $9CDD,$04 Make the missile active.
  $9CE1,$09 Copy the target from *#R$80E0.
  $9CEA,$04 Write #COLOUR$38 to its colour.
  $9CEE,$04 Point it to the right.
  $9CF2,$04 Let it fly for #N$4B turns.
  $9CF6,$04 Let it turn straight away.
  $9CFA,$03 Call #R$9CB0.
  $9CFD,$01 Return.

c $9CFE Fire Seeker Missile
@ $9CFE label=Fire_SeekerMissile
D $9CFE Fires the seeker missile, or sends it after the enemies again if it's
. come back to the ship.
R $9CFE IY Pointer to the ship
  $9CFE,$06 Return unless *#R$8184 is exactly #N($07).
  $9D04,$0A Return unless the player has the seeker missile.
  $9D0E,$0A Jump to #R$9D1F if #R$F5D4 isn't active.
  $9D18,$05 Return if it's already looking for enemies.
  $9D1D,$02 Jump to #R$9D3E.
N $9D1F Fire a new one.
@ $9D1F label=Fire_SeekerMissile_Create
  $9D1F,$03 Call #R$9CB0.
  $9D22,$04 Make the missile active.
  $9D26,$06 Reset the turning timer.
  $9D2C,$06 Stash the ship pointer on the stack, and point #REGiy at the missile
. (using the stack).
  $9D32,$04 Point it to the right.
  $9D36,$06 Call #R$98F1 with the missile's speed.
  $9D3C,$02 Restore the ship pointer from the stack.
N $9D3E The missile looks for enemies in order, whether it's new or has come
. back to the ship.
@ $9D3E label=Fire_SeekerMissile_FirstTarget
  $9D3E,$0D Start with the first enemy, at #R$F398.
  $9D4B,$01 Return.

c $9D4C Collect Power-Up: Speed
@ $9D4C label=CollectPowerUp_Speed
D $9D4C Makes the ship faster.
R $9D4C IX Pointer to the current player's data
  $9D4C,$05 Write #N$BB to *#R$80E6.
  $9D51,$06 Return if the speed is already #N($A0), which is the fastest.
  $9D57,$05 Add #N$20 to the speed.
  $9D5C,$01 Return.

c $9D5D Collect Power-Up: Laser Power
@ $9D5D label=CollectPowerUp_LaserPower
D $9D5D Lets the player have one more laser shot on-screen.
R $9D5D IX Pointer to the current player's data
  $9D5D,$0A Add one to the laser power, unless it's already #N$03.
  $9D67,$01 Return.

c $9D68 Collect Power-Up: Bombs
@ $9D68 label=CollectPowerUp_Bombs
D $9D68 Gives the player bombs, or a second one at once if they already have
. them.
R $9D68 IX Pointer to the current player's data
  $9D68,$0B Set the strength to #N$01 if the player already has bombs.
N $9D73 Any other special weapon is replaced.
@ $9D73 label=CollectPowerUp_Bombs_Set
  $9D73,$04 Set the special weapon to #N$02.
  $9D77,$05 Make #R$F600 (the corner markers) inactive.
  $9D7C,$07 Set up the bomb at #R$F5D4.
  $9D83,$04 Set up the bomb at #R$F5A8.
N $9D87 This is used for both of the bombs.
@ $9D87 label=CollectPowerUp_Bombs_SetUp
  $9D87,$04 Make the bomb inactive.
  $9D8B,$07 Don't accelerate horizontally.
  $9D92,$07 Accelerate downwards by #N$10 on every turn.
  $9D99,$07 Move two pixels to the right on every turn.
  $9DA0,$04 Set the object type to #N$09.
  $9DA4,$01 Return.

c $9DA5 Collect Power-Up: Homing Missiles
@ $9DA5 label=CollectPowerUp_HomingMissiles
D $9DA5 Gives the player homing missiles, and the corner markers to aim them
. with.
R $9DA5 IX Pointer to the current player's data
  $9DA5,$08 Set the special weapon to #N($03), with no extra strength.
  $9DAD,$05 Make #R$F5A8 inactive.
  $9DB2,$08 Make #R$F5D4 inactive.
  $9DBA,$04 Set the object type to #N$0A.
  $9DBE,$0C Set its speed to #N($04), turning by up to #N$02 on every turn.
  $9DCA,$05 Make #R$F600 (the corner markers) active.
  $9DCF,$03 Call #R$9E16.
  $9DD2,$0A Clear the target in *#R$80E0 and *#R$80E2.
  $9DDC,$01 Return.

c $9DDD Collect Power-Up: Seeker Missile
@ $9DDD label=CollectPowerUp_SeekerMissile
D $9DDD Gives the player the seeker missile.
R $9DDD IX Pointer to the current player's data
  $9DDD,$05 Make #R$F600 (the corner markers) inactive.
  $9DE2,$08 Set the special weapon to #N($04), with no extra strength.
  $9DEA,$08 Make #R$F5D4 inactive.
  $9DF2,$04 Set the object type to #N($07).
  $9DF6,$0C Set its speed to #N($04), turning by up to #N$02 on every turn.
  $9E02,$01 Return.

c $9E03 Object: Corner Markers
@ $9E03 label=Object_UpdateCornerMarkers
D $9E03 Moves the corner markers in front of the ship. They follow where it's
. been, so they lag behind a little.
R $9E03 IY Pointer to the corner markers
  $9E03,$0A Use #COLOUR($78), or #COLOUR$70 if *#R$80E2 shows that there's a
. target.
N $9E0D The colour tells the player when the missile is locked on.
@ $9E0D label=Object_UpdateCornerMarkers_SetColour
  $9E0D,$03 Store the colour of the markers.
  $9E10,$06 Write the enemies inside the markers to *#R$80E4.
N $9E16 This is also used by #R$9DA5, to put the markers in the right place to
. begin with.
@ $9E16 label=Set_CornerMarkersPosition
  $9E16,$0C Point #REGhl at the oldest entry in #R$80C0, using *#R$80BF.
  $9E22,$05 Copy the low byte of the horizontal position to #R$F600(#N$F603).
  $9E27,$06 Move it #N$0A columns further along.
  $9E2D,$04 Copy the vertical position.
  $9E31,$01 Return.

c $9E32 Object: Laser Shot
@ $9E32 label=Object_UpdateLaserShot
D $9E32 Moves a laser shot, and removes it when it hits something.
R $9E32 IY Pointer to the shot
  $9E32,$08 Combine *#R$80BD and *#R$80BE, and find everything which isn't in
. either of them.
  $9E3A,$02,b$01 Keep only bits 0-4, for the enemies.
  $9E3C,$05 Jump to #R$9E57 if the shot is touching any of them.
  $9E41,$05 Call #R$99B1, and jump to #R$9E57 if it's hit the landscape.
  $9E46,$0B Move the shot ten pixels to the right.
  $9E51,$02,b$01 Keep only bits 0-6 of the column.
  $9E53,$04 Jump to #R$9E60 if it's still on the screen.
N $9E57 The shot has hit something, or gone off the screen.
@ $9E57 label=Object_UpdateLaserShot_Remove
  $9E57,$04 Make the shot inactive.
  $9E5B,$04 Add #N$01 to *#R$80BA.
  $9E5F,$01 Return.
N $9E60 Nothing has stopped the shot.
@ $9E60 label=Object_UpdateLaserShot_Store
  $9E60,$06 Store the new position.
  $9E66,$01 Return.

c $9E67 Object: Bomb
@ $9E67 label=Object_UpdateBomb
D $9E67 Moves a bomb, which falls and bounces off the landscape.
R $9E67 IY Pointer to the bomb
  $9E67,$03 Fetch *#R$7F62.
  $9E6A,$02,b$01 Keep only bit 0.
  $9E6C,$05 Call #R$9A4C on every other interrupt.
N $9E71 Anything that the bomb touches is destroyed, but it doesn't stop the
. bomb.
@ $9E71 label=Object_UpdateBomb_Hits
  $9E71,$08 Add the enemies it's touching to *#R$80E5.
  $9E79,$07 Jump to #R$9ECE if it's gone off the right-hand side.
  $9E80,$0E Stash the vertical position and speed on the stack.
  $9E8E,$05 Call #R$9529 to accelerate downwards.
  $9E93,$07 Jump to #R$9ED3 if it's gone off the bottom.
  $9E9A,$05 Call #R$99A9, and restore the old speed and position from the stack.
  $9E9F,$04 Jump to #R$9EC6 if it hasn't hit the landscape.
N $9EA3 Bounce with half of the speed.
  $9EA3,$05 Call #R$B2F0 for sound #N$03.
  $9EA8,$10 Reverse the vertical speed, and halve it.
  $9EB8,$07 Move it from the old position instead.
  $9EBF,$03 Take one from the number of bounces left.
  $9EC2,$04 Call #R$99A9, and make a note if it's still in the landscape.
N $9EC6 The bomb might still be in the landscape after bouncing, for example
. in a narrow gap.
@ $9EC6 label=Object_UpdateBomb_TestStuck
  $9EC6,$03 Jump to #R$9ECE if it's stuck in the landscape.
  $9EC9,$05 Return if there are any bounces left.
N $9ECE This is the end of the bomb.
@ $9ECE label=Object_UpdateBomb_Remove
  $9ECE,$04 Make the bomb inactive.
  $9ED2,$01 Return.
N $9ED3 It's gone off the bottom.
@ $9ED3 label=Object_UpdateBomb_OffBottom
  $9ED3,$04 Restore the stack pointer to where it should be, and jump to
. #R$9ECE.

c $9ED7 Object: Homing Missile
@ $9ED7 label=Object_UpdateHomingMissile
D $9ED7 Moves the homing missile towards its target.
R $9ED7 IY Pointer to the missile
  $9ED7,$06 Take one from the time left, and jump to #R$9F03 if it's run out.
  $9EDD,$03 Call #R$9A4C.
  $9EE0,$06 Jump to #R$9EFF if *#R$80E2 shows that there isn't a target any
. more.
  $9EE6,$03 Test if the missile is touching its target.
  $9EE9,$06 Write the enemies it's touching to *#R$80E3.
  $9EEF,$02 Jump to #R$9F0E if it's hit the target.
  $9EF1,$03 Call #R$96E2.
  $9EF4,$03 Call #R$9A13.
  $9EF7,$08 Return if it's still on the screen.
N $9EFF There's nothing left to chase, so make it fade away.
@ $9EFF label=Object_UpdateHomingMissile_GiveUp
  $9EFF,$04 Set the time left to run out.
N $9F03 The missile has run out of time.
@ $9F03 label=Object_UpdateHomingMissile_Fade
  $9F03,$03 Fetch the colour.
  $9F06,$02,b$01 Keep only bits 3-5, for the PAPER.
  $9F08,$06 Move to the colour before it, and return unless that's #INK$00.
N $9F0E The missile has hit its target, or finished fading away.
@ $9F0E label=Object_UpdateHomingMissile_Remove
  $9F0E,$04 Make the missile inactive.
  $9F12,$01 Return.

c $9F13 Object: Seeker Missile
@ $9F13 label=Object_UpdateSeekerMissile
D $9F13 Moves the seeker missile after each of the enemies in turn. When there
. aren't any left, it follows the ship.
R $9F13 IY Pointer to the missile
  $9F13,$03 Call #R$9A4C.
  $9F16,$09 Point #REGix at the target (using the stack).
  $9F1F,$06 Jump to #R$9F50 if the target isn't active.
N $9F25 Only object type #N$02 can be chased. It's tested twice, so the second
. test never makes a difference.
  $9F25,$07 Jump to #R$9F30 if the target is an enemy.
  $9F2C,$04 Jump to #R$9F50 if it isn't.
N $9F30 There's something to follow, even if it's only the ship.
@ $9F30 label=Object_UpdateSeekerMissile_Move
  $9F30,$08 Add the enemies it's touching to *#R$80E5.
  $9F38,$03 Call #R$96E2.
  $9F3B,$03 Call #R$9A13.
  $9F3E,$05 Call #R$99A9, and jump to #R$9F4B if it's hit the landscape.
  $9F43,$08 Return if it's still on the screen.
N $9F4B Unlike the bombs, the missile can't touch the landscape.
@ $9F4B label=Object_UpdateSeekerMissile_Remove
  $9F4B,$04 Make the missile inactive.
  $9F4F,$01 Return.
N $9F50 The target has gone, so look for another one.
@ $9F50 label=Object_UpdateSeekerMissile_NextTarget
  $9F50,$06 Jump to #R$9F30 if it's already following the ship.
  $9F56,$03 Set the size of an object.
N $9F59 Carry on from the last target, so that every enemy gets a turn.
@ $9F59 label=Object_UpdateSeekerMissile_FindLoop
  $9F59,$05 Move to the next enemy, and jump to #R$9F65 unless they've all been
. checked.
  $9F5E,$07 Follow #R$F36C (the ship) and jump to #R$9F7D.
N $9F65 See if this enemy can be chased.
@ $9F65 label=Object_UpdateSeekerMissile_TestEnemy
  $9F65,$08 Jump back to #R$9F59 if it isn't active.
  $9F6D,$08 Jump to #R$9F7A if it's an enemy.
  $9F75,$05 Jump back to #R$9F59 if it isn't.
N $9F7A This enemy is the next one to chase.
@ $9F7A label=Object_UpdateSeekerMissile_FoundEnemy
  $9F7A,$03 Point #REGhl at the enemy (using the stack).
N $9F7D The number shows which enemy to carry on from the next time.
@ $9F7D label=Object_UpdateSeekerMissile_SetTarget
  $9F7D,$09 Store the target and its number.
  $9F86,$02 Jump to #R$9F30.

c $9F88 Object: Enemy
@ $9F88 label=Object_UpdateEnemy
D $9F88 Moves an enemy, lets it fire and destroys it when it's been hit enough
. times.
R $9F88 IY Pointer to the enemy
  $9F88,$0C Jump to #R$9F9B unless it's a long way off either side of the
. screen.
N $9F94 The enemy has gone, so the player can't get the bonus for its wave.
@ $9F94 label=Object_UpdateEnemy_Escaped
  $9F94,$03 Call #R$994A.
  $9F97,$03 Call #R$992A.
  $9F9A,$01 Return.
N $9F9B The enemy is still around.
@ $9F9B label=Object_UpdateEnemy_Move
  $9F9B,$03 Call #R$94CB.
  $9F9E,$03 Call #R$9A13.
  $9FA1,$03 Call #R$A0EB.
  $9FA4,$05 Return if this enemy can't be destroyed.
  $9FA9,$09 Jump to #R$9FBB if it's been hit by a bomb or the seeker missile.
  $9FB2,$05 Return if *#R$80BB shows that it hasn't been hit by anything else.
  $9FB7,$04 Take one from the hits needed, and return if there are any left.
N $9FBB The enemy has been hit enough times.
@ $9FBB label=Object_UpdateEnemy_Destroy
  $9FBB,$03 Call #R$994E.
  $9FBE,$03 Call #R$A293.
  $9FC1,$06 Call #R$A489 to add the points for this enemy.
  $9FC7,$01 Return.

c $9FC8 Object: Target Enemy
@ $9FC8 label=Object_UpdateTargetEnemy
D $9FC8 The same as #R$9F88, but for enemies which the homing missiles can
. lock on to. Bombs and the seeker missile don't hurt them.
R $9FC8 IY Pointer to the enemy
  $9FC8,$0C Jump to #R$9FE4 unless it's a long way off either side of the
. screen.
N $9FD4 The enemy has gone, so it can't be hit by the homing missile.
@ $9FD4 label=Object_UpdateTargetEnemy_Escaped
  $9FD4,$09 Clear its bit in *#R$80E2, in case it was the target.
  $9FDD,$03 Call #R$994A.
  $9FE0,$03 Call #R$992A.
  $9FE3,$01 Return.
N $9FE4 The enemy is still around.
@ $9FE4 label=Object_UpdateTargetEnemy_Move
  $9FE4,$03 Call #R$94CB.
  $9FE7,$03 Call #R$9A13.
  $9FEA,$03 Call #R$A0EB.
  $9FED,$07 Jump to #R$A004 if *#R$80E2 shows that there's already a target.
  $9FF4,$08 Jump to #R$A004 if *#R$80E4 shows that this enemy isn't inside the
. corner markers.
  $9FFC,$08 Make this enemy the target.
N $A004 Show the player which enemy the missiles are locked on to.
@ $A004 label=Object_UpdateTargetEnemy_TestTarget
  $A004,$05 Jump to #R$A014 if this enemy isn't the target.
  $A009,$0B Make it flash, using the changing colour from *#R$7F79.
N $A014 A homing missile only counts if it was sent after this enemy.
@ $A014 label=Object_UpdateTargetEnemy_TestHit
  $A014,$0B Jump to #R$A028 if it's the target and *#R$80E3 shows that the
. missile has hit it.
  $A01F,$05 Return if *#R$80BB shows that it hasn't been hit by anything else.
  $A024,$04 Take one from the hits needed, and return if there are any left.
N $A028 The enemy has been destroyed.
@ $A028 label=Object_UpdateTargetEnemy_Destroy
  $A028,$09 Clear its bit in *#R$80E2, in case it was the target.
  $A031,$03 Call #R$994E.
  $A034,$03 Call #R$A293.
  $A037,$06 Call #R$A489 to add the points for this enemy.
  $A03D,$01 Return.

c $A03E Object: Large Enemy
@ $A03E label=Object_UpdateLargeEnemy
D $A03E Moves a large enemy. It takes a lot of hits to destroy, but a homing
. missile counts as four of them.
R $A03E IY Pointer to the enemy
  $A03E,$0C Jump to #R$A055 unless it's a long way off either side of the
. screen.
N $A04A The enemy has gone, so it can't be hit by the homing missile.
@ $A04A label=Object_UpdateLargeEnemy_Escaped
  $A04A,$04 Clear *#R$80E2.
  $A04E,$03 Call #R$994A.
  $A051,$03 Call #R$992A.
  $A054,$01 Return.
N $A055 The enemy is still around.
@ $A055 label=Object_UpdateLargeEnemy_Move
  $A055,$03 Call #R$94CB.
  $A058,$03 Call #R$9A13.
N $A05B It's seven rows high, so don't draw the ones which are below the
. playing area.
  $A05B,$09 Start with all of the rows, and jump to #R$A06A if they all fit.
  $A064,$02 Set a counter for the rows which don't.
N $A066 Every row which is below the playing area has to be left out.
@ $A066 label=Object_UpdateLargeEnemy_RowLoop
  $A066,$04 Remove a row, and loop back to #R$A066 until the rest fit.
N $A06A The rows which can be seen are known.
@ $A06A label=Object_UpdateLargeEnemy_SetRows
  $A06A,$03 Store the rows to draw.
  $A06D,$03 Call #R$A0EB.
  $A070,$07 Jump to #R$A087 if *#R$80E2 shows that there's already a target.
  $A077,$08 Jump to #R$A087 if *#R$80E4 shows that this enemy isn't inside the
. corner markers.
  $A07F,$08 Make this enemy the target.
N $A087 Show the player which enemy the missiles are locked on to.
@ $A087 label=Object_UpdateLargeEnemy_TestTarget
  $A087,$05 Jump to #R$A097 if this enemy isn't the target.
  $A08C,$0B Make it flash, using the changing colour from *#R$7F79.
N $A097 A homing missile only counts if it was sent after this enemy.
@ $A097 label=Object_UpdateLargeEnemy_TestMissile
  $A097,$0B Jump to #R$A0B0 unless it's the target and *#R$80E3 shows that the
. missile has hit it.
  $A0A2,$08 Take #N$04 from the hits needed.
  $A0AA,$06 Clear *#R$80E2, and jump to #R$A0BD.
N $A0B0 See if anything else has hit it.
@ $A0B0 label=Object_UpdateLargeEnemy_TestHit
  $A0B0,$07 Return if *#R$80BB shows that nothing has.
  $A0B7,$03 Call #R$9A4C.
  $A0BA,$03 Take one from the hits needed.
N $A0BD Every hit makes the sound of an explosion, even if it isn't the last.
@ $A0BD label=Object_UpdateLargeEnemy_Noise
  $A0BD,$12 Start the explosion noise, by setting all three patterns in #R$7F7E.
  $A0CF,$05 Return if there are any hits left.
  $A0D4,$04 Clear *#R$80E2.
  $A0D8,$03 Call #R$994E.
  $A0DB,$06 Move two columns to the right, to be nearer the middle of the enemy.
  $A0E1,$03 Call #R$9BAB.
  $A0E4,$06 Call #R$A489 to add the points for this enemy.
  $A0EA,$01 Return.

c $A0EB Fire Enemy Shot
@ $A0EB label=Fire_EnemyShot
D $A0EB Decides if an enemy should fire, and creates the shot.
R $A0EB IY Pointer to the enemy
N $A0EB See #POKE(enemies_dont_shoot_alt,Enemies don't shoot (alt)).
  $A0EB,$05 Return if this enemy never fires.
  $A0F0,$06 Jump to #R$A0FE if it's already fired.
  $A0F6,$08 Jump to #R$A113 if it's in the column from *#R$80E7.
N $A0FE Otherwise, leave it to chance. Each enemy only gets one interrupt in
. eight.
@ $A0FE label=Fire_EnemyShot_TestTurn
  $A0FE,$08 Return unless *#R$7F63 shows that it's this enemy's turn.
  $A106,$09 Get a random number from #R$8544, and jump to #R$A113 if it's less
. than *#R$80E8.
  $A10F,$04 Return unless the rest is less than this enemy's own chance of
. firing.
N $A113 The enemy should fire, but there are only three shots between all of
. them.
@ $A113 label=Fire_EnemyShot_FindShot
  $A113,$07 Return if *#R$8074 is zero, or take one from it.
  $A11A,$09 Point #REGix at #R$F474, and set a counter for #N$03 shots.
N $A123 See #POKE(enemies_dont_shoot,Enemies don't shoot).
@ $A123 label=Fire_EnemyShot_FindLoop
  $A123,$06 Jump to #R$A12D if this shot isn't active.
  $A129,$04 Move to the next shot, and loop back to #R$A123 until they've all
. been checked.
N $A12D This shot is free, so put it in front of the enemy.
@ $A12D label=Fire_EnemyShot_Create
  $A12D,$04 Make the shot active.
  $A131,$11 Start one and a half columns across from the enemy.
  $A142,$07 Start one and a half rows down.
  $A149,$06 Use the bottom row if that's below the playing area.
N $A14F The shot is always somewhere in the playing area.
@ $A14F label=Fire_EnemyShot_SetRow
  $A14F,$07 Store the vertical position.
  $A156,$02 Stash the enemy pointer on the stack.
N $A158 Copy how this enemy fires, which came from #R$6B15.
  $A158,$03 Fetch the byte for the speed and turning.
  $A15B,$02,b$01 Keep only bits 0-2.
  $A15D,$01 Copy the speed into #REGb.
  $A15E,$09 Set how often the shot can turn.
  $A167,$04 Fetch the byte for the speed and turning again.
  $A16B,$02,b$01 Keep only bits 0-2.
  $A16D,$03 Store the speed.
  $A170,$07 Store how far it can turn each time.
  $A177,$06 Set how long the shot will last.
  $A17D,$07 Fetch how it's aimed, and point #REGiy at the shot (using the
. stack).
  $A184,$04 Jump to #R$A199 if it's aimed at the ship.
  $A188,$04 Jump to #R$A192 if it goes in a random direction.
  $A18C,$02,b$01 Keep only bits 2-7, for a direction which never changes.
  $A18E,$04 Move the direction to the right bits and jump to #R$A1B3.
N $A192 Fire in a random direction.
@ $A192 label=Fire_EnemyShot_RandomDirection
  $A192,$03 Fetch the last random number from *#R$7F71.
  $A195,$02,b$01 Keep only bits 0-5.
  $A197,$02 Jump to #R$A1B3.
N $A199 Aim at the ship.
@ $A199 label=Fire_EnemyShot_AimAtShip
  $A199,$06 Jump to #R$A1A7 if the aim is perfect.
  $A19F,$03 Fetch the last random number from *#R$7F71.
  $A1A2,$02,b$01 Keep only bits 0-2.
  $A1A4,$03 Miss by up to #N$04 in either direction.
N $A1A7 The aim is adjusted after finding the right direction.
@ $A1A7 label=Fire_EnemyShot_FindShip
  $A1A7,$09 Call #R$989F to find the direction of #R$F36C (the ship).
  $A1B0,$01 Add the amount to miss by.
  $A1B1,$02,b$01 Keep only bits 0-5.
N $A1B3 The direction has been chosen, whichever way that was.
@ $A1B3 label=Fire_EnemyShot_SetDirection
  $A1B3,$09 Store the direction, and call #R$98F1 with the shot's speed.
  $A1BC,$02 Restore the enemy pointer from the stack.
  $A1BE,$04 Show that this enemy has fired.
  $A1C2,$05 Call #R$B2F0 for sound #N$01.
  $A1C7,$01 Return.

c $A1C8 Object: Explosion
@ $A1C8 label=Object_UpdateExplosion
D $A1C8 Animates an explosion. When it's finished it either disappears or
. turns into a power-up.
R $A1C8 IY Pointer to the explosion
  $A1C8,$03 Fetch *#R$7F62.
  $A1CB,$02,b$01 Keep only bit 0.
  $A1CD,$01 Return on every other interrupt.
  $A1CE,$06 Take one from the delay, and jump to #R$A1D9 if it's finished.
  $A1D4,$04 Hide the explosion, by giving it no colour.
  $A1D8,$01 Return.
N $A1D9 The explosion has started.
@ $A1D9 label=Object_UpdateExplosion_NextFrame
  $A1D9,$08 Move to the next frame, and jump to #R$A1EC if there is one.
  $A1E1,$07 Jump to #R$992A if this explosion doesn't have a power-up in it.
  $A1E8,$03 Jump to #R$A2D6.
N $A1EB Nothing gets here, as both of the jumps above have already gone
. somewhere else.
  $A1EB,$01 Return.
N $A1EC Show the new frame, and make it darker.
@ $A1EC label=Object_UpdateExplosion_SetFrame
  $A1EC,$03 Store the new frame.
  $A1EF,$06 Return if the colour is already #COLOUR$50.
  $A1F5,$02 Move to the PAPER colour before it.
  $A1F7,$02,b$01 Keep only bits 3-6.
  $A1F9,$03 Store the new colour.
  $A1FC,$01 Return.

c $A1FD Object: Power-Up
@ $A1FD label=Object_UpdatePowerUp
D $A1FD Moves a power-up along with the landscape, and lets the player collect
. it. Touching it moves the selection to the next power-up, but touching it
. while holding fire gives the player the one which is selected.
R $A1FD IY Pointer to the power-up
N $A1FD See
. #POKE(picks_up_power_ups_automatically,Picks up power-ups automatically).
  $A1FD,$08 Jump to #R$A24C if the ship isn't touching it.
  $A205,$04 Point #REGix at the current player's data.
  $A209,$07 Jump to #R$A224 if *#R$8184 shows that fire hasn't been held down
. for long enough.
  $A210,$07 Fetch the selected power-up, and go back to the first one.
  $A217,$06 Call #R$91E2 to run its routine from #R$80F0.
  $A21D,$07 Call #R$B2F0 for sound #N($06), and jump to #R$A240.
N $A224 Move the selection on instead.
@ $A224 label=Object_UpdatePowerUp_MoveSelection
  $A224,$05 Call #R$B2F0 for sound #N$05.
  $A229,$08 Jump to #R$A23D unless that was the last power-up.
  $A231,$06 Call #R$A489 to add some extra points for going all the way round.
  $A237,$05 Write #N$B4 to *#R$80E6.
  $A23C,$01 Go back to the first power-up.
N $A23D The selection has moved, but the player doesn't get anything yet.
@ $A23D label=Object_UpdatePowerUp_StoreSelection
  $A23D,$03 Store the selected power-up.
N $A240 The player has touched the power-up, so there's always something to
. show and some points.
@ $A240 label=Object_UpdatePowerUp_Collected
  $A240,$05 Set bit 2 of *#R$81C5, to show the selected power-up.
  $A245,$05 Call #R$A489 to add the points for collecting it.
  $A24A,$02 Jump to #R$A25F.
N $A24C The ship isn't touching it.
@ $A24C label=Object_UpdatePowerUp_Move
  $A24C,$03 Call #R$9640.
  $A24F,$06 Make it flash, using *#R$80BC.
  $A255,$05 Return if it's still on the screen.
N $A25A The player missed it, which brings the next loss of power much closer.
  $A25A,$05 Halve *#R$80E6.
N $A25F The power-up has been collected or missed.
@ $A25F label=Object_UpdatePowerUp_Remove
  $A25F,$03 Call #R$992A.
  $A262,$01 Return.

c $A263 Object: Enemy Shot
@ $A263 label=Object_UpdateEnemyShot
D $A263 Moves an enemy shot. Some of them can turn to follow the ship.
R $A263 IY Pointer to the shot
  $A263,$05 Take one from the time left, and jump to #R$A28F if it's run out.
  $A268,$09 Jump to #R$A28F if it's hit the ship.
  $A271,$05 Call #R$99A9, and jump to #R$A28F if it's hit the landscape.
  $A276,$03 Call #R$96E2.
  $A279,$07 Jump to #R$A28F if it's gone off the top.
  $A280,$04 Jump to #R$A28F if it's gone off the bottom.
  $A284,$08 Jump to #R$A28F if it's gone off the left-hand side.
  $A28C,$03 Return unless it's gone off the right-hand side.
N $A28F The shot has hit something, run out of time or left the screen.
@ $A28F label=Object_UpdateEnemyShot_Remove
  $A28F,$03 Call #R$9941.
  $A292,$01 Return.

c $A293 Start Explosion
@ $A293 label=Start_Explosion
D $A293 Turns an enemy into an explosion.
R $A293 IY Pointer to the enemy
N $A293 #HTML(#AUDIO0(explosion.wav)(#INCLUDE(Explosion)))
  $A293,$12 Start the explosion noise, by setting all three patterns in #R$7F7E.
  $A2A5,$05 Set the object type to #N$03.
  $A2AA,$09 Set the sprite to #R$7EA1.
  $A2B3,$04 Start with the first frame.
  $A2B7,$04 Draw three rows.
  $A2BB,$04 Start straight away.
  $A2BF,$0E Clear its bit in *#R$80BD, and set it in *#R$80BE.
  $A2CD,$04 Write #COLOUR$70 to its colour.
  $A2D1,$04 Line it up with a column.
  $A2D5,$01 Return.

c $A2D6 Start Power-Up
@ $A2D6 label=Start_PowerUp
D $A2D6 Turns an explosion into a power-up, if there's room for it.
R $A2D6 IY Pointer to the explosion
  $A2D6,$0D Line it up with the nearest row.
N $A2E3 A power-up can't be put inside the landscape, so there won't be one if
. there isn't room.
@ $A2E3 label=Start_PowerUp_TestLandscape
  $A2E3,$06 Call #R$99BB, and jump to #R$992A if it's touching the landscape.
  $A2E9,$05 Draw two rows.
  $A2EE,$05 Set the object type to #N$04.
  $A2F3,$08 Take #N$02 from the kind of power-up.
N $A2FB There are meant to be two kinds, but they look the same.
  $A2FB,$05 Point #REGhl at #R$7EBB, and jump to #R$A303 for the first kind.
  $A300,$03 Point #REGhl at the same sprite for the other kind.
N $A303 The rest is the same for both kinds.
@ $A303 label=Start_PowerUp_SetSprite
  $A303,$06 Store the sprite.
  $A309,$0E Clear its bit in *#R$80BE, and set it in *#R$80BD.
  $A317,$04 Write #COLOUR$08 to its colour.
  $A31B,$05 Call #R$B2F0 for sound #N$04.
  $A320,$01 Return.

c $A321 Print Character
@ $A321 label=Print_Character
D $A321 Prints a character and moves to the next position, or deals with a
. control code. Normal characters come from the ROM font at
. #SKOOLKID$3D00(CHARSET), but are made bolder on the way.
R $A321 A Character, control code or value for the last control code
  $A321,$04 Stash #REGaf, #REGhl, #REGde and #REGbc on the stack.
  $A325,$01 Keep the character in #REGc.
  $A326,$07 Jump to #R$A384 if *#R$80AD shows that a control code is waiting for
. this value.
  $A32D,$05 Jump to #R$A36E if this is a control code, as its value comes next.
N $A332 This is a character, so find its graphics.
  $A332,$04 Multiply the character by #N$08.
  $A336,$02,b$01 Keep only bits 0-2, for the high byte.
  $A338,$03 Work out the low byte.
  $A33B,$03 Fetch the print position from *#R$80AA.
  $A33E,$04 Write *#R$80AC to it.
  $A342,$04 Move the print position along.
M $A346,$08 Change the address to one in the screen buffer.
  $A346,$05 Go back to this position, and multiply the high byte by #N$08.
  $A34B,$02,b$01 Flip bits 1 and 7.
  $A34D,$01 Write it back.
  $A34E,$01 Swap the screen address and the graphics.
  $A34F,$05 Jump to #R$A376 if this is one of the game's own characters.
  $A354,$04 Add the address of #SKOOLKID$3D00(CHARSET), less #N$0100 as the
. first character is a space (#N$20).
N $A358 The left-hand half of each line is thickened, and the top line is
. moved up to leave a gap under it.
  $A358,$03 Set a counter for #N$06 lines, and which pixels to thicken.
  $A35B,$06 Thicken the first line which isn't empty, and write it to the top.
  $A361,$04 Leave the next line empty.
N $A365 The rest of the lines are all handled in the same way.
@ $A365 label=Print_Character_Loop
  $A365,$09 Thicken a line, and loop back to #R$A365 until the character is
. done.
N $A36E The character is finished.
@ $A36E label=Print_Character_Finish
  $A36E,$04 Restore #REGbc, #REGde, #REGhl and #REGaf from the stack.
  $A372,$03 Write the character to *#R$80AD.
  $A375,$01 Return.
N $A376 The game's own characters are printed as they are.
@ $A376 label=Print_Character_Special
  $A376,$04 Point #REGhl at the character in #R$B54F.
  $A37A,$02 Set a counter for #N$08 lines.
N $A37C Each character is eight bytes, with one for each line.
@ $A37C label=Print_Character_SpecialLoop
  $A37C,$06 Copy a line, and loop back to #R$A37C until the character is done.
  $A382,$02 Jump to #R$A36E.
N $A384 A control code is waiting for this value.
@ $A384 label=Print_Character_ControlValue
  $A384,$04 Jump to #R$A399 if there isn't a control code with this number.
  $A388,$04 Turn the control code into an offset.
  $A38C,$07 Look up its routine in #R$A3A3.
  $A393,$04 Stash the address of #R$A399 on the stack, for the routine to return
. to.
  $A397,$02 Jump to the routine.
N $A399 The control code is finished.
@ $A399 label=Print_Character_ControlFinish
  $A399,$05 Write #N$20 to *#R$80AD, as nothing is waiting.
  $A39E,$04 Restore #REGbc, #REGde, #REGhl and #REGaf from the stack.
  $A3A2,$01 Return.

b $A3A3 Jump Table: Control Codes
@ $A3A3 label=JumpTable_ControlCodes
D $A3A3 The routine for each control code, from #N$00 to #N$06.
W $A3A3,$0E,$02

c $A3B1 Control Code: Colour
@ $A3B1 label=ControlCode_Colour
D $A3B1 Sets the whole colour, for control code #N$00.
R $A3B1 C Colour
  $A3B1,$04 Write the colour to *#R$80AC.
  $A3B5,$01 Return.

c $A3B6 Control Code: INK
@ $A3B6 label=ControlCode_Ink
D $A3B6 Sets the INK and leaves everything else alone, for control code #N$01.
R $A3B6 C INK colour
  $A3B6,$04 Fetch *#R$80AC.
  $A3BA,$02,b$01 Keep only bits 3-7.
  $A3BC,$02 Add the new INK, and write it back.
  $A3BE,$01 Return.

c $A3BF Control Code: PAPER
@ $A3BF label=ControlCode_Paper
D $A3BF Sets the PAPER and leaves everything else alone, for control code #N$02.
R $A3BF C PAPER colour
  $A3BF,$08 Point #REGhl at #R$80AC, and move the colour to the PAPER bits.
  $A3C7,$01 Fetch the current colour.
  $A3C8,$02,b$01 Keep only bits 0-2 and 6-7.
  $A3CA,$02 Add the new PAPER, and write it back.
  $A3CC,$01 Return.

c $A3CD Control Code: Column
@ $A3CD label=ControlCode_Column
D $A3CD Moves to a column on the same row, for control code #N$03.
R $A3CD C Column
  $A3CD,$04 Fetch the low byte of *#R$80AA.
  $A3D1,$02,b$01 Keep only bits 5-7, for the row.
  $A3D3,$02 Add the new column, and write it back.
  $A3D5,$01 Return.

c $A3D6 Control Code: Row
@ $A3D6 label=ControlCode_Row
D $A3D6 Moves to a row in the same column, for control code #N$04.
R $A3D6 C Row
  $A3D6,$08 Fetch the print position from *#R$80AA, and rotate the row to the
. right bits.
M $A3DE,$05 Work out the high byte of the address.
  $A3DE,$02,b$01 Keep only bits 0-1.
  $A3E0,$02,b$01 Set bits 3-4 and 6, for the attribute buffer.
  $A3E2,$01 Write the high byte.
M $A3E3,$06 Combine the new row with the old column.
  $A3E3,$02 Fetch the rotated row.
  $A3E5,$02,b$01 Keep only bits 5-7.
  $A3E7,$02 Add the old column.
  $A3E9,$03 Write the new position to *#R$80AA.
  $A3EC,$01 Return.

c $A3ED Control Code: Move Across
@ $A3ED label=ControlCode_MoveAcross
D $A3ED Moves along the row, for control code #N$05. High values go to the left.
R $A3ED C Number of columns
  $A3ED,$06 Add the number of columns to *#R$80AA.
  $A3F3,$01 Return.

c $A3F4 Control Code: Move Down
@ $A3F4 label=ControlCode_MoveDown
D $A3F4 Moves down the screen, for control code #N$06.
R $A3F4 C Number of rows
  $A3F4,$07 Work out the current row from *#R$80AA.
  $A3FB,$02,b$01 Keep only bits 0-4.
  $A3FD,$02 Add the number of rows.
  $A3FF,$02 Jump to #R$A3D6.

c $A401 Print Text
@ $A401 label=Print_Text
D $A401 Prints text until it reaches an #N$FF terminator.
R $A401 HL Pointer to the text
  $A401,$02 Stash the character and the text pointer on the stack.
N $A403 Each byte could be a character, a control code or a value for one.
@ $A403 label=Print_Text_Loop
M $A403,$09 Jump to #R$A414 if a control code is waiting for its value, as the
. next byte is that value whatever it is.
  $A403,$05
  $A408,$02
  $A40A,$02
  $A40C,$04 Jump to #R$A420 if this is the terminator.
  $A410,$04 Jump to #R$A419 if this is the code for printing another message.
N $A414 This is a normal character, a control code or the value for one.
@ $A414 label=Print_Text_Character
  $A414,$03 Call #R$A321.
  $A417,$02 Jump to #R$A403.
N $A419 Messages can include other messages, so the next byte is a message
. number.
@ $A419 label=Print_Text_Message
  $A419,$02 Fetch the message number, and move past it.
  $A41B,$03 Call #R$A423.
  $A41E,$02 Jump to #R$A403.
N $A420 All of the text has been printed.
@ $A420 label=Print_Text_Finish
  $A420,$02 Restore the text pointer and character from the stack.
  $A422,$01 Return.

c $A423 Print Message
@ $A423 label=Print_Message
D $A423 Prints one of the messages from #R$82EE.
R $A423 A Message number
  $A423,$04 Stash #REGaf, #REGhl, #REGde and #REGbc on the stack.
N $A427 The messages are different lengths, so find the right one by counting
. the terminators before it.
  $A427,$03 Point #REGhl at the terminator before the first message.
  $A42A,$02 Set a counter for the number of terminators to find.
  $A42C,$03 Search for #N($FF), with a length which is too long to run out.
N $A42F Every terminator is the end of another message.
@ $A42F label=Print_Message_Loop
  $A42F,$02 Move past the next terminator.
  $A431,$03 Decrease the counter and loop back to #R$A42F until it's zero.
  $A434,$03 Call #R$A401.
  $A437,$04 Restore #REGbc, #REGde, #REGhl and #REGaf from the stack.
  $A43B,$01 Return.

c $A43C Print Score
@ $A43C label=Print_Score
D $A43C Prints a score with something else in place of the leading zeros.
R $A43C HL Pointer to the score
R $A43C A' Colour for the digits
R $A43C C Character to print in place of leading zeros
  $A43C,$02 Use spaces in place of leading zeros.
N $A43E The main entry point, for when #REGc is already set.
@ $A43E label=Print_Score_WithPadding
  $A43E,$0A Copy the score to #R$7FFC, keeping #REGbc.
  $A448,$04 Stash the score pointer on the stack, and point #REGhl at #R$7FFC.
  $A44C,$02 Set the character code for "0" in #REGd.
  $A44E,$02 Set a counter for all but the last digit, as that's always printed.
N $A450 Each byte holds two digits, which are rotated out one at a time. #N$0F
. goes in at the other end to show when both have been used.
  $A450,$02 Load the marker into #REGa.
N $A452 Zeros at the start of the score aren't printed as digits.
@ $A452 label=Print_Score_LeadingLoop
  $A452,$02 Rotate the next digit into #REGa.
  $A454,$04 Jump to #R$A45B if this isn't the marker.
  $A458,$03 Move to the next byte, and rotate its first digit into #REGa.
N $A45B The next digit is ready.
@ $A45B label=Print_Score_TestZero
  $A45B,$01 Keep a copy of the digit in #REGe.
  $A45C,$03 Jump to #R$A467 if the digit is zero.
N $A45F This is the first digit which isn't zero, so all of the rest are
. printed.
  $A45F,$01 Add the last digit back to the counter.
  $A460,$05 Write the colour for the digits to *#R$80AC.
  $A465,$02 Jump to #R$A47E.
N $A467 This is a leading zero.
@ $A467 label=Print_Score_Padding
  $A467,$04 Call #R$A321 with the padding character.
  $A46B,$01 Restore the digit, ready for the next rotation.
  $A46C,$02 Decrease the counter and loop back to #R$A452 until only the last
. digit is left.
  $A46E,$01 Set the counter for the last digit.
  $A46F,$05 Write the colour for the digits to *#R$80AC.
N $A474 The leading zeros are finished, so print the rest of the digits.
@ $A474 label=Print_Score_DigitLoop
  $A474,$02 Rotate the next digit into #REGa.
  $A476,$04 Jump to #R$A47D if this isn't the marker.
  $A47A,$03 Move to the next byte, and rotate its first digit into #REGa.
N $A47D The next digit is ready.
@ $A47D label=Print_Score_StashDigit
  $A47D,$01 Keep a copy of the digit in #REGe.
N $A47E Zeros are printed like any other digit from here.
@ $A47E label=Print_Score_Digit
  $A47E,$04 Convert the digit to a character, and call #R$A321.
  $A482,$01 Restore the digit, ready for the next rotation.
  $A483,$02 Decrease the counter and loop back to #R$A474 until all of the
. digits are printed.
  $A485,$02 Rotate the last byte of the buffer once more.
  $A487,$01 Restore the score pointer from the stack.
  $A488,$01 Return.

c $A489 Add Points
@ $A489 label=Add_Points
D $A489 Adds some points to the current player's score.
R $A489 A Award number from #R$8231
  $A489,$09 Point #REGhl at the last byte of the points in #R$8231.
  $A492,$0C Point #REGde at the last byte of the current player's score.
N $A49E The right player has been found, so add the points from the last pair
. of digits to the first.
@ $A49E label=Add_Points_Start
  $A49E,$02 Set a counter for #N$04 bytes.
N $A4A0 Anything carried over from one pair of digits goes into the next.
@ $A4A0 label=Add_Points_Loop
  $A4A0,$08 Add the pair of digits, and loop back to #R$A4A0 until the whole
. score is done.
  $A4A8,$05 Set bit 1 of *#R$81C5, to show the new score.
  $A4AD,$01 Return.

c $A4AE Print Player Score
@ $A4AE label=Print_PlayerScore
D $A4AE Prints a player's score at the top of the screen, brighter if it's
. their turn.
R $A4AE A Player number
  $A4AE,$02 Stash the player number on the stack, and keep a copy in #REGc.
  $A4B0,$06 Point #REGhl at #R$7F9C and #REGde at #N$5802 (attribute buffer).
  $A4B6,$03 Jump to #R$A4BF if this is player 1.
  $A4B9,$06 Point #REGhl at #R$7FCC and #REGde at #N$5816 (attribute buffer).
N $A4BF The score is brighter for the player whose turn it is.
@ $A4BF label=Print_PlayerScore_SetColour
  $A4BF,$04 Compare the player number with *#R$7F98.
  $A4C3,$04 Use #COLOUR$47 and jump to #R$A4C9 if it's this player's turn.
  $A4C7,$02 Use #COLOUR$05 for the other player.
N $A4C9 The colour for the digits is passed in the shadow register.
@ $A4C9 label=Print_PlayerScore_Print
  $A4C9,$01 Switch to the shadow #REGaf register, which passes on the colour.
  $A4CA,$05 Write #COLOUR$01 to *#R$80AC.
  $A4CF,$02 Use spaces in place of leading zeros.
  $A4D1,$04 Write the print position to *#R$80AA.
  $A4D5,$03 Call #R$A43E.
  $A4D8,$01 Restore the player number from the stack.
  $A4D9,$01 Return.

c $A4DA Compare Scores
@ $A4DA label=Compare_Scores
D $A4DA Checks if one score is higher than another.
R $A4DA DE Pointer to the first score
R $A4DA HL Pointer to the second score
R $A4DA O:F Carry flag set if the first score is higher
  $A4DA,$03 Stash #REGhl, #REGde and #REGbc on the stack.
  $A4DD,$02 Set a counter for #N$04 bytes.
N $A4DF The first bytes are worth the most, so the first difference settles it.
@ $A4DF label=Compare_Scores_Loop
  $A4DF,$04 Jump to #R$A4E5 if these two bytes are the same.
  $A4E3,$02 Jump to #R$A4EA.
N $A4E5 They're the same so far.
@ $A4E5 label=Compare_Scores_Next
  $A4E5,$04 Move to the next byte, and loop back to #R$A4DF until they've all
. been compared.
  $A4E9,$01 Make sure that two scores which are the same don't count as higher.
N $A4EA The carry flag is set at this point if the first score is lower, or if
. they're the same.
@ $A4EA label=Compare_Scores_Finish
  $A4EA,$01 Reverse the carry flag, as it was set for a lower score.
  $A4EB,$03 Restore #REGbc, #REGde and #REGhl from the stack.
  $A4EE,$01 Return.

c $A4EF Update Lives Display
@ $A4EF label=Update_LivesDisplay
D $A4EF Lights up one icon on the status panel for each life left, up to a
. maximum of six.
  $A4EF,$01 Stash #REGaf on the stack.
  $A4F0,$03 Point #REGhl at the first icon, at #N$5AD8 (attribute buffer).
  $A4F3,$03 Point #REGde at #R$81C0.
  $A4F6,$07 Fetch the current player's lives.
  $A4FD,$02 Set a counter for #N$06 icons.
  $A4FF,$02 Start with #COLOUR$42.
N $A501 The icons are always there, but they can only be seen when they're lit.
@ $A501 label=Update_LivesDisplay_Loop
  $A501,$04 Decrease the lives, and jump to #R$A507 if this one should be lit.
  $A505,$02 Use #COLOUR$00 for this icon and all of the ones after it.
N $A507 The icon is either lit or hidden.
@ $A507 label=Update_LivesDisplay_SetIcon
  $A507,$01 Write the colour to the icon.
  $A508,$06 Add the next offset to the position, keeping the number of lives.
  $A50E,$02 Decrease the counter and loop back to #R$A501 until all of the icons
. are done.
  $A510,$01 Restore #REGaf from the stack.
  $A511,$01 Return.

c $A512 Interrupt: Colour Text
@ $A512 label=Interrupt_ColourText
D $A512 Gives every line of the picture its own colour, by changing the
. attribute buffer just ahead of the television picture. Only the middle #N$14
. columns are changed.
  $A512,$04 Stash #REGaf, #REGhl, #REGde and #REGbc on the stack.
  $A516,$02 Switch to the shadow registers.
  $A518,$04 Stash those on the stack too.
  $A51C,$04 Store the stack pointer in the instruction which restores it at
. #R$A575.
  $A520,$04 Point #REGde at the colours, from *#R$80AE.
  $A524,$04 Set a counter from *#R$80B0.
  $A528,$02 Switch the registers back.
  $A52A,$06 Point #REGhl' one row above the end of the columns, and set the size
. of a row.
  $A530,$02 Load a bit which comes round once in every eight lines.
  $A532,$02 Switch to the shadow registers.
  $A534,$03 Set the border colour to #INK$00.
N $A537 Wait for the television picture to reach the top of the screen.
  $A537,$02 Set a counter for the delay.
N $A539 The television picture starts with the border, so there isn't anything
. to colour yet.
@ $A539 label=Interrupt_ColourText_Delay
  $A539,$02 Set a short delay.
N $A53B This does nothing except use up time.
@ $A53B label=Interrupt_ColourText_DelayLoop
  $A53B,$02 Decrease the delay and loop back to #R$A53B until it's zero.
  $A53D,$02,b$01 Keep every bit, which only uses up some time.
  $A53F,$05 Loop back to #R$A539 until the whole delay has finished.
  $A544,$02 Set one more short delay.
N $A546 This does nothing except use up time.
@ $A546 label=Interrupt_ColourText_LastDelayLoop
  $A546,$02 Decrease the delay and loop back to #R$A546 until it's zero.
  $A548,$04 Set the border colour to #INK$00.
N $A54C Every line has to take exactly as long as the television does to draw
. one.
@ $A54C label=Interrupt_ColourText_LineLoop
  $A54C,$02 Fetch the next colour.
  $A54E,$02 Copy it into #REGc'.
  $A550,$05 Jump to #R$A559 unless this is the first line of a row.
  $A555,$04 Move to the next row of the attribute buffer and jump to #R$A55C.
N $A559 This is the same row as the last line.
@ $A559 label=Interrupt_ColourText_SameRow
  $A559,$03 Use up the time that it takes to move to the next row.
N $A55C The stack is the only way to write this many colours before the line
. has been drawn.
@ $A55C label=Interrupt_ColourText_WriteLine
  $A55C,$02 Copy the colour into #REGb' as well, and point the stack pointer at
. the end of the columns.
  $A55E,$0A Write the colour to all #N$14 columns.
  $A568,$03 Use up a little more time.
  $A56B,$06 Decrease the counter and loop back to #R$A54C until all of the lines
. are done.
  $A571,$04 Set the border colour to #INK$00.
N $A575 The bottom of the text has been reached.
@ $A575 label=Interrupt_ColourText_Finish
  $A575,$03 Restore the stack pointer. The value is written here near the start
. of the routine.
  $A578,$09 Take #N$01 from *#R$80B9, unless it's already zero.
N $A581 The timer has been updated, unless it had already run out.
@ $A581 label=Interrupt_ColourText_Restore
  $A581,$04 Restore the shadow registers from the stack.
  $A585,$06 Restore the other registers from the stack.
  $A58B,$01 Enable interrupts.
  $A58C,$01 Return.

c $A58D Start Colouring Text
@ $A58D label=Start_ColouringText
D $A58D Switches to the interrupt routine which colours the text.
  $A58D,$06 Point the interrupts at #R$A512.
  $A593,$01 Enable interrupts.
  $A594,$01 Return.

c $A595 Finish Colouring Text
@ $A595 label=Finish_ColouringText
D $A595 Keeps the screen up until *#R$80B9 runs out, then hides the text and
. goes back to the normal interrupts.
  $A595,$01 Wait for the next frame.
  $A596,$06 Jump back to #R$A595 until *#R$80B9 is zero.
  $A59C,$03 Call #R$A5A7.
  $A59F,$01 Wait for the next frame.
  $A5A0,$06 Point the interrupts back at #R$A9E4.
  $A5A6,$01 Return.

c $A5A7 Clear Text Colours
@ $A5A7 label=Clear_TextColours
D $A5A7 Makes the colour of every line #COLOUR($00), which hides the text.
  $A5A7,$04 Point #REGhl at #R$FC00, and load #COLOUR($00).
N $A5AB Text can't be seen when its INK is the same as its PAPER.
@ $A5AB label=Clear_TextColours_Loop
  $A5AB,$04 Write the colour, and loop back to #R$A5AB until the whole page is
. done.
  $A5AF,$01 Return.

c $A5B0 Make Text Colours
@ $A5B0 label=Make_TextColours
D $A5B0 Fills in the colours for some lines, by repeating a pattern.
R $A5B0 B Number of lines
R $A5B0 DE Pointer to the colours to fill in
R $A5B0 O:DE Pointer to the colour after the last one
  $A5B0,$03 Use the pattern from *#R$80B1.
N $A5B3 This entry point is for when #REGhl already points to the pattern.
@ $A5B3 label=Make_TextColours_FromPattern
  $A5B3,$01 Stash the start of the pattern on the stack.
N $A5B4 Patterns repeat for as long as they're needed.
@ $A5B4 label=Make_TextColours_Restart
  $A5B4,$02 Go back to the start of the pattern.
N $A5B6 Each entry is either a colour, or a number of lines followed by a
. colour.
@ $A5B6 label=Make_TextColours_Next
  $A5B6,$06 Jump back to #R$A5B4 if this is the end of the pattern.
  $A5BC,$06 Jump to #R$A5C8 if this is a colour, which is used for one line.
  $A5C2,$02,b$01 Keep only bits 0-6, for the number of lines.
  $A5C4,$04 Set the number of lines, and fetch the colour.
N $A5C8 One colour can be used for several lines.
@ $A5C8 label=Make_TextColours_LineLoop
  $A5C8,$03 Jump back to #R$A5B6 if there aren't any more lines of this colour.
  $A5CB,$04 Write the colour, and loop back to #R$A5C8 until everything is
. filled in.
  $A5CF,$01 Restore the start of the pattern from the stack.
  $A5D0,$01 Return.

c $A5D1 Define Keys
@ $A5D1 label=Define_Keys
D $A5D1 Lets the player choose their own keys.
  $A5D1,$03 Call #R$A685.
  $A5D4,$0B Set the pattern in *#R$80B1, and point #REGde' at the colours for
. the first key.
  $A5DF,$05 Call #R$A423 with message #N$0D ("KEYBOARD DEFINITION").
  $A5E4,$02 Set a counter for #N$05 keys.
  $A5E6,$04 Keep the message number in #REGe, and point #REGhl at #R$8188.
N $A5EA Show the current key for each control, then replace it with the new
. one.
@ $A5EA label=Define_Keys_Loop
  $A5EA,$06 Call #R$A423 with the name of the next control, keeping the counter
. on the stack.
  $A5F0,$03 Fetch the port and bit of the current key.
  $A5F3,$03 Call #R$A623.
  $A5F6,$03 Call #R$A65B.
  $A5F9,$03 Call #R$A623.
  $A5FC,$05 Call #R$A6AE to wait for #N$0A frames.
  $A601,$03 Store the bit and port of the new key.
  $A604,$04 Stash the colours pointer on the stack, and set a counter for #N$08
. lines.
  $A608,$03 Call #R$A5B0 to show that this one is done.
  $A60B,$07 Restore the colours pointer from the stack, and move it down three
. rows.
  $A612,$02 Move to the next key.
  $A614,$03 Restore the counter from the stack, and loop back to #R$A5EA until
. all of the keys are defined.
  $A617,$05 Call #R$A6AE to wait for #N$64 frames.
  $A61C,$03 Call #R$A595.
  $A61F,$03 Call #R$858B.
  $A622,$01 Return.

c $A623 Print Key Name
@ $A623 label=Print_KeyName
D $A623 Prints the name of a key, without moving the print position.
R $A623 B Bit for the key
R $A623 C Port for the key
  $A623,$03 Stash #REGaf, #REGhl and #REGbc on the stack.
  $A626,$02 Start before the first keyboard row.
N $A628 The port shows which keyboard row the key is in.
@ $A628 label=Print_KeyName_RowLoop
  $A628,$06 Move to the next row, and loop back to #R$A628 until it's the right
. one.
  $A62E,$01 Start before the first key in the row.
N $A62F The bit shows which key in the row it is.
@ $A62F label=Print_KeyName_KeyLoop
  $A62F,$05 Move to the next key, and loop back to #R$A62F until it's the right
. one.
  $A634,$08 Look up the key in #R$8198.
  $A63C,$04 Keep the print position from *#R$80AA.
  $A640,$04 Jump to #R$A64B if this is a single character.
  $A644,$05 Call #R$A423 with the message for this key.
  $A649,$02 Jump to #R$A64E.
N $A64B This key only needs one character.
@ $A64B label=Print_KeyName_Character
  $A64B,$03 Call #R$A321.
N $A64E The name has been printed.
@ $A64E label=Print_KeyName_Finish
  $A64E,$05 Call #R$A321 with a space, in case the last key had a longer name.
  $A653,$04 Write the old print position to *#R$80AA.
  $A657,$03 Restore #REGbc, #REGhl and #REGaf from the stack.
  $A65A,$01 Return.

c $A65B Get Key
@ $A65B label=Get_Key
D $A65B Waits for the player to press a single key, then let go of it.
R $A65B O:B Bit for the key
R $A65B O:C Port for the key
  $A65B,$03 Stash #REGaf, #REGhl and #REGde on the stack.
N $A65E Keep checking the whole keyboard until the player presses something.
@ $A65E label=Get_Key_Start
  $A65E,$05 Point #REGhl at #R$8192, and set a counter for #N$06 keyboard rows.
N $A663 Each keyboard row has its own port, and five keys.
@ $A663 label=Get_Key_RowLoop
  $A663,$04 Read the row, and flip the bits so that they're set for keys which
. are being pressed.
  $A667,$02,b$01 Keep only bits 0-4.
  $A669,$03 Jump to #R$A672 if nothing is being pressed, or keep a copy.
N $A66C Move the keys out one at a time, to see if there's only one.
@ $A66C label=Get_Key_BitLoop
  $A66C,$04 Loop back to #R$A66C until the first key has been moved out.
  $A670,$02 Jump to #R$A677 if it was the only one.
N $A672 Nothing was pressed in this row, or more than one key was.
@ $A672 label=Get_Key_NextRow
  $A672,$03 Move to the next row, and loop back to #R$A663 until they've all
. been read.
  $A675,$02 Jump to #R$A65E.
N $A677 The player has pressed a key.
@ $A677 label=Get_Key_Found
  $A677,$02 Set the bit and the port to return.
N $A679 Without this, the same key would be used for the next control as well.
@ $A679 label=Get_Key_WaitForRelease
  $A679,$04 Read the whole keyboard, and flip the bits.
  $A67D,$02,b$01 Keep only bits 0-4.
  $A67F,$02 Jump back to #R$A679 until nothing is being pressed.
  $A681,$03 Restore #REGde, #REGhl and #REGaf from the stack.
  $A684,$01 Return.

c $A685 Prepare Text Screen
@ $A685 label=Prepare_TextScreen
D $A685 Clears the screen, and sets up the colours for a screen of text.
  $A685,$03 Call #R$858B.
  $A688,$03 Call #R$A5A7.
  $A68B,$07 Point *#R$80AE at #R$FC00(#N$FC20).
  $A692,$08 Call #R$A5B3 with the pattern at #R$82A7, for the first #N$30 lines.
  $A69A,$0B Call #R$A5B3 with the pattern at #R$82CE, for the next #N$78 lines.
  $A6A5,$05 Write #N$A8 to *#R$80B0.
  $A6AA,$03 Call #R$A58D.
  $A6AD,$01 Return.

c $A6AE Wait Frames
@ $A6AE label=Wait_Frames
D $A6AE Waits for a number of frames.
R $A6AE A Number of frames
  $A6AE,$02 Stash #REGbc on the stack, and set the counter.
  $A6B0,$01 Enable interrupts.
N $A6B1 There are fifty frames in every second.
@ $A6B1 label=Wait_Frames_Loop
  $A6B1,$03 Wait for the next frame, then loop back to #R$A6B1 until the counter
. is zero.
  $A6B4,$01 Restore #REGbc from the stack.
  $A6B5,$01 Return.

c $A6B6 Read Controls
@ $A6B6 label=Read_Controls
D $A6B6 Reads the keys which the player defined, along with either a Kempston
. joystick or one of the two other sets of keys.
  $A6B6,$04 Stash #REGaf, #REGhl, #REGde and #REGbc on the stack.
  $A6BA,$02 Start with nothing being pressed.
  $A6BC,$05 Point #REGhl at #R$8188, and set a counter for #N$05 keys.
N $A6C1 Each control has a port and a bit, for the key which the player chose.
@ $A6C1 label=Read_Controls_KeyLoop
  $A6C1,$05 Read the key, using its port and bit.
  $A6C6,$04 Add it to the controls.
  $A6CA,$03 Move to the next key, and loop back to #R$A6C1 until they're all
. done.
  $A6CD,$07 Jump to #R$A6DC if *#R$8187 shows that the player isn't using a
. joystick.
  $A6D4,$02 Read from the Kempston joystick port.
  $A6D6,$02,b$01 Keep only the joystick directions and fire.
  $A6D8,$04 Keep using the joystick and jump to #R$A723.
N $A6DC The number keys always work as well, as either the cursor keys ("5" to
. "8") or as "6" to "9".
@ $A6DC label=Read_Controls_NumberKeys
  $A6DC,$04 Read from the keyboard;
. #TABLE(default,centre,centre,centre,centre,centre,centre)
. { =h,r2 Port Number | =h,c5 Bit }
. { =h 0 | =h 1 | =h 2 | =h 3 | =h 4 }
. { #N$EF | 0 | 9 | 8 | 7 | 6 }
. TABLE#
  $A6E0,$01 Flip the bits, so that they're set for keys which are being pressed.
  $A6E1,$02,b$01 Keep only bits 0-4.
  $A6E3,$01 Store the keys in #REGe.
  $A6E4,$04 Read from the keyboard;
. #TABLE(default,centre,centre,centre,centre,centre,centre)
. { =h,r2 Port Number | =h,c5 Bit }
. { =h 0 | =h 1 | =h 2 | =h 3 | =h 4 }
. { #N$F7 | 1 | 2 | 3 | 4 | 5 }
. TABLE#
N $A6E8 Only one set has "9" and only the other has "5", so those keys choose
. between them.
  $A6E8,$04 Jump to #R$A710 if "9" is being pressed.
  $A6EC,$04 Jump to #R$A710 if the "6" to "9" keys are already being used.
N $A6F0 Use "5" for left, "6" for down, "7" for up, "8" for right and "0" for
. fire.
@ $A6F0 label=Read_Controls_CursorKeys
  $A6F0,$02 Remember to use these keys, in *#R$8187.
  $A6F2,$06 Set bit 1 (left) if "5" is being pressed.
N $A6F8 Each key sets the same bit that the joystick would.
@ $A6F8 label=Read_Controls_CursorKeys_Fire
  $A6F8,$06 Set bit 4 (fire) if "0" is being pressed.
N $A6FE "9" is skipped, as it isn't one of the cursor keys.
@ $A6FE label=Read_Controls_CursorKeys_Right
  $A6FE,$05 Set bit 0 (right) if "8" is being pressed.
N $A703 This is the third of the cursor keys.
@ $A703 label=Read_Controls_CursorKeys_Up
  $A703,$05 Set bit 3 (up) if "7" is being pressed.
N $A708 This is the last of the cursor keys.
@ $A708 label=Read_Controls_CursorKeys_Down
  $A708,$05 Set bit 2 (down) if "6" is being pressed.
N $A70D All of the cursor keys have been read.
@ $A70D label=Read_Controls_CursorKeys_Finish
  $A70D,$03 Fetch the result and jump to #R$A723.
N $A710 Use "6" for left, "7" for right, "8" for down, "9" for up and "0" for
. fire.
@ $A710 label=Read_Controls_OtherKeys
  $A710,$04 Jump to #R$A6F0 if "5" is being pressed.
  $A714,$02 Remember to use these keys, in *#R$8187.
  $A716,$0C Move fire, up and down to bits 4, 3 and 2.
  $A722,$01 Add left and right, which are already in the right place.
N $A723 The joystick and all of the keys use the same bits by this point.
@ $A723 label=Read_Controls_Combine
  $A723,$02 Add the keys which the player defined.
  $A725,$05 Fetch *#R$8184, and keep a copy.
  $A72A,$05 Add one to it, and jump to #R$A730 if fire is being pressed.
  $A72F,$01 Clear the timer.
N $A730 The timer is either longer than before, or back to zero.
@ $A730 label=Read_Controls_StoreFire
  $A730,$01 Write the new timer.
  $A731,$03 Remove fire from the controls, and keep the new timer.
  $A734,$0B Compare whether fire is being pressed now with whether it was the
. last time.
  $A73F,$04 Write the directions to *#R$8186.
  $A743,$04 Restore #REGbc, #REGde, #REGhl and #REGaf from the stack.
  $A747,$01 Return.

c $A748 Test Fire
@ $A748 label=Test_Fire
D $A748 Checks if fire is being pressed on the joystick or the keyboard, and
. remembers if it was the joystick.
R $A748 O:F Carry flag set if fire is being pressed
  $A748,$01 Stash #REGhl on the stack.
  $A749,$05 Set bit 0 of *#R$8187, for the joystick.
  $A74E,$02 Read from the Kempston joystick port.
  $A750,$02,b$01 Keep only the joystick directions and fire.
  $A752,$04 Jump to #R$A76C if only fire is being pressed.
N $A756 It isn't the joystick, so try the key which the player chose.
  $A756,$02 Reset bit 0 of *#R$8187, for the keyboard.
  $A758,$08 Read the fire key from #R$8188, using its port and bit.
  $A760,$02 Jump to #R$A76C if the key is being pressed.
N $A762 "0" always works as fire as well.
  $A762,$04 Read from the keyboard;
. #TABLE(default,centre,centre,centre,centre,centre,centre)
. { =h,r2 Port Number | =h,c5 Bit }
. { =h 0 | =h 1 | =h 2 | =h 3 | =h 4 }
. { #N$EF | 0 | 9 | 8 | 7 | 6 }
. TABLE#
  $A766,$03 Jump to #R$A76C if "0" is being pressed.
  $A769,$01 Clear the carry flag, as nothing is being pressed.
  $A76A,$01 Restore #REGhl from the stack.
  $A76B,$01 Return.
N $A76C Fire is being pressed.
@ $A76C label=Test_Fire_Pressed
  $A76C,$01 Set the carry flag.
  $A76D,$01 Restore #REGhl from the stack.
  $A76E,$01 Return.

c $A76F Handler: Title Screen Keys
@ $A76F label=Handler_TitleScreenKeys
D $A76F Lets the player choose the number of players, or define the keys.
  $A76F,$04 Stash #REGaf, #REGhl, #REGde and #REGbc on the stack.
  $A773,$04 Read from the keyboard;
. #TABLE(default,centre,centre,centre,centre,centre,centre)
. { =h,r2 Port Number | =h,c5 Bit }
. { =h 0 | =h 1 | =h 2 | =h 3 | =h 4 }
. { #N$F7 | 1 | 2 | 3 | 4 | 5 }
. TABLE#
  $A777,$04 Call #R$A788 if "1" is being pressed.
  $A77B,$04 Call #R$A78D if "2" is being pressed.
  $A77F,$04 Call #R$A5D1 if "3" is being pressed.
  $A783,$04 Restore #REGbc, #REGde, #REGhl and #REGaf from the stack.
  $A787,$01 Return.

c $A788 Choose One Player
@ $A788 label=Choose_OnePlayer
D $A788 Sets up a one player game, from the title screen.
  $A788,$05 Stash #REGaf on the stack, and jump to #R$A790 with one player.

c $A78D Choose Two Players
@ $A78D label=Choose_TwoPlayers
D $A78D Sets up a two player game, from the title screen. The choice is shown
. with some moving colours.
  $A78D,$03 Stash #REGaf on the stack, and use two players.
N $A790 The rest is the same for one or two players.
@ $A790 label=Set_NumberOfPlayers
  $A790,$03 Write the number of players to *#R$7F9B.
  $A793,$03 Call #R$858B.
  $A796,$03 Call #R$A5A7.
  $A799,$0A Point #REGhl at the pattern at #R$82A7, and *#R$80AE at
. #R$FC00(#N$FC20).
  $A7A3,$05 Call #R$A5B3 for the first #N$30 lines.
  $A7A8,$0B Call #R$A5B3 with the pattern at #R$82D7, for the next #N$40 lines.
  $A7B3,$05 Write #N$70 to *#R$80B0.
  $A7B8,$03 Call #R$A58D.
  $A7BB,$06 Point *#R$80B1 at #R$82E0.
  $A7C1,$09 Point #REGde at the lines for "1 PLAYER", and jump to #R$A7CD if
. there's one player.
  $A7CA,$03 Point #REGde at the lines for "2 PLAYERS" instead.
N $A7CD The colours will move behind the choice which the player made.
@ $A7CD label=Set_NumberOfPlayers_Print
  $A7CD,$05 Call #R$A423 with message #N$13 ("SELECTIONS").
  $A7D2,$02 Set a counter to repeat the movement #N$08 times.
N $A7D4 The pattern is back where it started after #N$10 lines, so the movement
. can be repeated without a jump.
@ $A7D4 label=Set_NumberOfPlayers_RepeatLoop
  $A7D4,$04 Stash the counter and the colours pointer on the stack, and set a
. counter for #N$10 lines of movement.
N $A7D8 The colours are filled in again each time, one line further up.
@ $A7D8 label=Set_NumberOfPlayers_MoveLoop
  $A7D8,$02 Wait for two frames.
  $A7DA,$02 Stash the counter and the colours pointer on the stack.
  $A7DC,$05 Call #R$A5B0 for #N$10 lines.
  $A7E1,$05 Call #R$A5B0 for another #N$10 lines.
  $A7E6,$05 Restore them from the stack, move up a line and loop back to #R$A7D8
. until the movement is finished.
  $A7EB,$04 Restore the colours pointer and the counter from the stack, and loop
. back to #R$A7D4 until it's been repeated enough times.
  $A7EF,$03 Call #R$A595.
  $A7F2,$03 Call #R$858B.
  $A7F5,$01 Restore #REGaf from the stack.
  $A7F6,$01 Return.

c $A7F7 Enter High Score
@ $A7F7 label=Enter_HighScore
D $A7F7 Checks if the current player has one of the five best scores, and lets
. them enter their initials if they do.
  $A7F7,$03 Call #R$A685.
  $A7FA,$05 Call #R$A423 with message #N$19 ("ROLE OF HONOUR").
  $A7FF,$08 Point #REGde at the current player's score.
  $A807,$05 Point #REGhl at the best score in #R$8261(#N$826B), and set a
. counter for #N$05 scores.
N $A80C The scores are in order, so the first one which is lower is the player's
. place.
@ $A80C label=Enter_HighScore_FindLoop
  $A80C,$05 Call #R$A4DA, and jump to #R$A82C if the player's score is higher.
  $A811,$08 Move to the next score, and loop back to #R$A80C until they've all
. been compared.
N $A819 The score isn't good enough.
  $A819,$05 Call #R$A423 with message #N$1A ("UNRANKED").
  $A81E,$02 Set a counter for #N$96 frames.
N $A820 Leave the message on the screen for a while, unless the player wants to
. move on.
@ $A820 label=Enter_HighScore_UnrankedLoop
  $A820,$01 Wait for the next frame.
  $A821,$06 Call #R$A748, and jump to #R$A8B7 if fire is being pressed.
  $A827,$02 Decrease the counter and loop back to #R$A820 until it's zero.
  $A829,$03 Jump to #R$A8B7.
N $A82C The player is in the table.
@ $A82C label=Enter_HighScore_Ranked
  $A82C,$02 Stash the pointers to the entry and the player's score on the stack.
  $A82E,$05 Call #R$A423 with message #N$1B ("ENTER YOUR INITIALS").
N $A833 Move all of the lower scores down a place, starting with the last. The
. first one would go off the end of the table, so it's copied to the ROM where
. it does nothing.
  $A833,$06 Point #REGde at the start of the ROM, and #REGhl at the last entry
. in #R$8261(#N$829D).
N $A839 This works upwards, so that each entry is copied before it's replaced.
@ $A839 label=Enter_HighScore_MoveLoop
  $A839,$09 Copy the initials and score to the entry below, and make this the
. next one to copy to.
  $A842,$06 Move to the entry above, and loop back to #R$A839 until the player's
. place is empty.
  $A848,$02 Restore the pointers from the stack.
  $A84A,$05 Copy the player's score into the table.
  $A84F,$04 Point #REGhl at the initials.
  $A853,$04 Set the print position to #N$59AD (attribute buffer).
  $A857,$02 Set a counter for three initials.
N $A859 Let the player choose three initials, each starting from "A".
@ $A859 label=Enter_HighScore_InitialLoop
  $A859,$01 Stash the counter on the stack.
  $A85A,$02 Start with "A".
  $A85C,$04 Set the time limit in #REGa'.
N $A860 The letter can be changed until the player presses fire or runs out of
. time.
@ $A860 label=Enter_HighScore_LetterLoop
  $A860,$08 Call #R$A321 to print the letter, always in the same place.
  $A868,$03 Call #R$A6B6.
  $A86B,$05 Call #R$A6AE to wait for #N$05 frames.
  $A870,$06 Jump to #R$A89F if *#R$8184 shows that fire is being pressed.
  $A876,$04 Take one from the time limit, and jump to #R$A89F if it's run out.
  $A87A,$04 Fetch the controls from *#R$8186.
  $A87E,$02,b$01 Keep only bits 0-1, for left and right.
  $A880,$02 Jump to #R$A886 if neither of them is being pressed.
  $A882,$04 Reset the time limit.
N $A886 The letters go round in a loop from "A" to "Z".
@ $A886 label=Enter_HighScore_ChangeLetter
  $A886,$02 Fetch the letter.
  $A888,$08 Move to the next letter for right, or the one before for left.
  $A890,$06 Go back to "A" and jump to #R$A89D if it's gone past "Z".
  $A896,$06 Go to "Z" and jump to #R$A89D if it's gone past "A".
  $A89C,$01 Otherwise, use the new letter.
N $A89D The new letter is shown the next time round.
@ $A89D label=Enter_HighScore_NextTurn
  $A89D,$02 Jump to #R$A860.
N $A89F The player has chosen this letter, or run out of time.
@ $A89F label=Enter_HighScore_Accept
  $A89F,$02 Store the letter in the table.
  $A8A1,$05 Call #R$A321 to print a full stop after it.
  $A8A6,$05 Call #R$A6AE to wait for #N$14 frames.
  $A8AB,$04 Move the print position along two columns.
  $A8AF,$03 Restore the counter from the stack, and loop back to #R$A859 until
. all of the initials are entered.
  $A8B2,$05 Call #R$A6AE to wait for #N$32 frames (one second).
N $A8B7 This is the end for every score, whether or not it was good enough.
@ $A8B7 label=Enter_HighScore_Finish
  $A8B7,$03 Call #R$A595.
  $A8BA,$03 Call #R$858B.
  $A8BD,$01 Return.

c $A8BE Draw Emblem
@ $A8BE label=Draw_Emblem
D $A8BE Draws one of the two spinning emblems on the status panel. Only the
. left-hand half is stored, as the right-hand half is a mirror image.
R $A8BE A Colour
R $A8BE BC Frame number
R $A8BE HL Attribute buffer address
  $A8BE,$0B Write the colour to all four character blocks, keeping the address
. on the stack.
  $A8C9,$0C Look up the frame in #R$A919, and point #REGde at its graphics.
  $A8D5,$01 Restore the attribute buffer address from the stack.
M $A8D6,$07 Change the address to one in the screen buffer.
  $A8D6,$01 Fetch the high byte.
  $A8D7,$02,b$01 Flip bits 4 and 6.
  $A8D9,$04 Multiply it by #N$08 and put it back.
  $A8DD,$04 Load the high byte of #R$FB00 into #REGh'.
  $A8E1,$02 Set a counter for the two rows.
  $A8E3,$05 Jump to #R$A901 unless this frame is drawn turned around, or start
. on the right if it is.
N $A8E8 Turn the emblem around, by reading the graphics backwards.
@ $A8E8 label=Draw_Emblem_TurnedRow
  $A8E8,$03 Stash the row counter on the stack, and set a counter for #N$08
. lines.
N $A8EB The stored half is for the left, so the table gives the other half.
@ $A8EB label=Draw_Emblem_TurnedLoop
  $A8EB,$07 Fetch the line, and its mirror image from #R$FB00.
  $A8F2,$03 Write the mirror image on the right and the line on the left.
  $A8F5,$04 Move to the next line, and loop back to #R$A8EB until the row is
. done.
  $A8F9,$04 Move to the next row.
  $A8FD,$03 Restore the row counter from the stack, and loop back to #R$A8E8
. until both are done.
  $A900,$01 Return.
N $A901 Draw the emblem normally.
@ $A901 label=Draw_Emblem_Row
  $A901,$03 Stash the row counter on the stack, and set a counter for #N$08
. lines.
N $A904 Only the left-hand half is stored, so the table gives the other half.
@ $A904 label=Draw_Emblem_Loop
  $A904,$03 Write the line on the left.
  $A907,$06 Write its mirror image from #R$FB00 on the right.
  $A90D,$04 Move to the next line, and loop back to #R$A904 until the row is
. done.
  $A911,$04 Move to the next row.
  $A915,$03 Restore the row counter from the stack, and loop back to #R$A901
. until both are done.
  $A918,$01 Return.

b $A919 Graphics: Emblem
@ $A919 label=Graphics_Emblem_Frames
D $A919 The spinning emblem on both sides of the status panel. It starts with
. where to find each of the #N$10 frames, where an odd number means it's turned
. around and read backwards.
  $A919,$10
N $A929 The left-hand half of each frame.
@ $A929 label=Graphics_Emblem
  $A929,$10 #UDGARRAY$01,$47,$04($A929-$A931-$08)(emblem-1)
  $A939,$10 #UDGARRAY$01,$47,$04($A939-$A941-$08)(emblem-2)
  $A949,$10 #UDGARRAY$01,$47,$04($A949-$A951-$08)(emblem-3)
  $A959,$10 #UDGARRAY$01,$47,$04($A959-$A961-$08)(emblem-4)
  $A969,$10 #UDGARRAY$01,$47,$04($A969-$A971-$08)(emblem-5)

c $A979 Draw Status Panel
@ $A979 label=Draw_StatusPanel
D $A979 Copies the status panel to the bottom of the screen.
  $A979,$0B Copy the pixels from #R$E748 to #N$5000 (screen buffer).
  $A984,$08 Copy the colours which follow them to #N$5A60 (attribute buffer).
  $A98C,$01 Return.

c $A98D Save Status Panel
@ $A98D label=Save_StatusPanel
D $A98D Copies the status panel from the screen back to where it came from.
. That memory is used for the enemy graphics during play, so this is the only
. copy left.
  $A98D,$0B Copy the pixels from #N$5000 (screen buffer) to #R$E748.
  $A998,$08 Copy the colours from #N$5A60 (attribute buffer) to follow them.
  $A9A0,$01 Return.

c $A9A1 Update Scroll Position
@ $A9A1 label=Update_ScrollPosition
D $A9A1 Moves the landscape two pixels to the left if it's scrolling.
N $A9A1 The level script can only start the scrolling at the end of a group of
. four interrupts, when a new column is due.
  $A9A1,$07 Jump to #R$A9B5 unless *#R$7F65 is #N$04.
  $A9A8,$07 Jump to #R$A9B5 unless *#R$81E3 is set.
  $A9AF,$01 Clear it, as it's about to be dealt with.
  $A9B0,$05 Set bit 5 of *#R$81DA, to start the scrolling.
N $A9B5 The landscape can't scroll while the ship is exploding.
@ $A9B5 label=Update_ScrollPosition_TestShip
  $A9B5,$06 Jump to #R$A9C1 if *#R$7F7B shows that the ship is in one piece.
  $A9BB,$05 Reset bit 5 of *#R$81DA, to stop the scrolling.
  $A9C0,$01 Return.
N $A9C1 If the scrolling has been stopped, it still has to finish the column
. it's on.
@ $A9C1 label=Update_ScrollPosition_TestScrolling
  $A9C1,$04 Clear *#R$7F6C.
  $A9C5,$07 Jump to #R$A9D2 if the landscape is scrolling.
  $A9CC,$06 Return if *#R$7F6A shows that the column is finished.
N $A9D2 The four positions are used in turn, two pixels apart.
@ $A9D2 label=Update_ScrollPosition_Move
M $A9D2,$0C Move *#R$7F6A to the next position.
  $A9D2,$04 Fetch *#R$7F6B.
  $A9D6,$02,b$01 Flip bits 3-4, for the next step.
  $A9D8,$06 Write it back, and use it to change *#R$7F6A.
  $A9DE,$05 Set *#R$7F6C, as the landscape has moved.
  $A9E3,$01 Return.

c $A9E4 Interrupt: Waiting
@ $A9E4 label=Interrupt_Waiting
D $A9E4 Used whenever the game isn't being played. All it does is record that
. an interrupt has happened.
  $A9E4,$01 Stash #REGhl on the stack.
  $A9E5,$05 Write #N$80 to *#R$7F96.
  $A9EA,$01 Restore #REGhl from the stack.
  $A9EB,$01 Enable interrupts.
  $A9EC,$01 Return.

c $A9ED Interrupt: Playing
@ $A9ED label=Interrupt_Playing
D $A9ED Runs the game. Everything has to be drawn on every interrupt, but the
. slower work is shared out between groups of four. #R$7F65 keeps track of which
. one this is.
. #TABLE(default,centre,left)
. { =h Interrupt | =h Work }
. { First | Scroll the landscape, and mark the enemy positions }
. { Second | Test for collisions, run the level script and draw some landscape }
. { Third | Test for collisions, mark enemy positions and draw some landscape }
. { Fourth | Test for collisions, and start the scrolling if it's needed }
. TABLE#
  $A9ED,$04 Stash #REGaf, #REGhl, #REGde and #REGbc on the stack.
  $A9F1,$0A Stash the shadow registers, #REGix and #REGiy on the stack.
N $A9FB A new group can't start until the work for the last one is finished.
  $A9FB,$08 Jump to #R$AB03 if *#R$7F65 shows that all four interrupts have
. already happened.
  $AA03,$04 Add #N$01 to *#R$7F62.
  $AA07,$05 Move the bit in *#R$7F63.
  $AA0C,$04 Add #N$01 to *#R$7F64.
  $AA10,$06 Add #N$01 to *#R$7F65.
  $AA16,$05 Write #N$FF to *#R$7F96.
  $AA1B,$0C Add #N$08 to *#R$80BC, going back to #N$08 after #N$18.
N $AA27 There's a new value on every interrupt, so anything using it flashes
. quickly.
@ $AA27 label=Interrupt_Playing_CycleValue
  $AA27,$01 Write the new value.
N $AA28 Shift the noise patterns, to see which of the routines will make a
. noise this time.
  $AA28,$0B Shift *#R$7F80, and set *#R$7F7F from the bit which comes out.
  $AA33,$0B Shift *#R$7F84, and set *#R$7F83 from the bit which comes out.
  $AA3E,$0B Shift *#R$7F88, and set *#R$7F87 from the bit which comes out.
  $AA49,$06 Jump to #R$AA74 unless this is the first interrupt of the group.
  $AA4F,$03 Call #R$8AED.
N $AA52 Start the work for a new group. The end of each part might have been
. removed last time, so put them back.
  $AA52,$06 Point *#R$7F66 just before the first part.
  $AA58,$0C Write the instructions "DI" and "RET" to the end of each part.
  $AA64,$03 Call #R$894D.
  $AA67,$09 Use a short delay and jump to #R$AA7C if the landscape is scrolling.
  $AA70,$04 Use a longer delay, as #R$8AED had nothing to do, and jump to
. #R$AA7C.
N $AA74 This isn't the first interrupt of the group.
@ $AA74 label=Interrupt_Playing_Collisions
  $AA74,$03 Call #R$9150.
  $AA77,$03 Call #R$91C6.
  $AA7A,$02 Set the length of the delay.
N $AA7C Everything above takes about the same time, so that the drawing always
. starts at the same point on the television picture.
@ $AA7C label=Interrupt_Playing_Delay
  $AA7C,$02 Set a short delay.
N $AA7E This does nothing except use up time.
@ $AA7E label=Interrupt_Playing_DelayLoop
  $AA7E,$02 Decrease the delay and loop back to #R$AA7E until it's zero.
  $AA80,$04 Loop back to #R$AA7C until the whole delay has finished.
  $AA84,$03 Call #R$8894.
  $AA87,$03 Call #R$AB13.
  $AA8A,$04 Set one more short delay.
N $AA8E This does nothing except use up time.
@ $AA8E label=Interrupt_Playing_SecondDelayLoop
  $AA8E,$02 Decrease the delay and loop back to #R$AA8E until it's zero.
  $AA90,$03 Set the border colour to #INK$00.
  $AA93,$03 Call #R$85CA.
  $AA96,$03 Call #R$ABD5.
  $AA99,$03 Call #R$A9A1.
  $AA9C,$03 Call #R$9463.
  $AA9F,$03 Call #R$8F9B.
  $AAA2,$08 Call #R$90CB on the first and third interrupts.
  $AAAA,$08 Call #R$AD66 on the second interrupt.
  $AAB2,$07 Jump to #R$AAC3 if *#R$7F64 shows that an earlier interrupt is still
. working.
  $AAB9,$0A Call #R$8D45 on the second and third interrupts.
N $AAC3 The drawing and the movement are finished, so only the new column is
. left to do.
@ $AAC3 label=Interrupt_Playing_ThirdDelay
  $AAC3,$04 Set another short delay.
N $AAC7 This does nothing except use up time.
@ $AAC7 label=Interrupt_Playing_ThirdDelayLoop
  $AAC7,$02 Decrease the delay and loop back to #R$AAC7 until it's zero.
  $AAC9,$03 Set the border colour to #INK$00.
N $AACC The rest of the work is making the new column. It can take longer than
. the time that's left, so another interrupt is allowed to happen in the middle
. of it.
  $AACC,$0A Move *#R$7F66 to the next part.
  $AAD6,$07 Jump to #R$AAE5 if *#R$7F64 shows that no earlier interrupt is still
. working.
N $AADD An earlier interrupt hasn't finished, so this one can't start the next
. part. Remove the "DI" and "RET" from the end of the previous part instead, so
. that the earlier interrupt goes straight on to this one.
  $AADD,$06 Replace both instructions with "NOP".
  $AAE3,$02 Jump to #R$AAFF.
N $AAE5 Run the next part.
@ $AAE5 label=Interrupt_Playing_RunPart
  $AAE5,$04 Stash the address of #R$AAFF on the stack, for the part to return
. to.
  $AAE9,$01 Jump to the part.
N $AAEA The first part makes the bottom six rows of the new column.
@ $AAEA label=Interrupt_Playing_FirstPart
  $AAEA,$03 Call #R$896D.
N $AAED This part ends here, unless the next interrupt removes these
. instructions.
@ $AAED label=Interrupt_Playing_FirstPart_End
  $AAED,$01 Disable interrupts.
  $AAEE,$01 Return.
N $AAEF The second part makes the middle six rows.
@ $AAEF label=Interrupt_Playing_SecondPart
  $AAEF,$03 Call #R$896D.
N $AAF2 This part ends here, unless the next interrupt removes these
. instructions.
@ $AAF2 label=Interrupt_Playing_SecondPart_End
  $AAF2,$01 Disable interrupts.
  $AAF3,$01 Return.
N $AAF4 The third part makes the top six rows.
@ $AAF4 label=Interrupt_Playing_ThirdPart
  $AAF4,$03 Call #R$896D.
N $AAF7 This part ends here, unless the next interrupt removes these
. instructions.
@ $AAF7 label=Interrupt_Playing_ThirdPart_End
  $AAF7,$01 Disable interrupts.
  $AAF8,$01 Return.
N $AAF9 The last part allows a new group to start.
@ $AAF9 label=Interrupt_Playing_LastPart
  $AAF9,$01 Disable interrupts.
  $AAFA,$04 Write #N$00 to *#R$7F65.
  $AAFE,$01 Return.
N $AAFF All of the work for this interrupt is done.
@ $AAFF label=Interrupt_Playing_Finish
  $AAFF,$04 Take #N$01 from *#R$7F64.
N $AB03 Interrupts which come too soon only do this part.
@ $AB03 label=Interrupt_Playing_Restore
  $AB03,$0A Restore #REGiy, #REGix and the shadow registers from the stack.
  $AB0D,$04 Restore #REGbc, #REGde, #REGhl and #REGaf from the stack.
  $AB11,$01 Enable interrupts.
  $AB12,$01 Return.

c $AB13 Animate Status Panel
@ $AB13 label=Animate_StatusPanel
D $AB13 Updates everything on the status panel which moves or flashes.
N $AB13 Change the PAPER behind the selected power-up on every fourth interrupt.
  $AB13,$03 Fetch *#R$7F62.
  $AB16,$02,b$01 Keep only bits 0-1.
  $AB18,$05 Add #N$01 to the colour on every fourth interrupt, or #N$00 on the
. others.
N $AB1D The PAPER is the only part of the colour which changes.
@ $AB1D label=Animate_StatusPanel_PowerUp
  $AB1D,$05 Point #REGhl at #N$5AC6 (attribute buffer), and set a counter for
. two columns.
N $AB22 The selected power-up is two columns wide.
@ $AB22 label=Animate_StatusPanel_PowerUpLoop
  $AB22,$02 Change the colour.
  $AB24,$02,b$01 Keep only bits 0-2 and 6-7.
  $AB26,$04 Write it back, and loop back to #R$AB22 until both columns are done.
N $AB2A Show the ship's speed as a row of up to four blocks.
  $AB2A,$07 Fetch the current player's speed.
  $AB31,$02,b$01 Keep only bits 5-7.
  $AB33,$05 Turn it into a number from #N$01 to #N$04.
  $AB38,$09 Clear all four blocks at #N$5AEE (attribute buffer), by writing
. #COLOUR$01.
  $AB41,$03 Point #REGhl at the first block.
N $AB44 Each step of speed lights up another block.
@ $AB44 label=Animate_StatusPanel_SpeedLoop
  $AB44,$05 Write #COLOUR($31), and loop back to #R$AB44 until the speed is
. shown.
N $AB49 Show how long is left until the ship loses some power, as two blocks
. on each side.
  $AB49,$03 Start with #COLOUR$31 for both blocks.
  $AB4C,$07 Jump to #R$AB5B if *#R$80E6 is at least #N$40.
  $AB53,$02 Change the second block to #COLOUR$01.
  $AB55,$04 Jump to #R$AB5B if the timer is at least #N$20.
  $AB59,$02 Change the first block to #COLOUR$01.
N $AB5B The blocks on both sides of the panel show the same thing.
@ $AB5B label=Animate_StatusPanel_Timer
  $AB5B,$08 Write the colours to #N$5AC1 (attribute buffer) and #N$5ADD
. (attribute buffer).
N $AB63 The emblems move to their next frame on every other interrupt.
  $AB63,$03 Fetch *#R$7F62.
  $AB66,$02,b$01 Keep only bit 0.
  $AB68,$04 Add it to *#R$7F78.
  $AB6C,$02,b$01 Keep only bits 0-3, as there are #N$10 frames.
  $AB6E,$02 Write the new frame.
  $AB70,$06 Point #REGhl at #R$7F79, and fetch *#R$7F62.
  $AB76,$02,b$01 Keep only bit 0.
  $AB78,$02 Jump to #R$AB91 if the colour doesn't change this time.
  $AB7A,$05 Change the colour, using *#R$7F7A.
  $AB7F,$02,b$01 Keep only bits 0-2, for the INK.
  $AB81,$08 Jump to #R$AB91 unless it's reached #INK$01 or #INK$07.
N $AB89 The colours go up to white and back down to blue, so that they fade in
. and out.
@ $AB89 label=Animate_StatusPanel_TurnColour
  $AB89,$08 Reverse the direction of *#R$7F7A.
N $AB91 Both of the emblems have the same colour and frame.
@ $AB91 label=Animate_StatusPanel_Emblems
  $AB91,$09 Call #R$A8BE to draw the left-hand emblem at #N$5A81 (attribute
. buffer), keeping the colour and frame.
  $AB9A,$08 Call #R$A8BE to draw the right-hand emblem at #N$5A9D (attribute
. buffer).
N $ABA2 The middle of the panel only changes on every other interrupt.
  $ABA2,$03 Fetch *#R$7F62.
  $ABA5,$02,b$01 Keep only bit 0.
  $ABA7,$01 Return if this isn't the right interrupt.
  $ABA8,$09 Point #REGhl at #N$5AAB (attribute buffer) and #REGde at #N$5ACB
. (attribute buffer), with a counter for #N$0A columns.
N $ABB1 Remove the last pulse before showing the new one.
@ $ABB1 label=Animate_StatusPanel_ClearLoop
  $ABB1,$06 Clear the column, and loop back to #R$ABB1 until they're all clear.
  $ABB7,$06 Return if *#R$7F77 is zero, as there isn't a pulse to show.
  $ABBD,$02 Take #N$01 from the timer.
  $ABBF,$02 Use it for the distance from the middle, and the colour.
  $ABC1,$0C Colour both rows on the right.
  $ABCD,$07 Colour both rows on the left.
  $ABD4,$01 Return.

c $ABD5 Test Pause And Stop
@ $ABD5 label=Test_PauseAndStop
D $ABD5 Pauses the game if "4" is being pressed, and stops it if there's a
. reason to.
  $ABD5,$04 Read from the keyboard;
. #TABLE(default,centre,centre,centre,centre,centre,centre)
. { =h,r2 Port Number | =h,c5 Bit }
. { =h 0 | =h 1 | =h 2 | =h 3 | =h 4 }
. { #N$F7 | 1 | 2 | 3 | 4 | 5 }
. TABLE#
  $ABD9,$05 Call #R$B197 if "4" is being pressed.
  $ABDE,$05 Return if *#R$7F7C doesn't have a reason to stop.
  $ABE3,$03 Copy the reason to *#R$7F7D.
  $ABE6,$06 Point the interrupts at #R$A9E4.
  $ABEC,$03 Call #R$ABF0.
  $ABEF,$01 Return.

c $ABF0 Stop Sound
@ $ABF0 label=Stop_Sound
D $ABF0 Stops the current sound effect, and waits for #R$B30C to notice.
  $ABF0,$04 Call #R$B2F0 with no sound.
N $ABF4 This is called from an interrupt, so another one has to be allowed to
. happen.
  $ABF4,$0A Keep the current interrupt routine, and use #R$A9E4 for now.
  $ABFE,$04 Wait for two frames.
  $AC02,$04 Put the interrupt routine back.
  $AC06,$01 Return.

c $AC07 Run Waiting Task
@ $AC07 label=Run_WaitingTask
D $AC07 Runs the most important of the tasks in *#R$81C5, if there is one.
. These are slower jobs, like updating the status panel, which are done in the
. time left over by the interrupt routine.
R $AC07 O:F Carry flag set if a task was run
  $AC07,$08 Return if none of the tasks in *#R$81C5 are allowed by *#R$81C6.
N $AC0F A task can change *#R$81C6 while it runs, so keep the original value
. to put back afterwards.
  $AC0F,$02 Stash the allowed tasks on the stack.
N $AC11 Find the highest bit which is set. #REGa starts with every bit set,
. and is shifted right until it's lower than the waiting tasks.
  $AC11,$02 Start the task number at #N($FF), so that the first one is #N$00.
  $AC13,$01 Keep the waiting tasks in #REGc.
  $AC14,$01 Set every bit in #REGa.
N $AC15 The highest task is always the most important one.
@ $AC15 label=Run_WaitingTask_Loop
  $AC15,$01 Move to the next task number.
  $AC16,$04 Shift #REGa right, and loop back to #R$AC15 until it's lower than
. the waiting tasks.
  $AC1A,$04 Remove this task from *#R$81C5.
  $AC1E,$07 Call #R$91E2 to run the task from #R$81C7.
  $AC25,$04 Restore *#R$81C6 from the stack.
  $AC29,$01 Set the carry flag, as a task was run.
  $AC2A,$01 Return.

c $AC2B Task: None
@ $AC2B label=Task_None
D $AC2B Used for the tasks in #R$81C7 which don't exist.
  $AC2B,$01 Return.

c $AC2C Task: Show Power-Up
@ $AC2C label=Task_ShowPowerUp
D $AC2C Shows the selected power-up on the status panel.
  $AC2C,$07 Allow only the most important task to interrupt this one, in
. *#R$81C6.
  $AC33,$06 Write #COLOUR$46 to the top row at #N$5A86 (attribute buffer).
  $AC39,$06 Write #COLOUR$45 to the bottom row at #N$5AA6 (attribute buffer).
  $AC3F,$0B Multiply the current player's selected power-up by #N$20.
  $AC4A,$02,b$01 Keep only bits 0-4, for the high byte.
  $AC4C,$08 Point #REGde at the icon in #R$B4AF.
  $AC54,$06 Call #R$AC5E for the top row, at #N$5086 (screen buffer).
  $AC5A,$04 Move to the bottom row.
N $AC5E Draw two tiles next to each other.
@ $AC5E label=Task_ShowPowerUp_Row
  $AC5E,$02 Set a counter for the two tiles.
N $AC60 The icon is two tiles wide.
@ $AC60 label=Task_ShowPowerUp_TileLoop
  $AC60,$03 Stash the screen address on the stack, and set a counter for #N$08
. lines.
N $AC63 The lines of each tile are stored one after another.
@ $AC63 label=Task_ShowPowerUp_LineLoop
  $AC63,$06 Copy the line, and loop back to #R$AC63 until the tile is done.
  $AC69,$05 Restore the screen address from the stack, and loop back to #R$AC60
. for the other tile.
  $AC6E,$01 Return.

c $AC6F Task: Play Sound
@ $AC6F label=Task_PlaySound
D $AC6F Plays the current sound effect.
  $AC6F,$07 Allow every other task to interrupt this one, in *#R$81C6.
  $AC76,$03 Call #R$B30C.
  $AC79,$01 Return.

c $AC7A Task: Update Score
@ $AC7A label=Task_UpdateScore
D $AC7A Shows the current player's score, and gives them an extra life if
. they've earned one.
  $AC7A,$07 Allow only the most important task to interrupt this one, in
. *#R$81C6.
  $AC81,$06 Call #R$A4AE for the current player.
  $AC87,$03 Call #R$9B75.
  $AC8A,$04 Point #REGix at the current player's data.
  $AC8E,$09 Point #REGhl at the score for their next extra life in #R$800F.
  $AC97,$05 Return if they haven't reached it yet.
  $AC9C,$03 Count another extra life awarded.
  $AC9F,$03 Give the player the extra life.
  $ACA2,$03 Call #R$A4EF.
  $ACA5,$01 Return.

c $ACA6 Task: Prepare Enemy Graphics
@ $ACA6 label=Task_PrepareEnemyGraphics
D $ACA6 Prepares all of the graphics in the queue at #R$8026.
  $ACA6,$07 Don't allow any tasks to interrupt this one, in *#R$81C6.
N $ACAD Keep going until the queue is empty, as enemies can ask for more at any
. time.
@ $ACAD label=Task_PrepareEnemyGraphics_Loop
  $ACAD,$08 Return if *#R$8024 is the same as *#R$8025, as the queue is empty.
  $ACB5,$04 Move to the next entry (going back to the start after #N$08
. entries).
  $ACB9,$0A Point #REGhl at this entry in the queue.
  $ACC3,$06 Fetch the graphic number and the sprite pointer.
  $ACC9,$04 Call #R$ACD9, keeping the sprite pointer.
  $ACCD,$03 Call #R$AD16.
  $ACD0,$07 Reset bit 7 of the graphic it holds, as the sprite is ready.
  $ACD7,$02 Jump to #R$ACAD.

c $ACD9 Copy Enemy Graphics
@ $ACD9 label=Copy_EnemyGraphics
D $ACD9 Copies the tiles for an enemy into the memory for its sprite.
R $ACD9 A Graphic number
R $ACD9 HL Pointer to the sprite
  $ACD9,$01 Stash the sprite pointer on the stack.
  $ACDA,$04 Jump to #R$ACE5 unless this is one of the large enemies.
  $ACDE,$05 Call #R$8F0C, counting the large enemies from #N$01.
  $ACE3,$01 Restore the sprite pointer from the stack.
  $ACE4,$01 Return.
N $ACE5 Normal enemies are two tiles wide. The wide ones, from #N$10 upwards,
. have an extra column.
@ $ACE5 label=Copy_EnemyGraphics_Normal
  $ACE5,$03 Fetch the address of the sprite's memory.
M $ACE8,$0A Multiply the graphic number by #N$20.
  $ACE8,$05 Stash the graphic number on the stack, and rotate it.
  $ACED,$02,b$01 Keep only bits 5-7, for the low byte.
  $ACEF,$03 Work out the high byte.
  $ACF2,$02 Restore the graphic number, but keep it on the stack.
  $ACF4,$07 Jump to #R$AD02 unless this is a wide enemy.
  $ACFB,$07 Add another #N$10 bytes for each wide enemy before this one, and
. #N$20 for a gap.
N $AD02 The offset for the graphics is ready.
@ $AD02 label=Copy_EnemyGraphics_Copy
  $AD02,$05 Point #REGhl at the enemy's tiles, which #R$B6FF moves to #R$6400.
  $AD07,$0A Set the size to two tiles by two, or three across for a wide enemy.
N $AD11 The size of the enemy is known.
@ $AD11 label=Copy_EnemyGraphics_CopyTiles
  $AD11,$03 Call #R$8EDB.
  $AD14,$01 Restore the sprite pointer from the stack.
  $AD15,$01 Return.

c $AD16 Make Pixel Positions
@ $AD16 label=Make_PixelPositions
D $AD16 Makes copies of a sprite's graphics, each one a little further to the
. right. Drawing the right copy is much quicker than moving the graphics every
. time.
R $AD16 HL Pointer to the sprite
  $AD16,$04 Fetch the address of the graphics.
  $AD1A,$0A Store the size of each copy in the instruction at #R$AD3D.
  $AD24,$08 Store which positions are needed in the instruction at #R$AD46.
  $AD2C,$07 Store the size of the sprite in the instruction at #R$AD49.
  $AD33,$05 Always make the first copy, and set a counter for #N$07 pixels.
N $AD38 The graphics move one pixel each time, but a copy is only kept where the
. sprite needs one.
@ $AD38 label=Make_PixelPositions_Loop
  $AD38,$04 Stash the counter on the stack, and jump to #R$AD48 if this position
. doesn't need a copy.
  $AD3C,$01 Keep the address of the graphics.
N $AD3D The size is different for each kind of sprite.
@ $AD3D label=Make_PixelPositions_Size
  $AD3D,$03 Load the size of the copy. The value is written here at #R$AD1A.
  $AD40,$06 Copy the graphics to the memory which follows them.
N $AD46 Get the same bits every time, as the last copy moved them along.
@ $AD46 label=Make_PixelPositions_Needed
  $AD46,$02 Load the positions which are needed. The value is written here at
. #R$AD24.
N $AD48 The graphics have to move at every step, even if this position isn't
. kept.
@ $AD48 label=Make_PixelPositions_Move
  $AD48,$01 Stash the address of the graphics on the stack.
N $AD49 The size is different for each kind of sprite.
@ $AD49 label=Make_PixelPositions_MoveSize
  $AD49,$03 Load the size of the sprite. The value is written here at #R$AD2C.
  $AD4C,$05 Call #R$8F5A, keeping the positions which are needed.
  $AD51,$01 Restore the address of the graphics from the stack.
  $AD52,$03 Restore the counter from the stack, and loop back to #R$AD38 until
. all of the pixels are done.
  $AD55,$01 Return.

c $AD56 Restore Level State
@ $AD56 label=Restore_LevelState
D $AD56 Copies the level state out of the current player's data, which puts
. them back at the last restart point they reached.
  $AD56,$07 Point #REGhl at the saved level state in the current player's data.
  $AD5D,$08 Copy it to #R$81D7.
  $AD65,$01 Return.

c $AD66 Run Level Script
@ $AD66 label=Run_LevelScript
D $AD66 Runs the commands in the current level's script which are due. This
. happens once in every group of four interrupts.
  $AD66,$05 Return if *#R$7F7B shows that the ship has been destroyed.
N $AD6B Commands without a delay between them all run at once.
@ $AD6B label=Run_LevelScript_Loop
  $AD6B,$0A Jump to #R$AD8B if *#R$81E1 hasn't reached the delay for the next
. command.
  $AD75,$04 Reset the delay for the command after this one.
  $AD79,$06 Fetch the command and move *#R$81D8 past it.
  $AD7F,$04 Jump to #R$AD90 unless this runs a routine.
  $AD83,$06 Call #R$91E2 to run the routine from #R$81FF.
  $AD89,$02 Jump to #R$AD6B.
N $AD8B The command isn't due yet.
@ $AD8B label=Run_LevelScript_Wait
  $AD8B,$04 Add #N$01 to *#R$81E1.
  $AD8F,$01 Return.
N $AD90 The other commands are split up by their top two bits.
@ $AD90 label=Run_LevelScript_TestCommand
  $AD90,$04 Jump to #R$ADB6 if this is a jump.
  $AD94,$04 Jump to #R$ADC6 if this creates some enemies.
N $AD98 This is a call, which works in the same way as in machine code.
  $AD98,$03 Call #R$ADDC to fetch the address.
  $AD9B,$02,b$01 Keep only bits 0-5, for the condition.
  $AD9D,$05 Call #R$ADF4, and jump back to #R$AD6B if the condition isn't met.
  $ADA2,$0E Put the current position on the script's stack, using *#R$81DF.
  $ADB0,$04 Write the new position to *#R$81D8.
  $ADB4,$02 Jump to #R$AD6B.
N $ADB6 This is a jump.
@ $ADB6 label=Run_LevelScript_Jump
  $ADB6,$03 Call #R$ADDC to fetch the address.
  $ADB9,$02,b$01 Keep only bits 0-5, for the condition.
  $ADBB,$05 Call #R$ADF4, and jump back to #R$AD6B if the condition isn't met.
  $ADC0,$04 Write the new position to *#R$81D8.
  $ADC4,$02 Jump to #R$AD6B.
N $ADC6 This creates some enemies.
@ $ADC6 label=Run_LevelScript_Enemies
  $ADC6,$02,b$01 Keep only bits 0-5, for the wave number.
  $ADC8,$04 Call #R$ADE9 to fetch the vertical position.
  $ADCC,$05 Call #R$91EC, just off the right-hand edge of the screen.
  $ADD1,$02 Jump to #R$AD6B.

c $ADD3 Store Script Flags
@ $ADD3 label=Store_ScriptFlags
D $ADD3 Keeps the result of a script command, for the conditions to test.
R $ADD3 F Flags to store
  $ADD3,$01 Stash #REGhl on the stack.
  $ADD4,$06 Write the flags to *#R$81E2 (using the stack).
  $ADDA,$01 Restore #REGhl from the stack.
  $ADDB,$01 Return.

c $ADDC Get Script Word
@ $ADDC label=Get_ScriptWord
D $ADDC Fetches the next two bytes from the level script.
R $ADDC O:DE The word
  $ADDC,$01 Stash #REGhl on the stack.
  $ADDD,$0A Fetch the word from *#R$81D8, and move past it.
  $ADE7,$01 Restore #REGhl from the stack.
  $ADE8,$01 Return.

c $ADE9 Get Script Byte
@ $ADE9 label=Get_ScriptByte
D $ADE9 Fetches the next byte from the level script.
R $ADE9 O:C The byte
  $ADE9,$01 Stash #REGhl on the stack.
  $ADEA,$08 Fetch the byte from *#R$81D8, and move past it.
  $ADF2,$01 Restore #REGhl from the stack.
  $ADF3,$01 Return.

c $ADF4 Test Script Condition
@ $ADF4 label=Test_ScriptCondition
D $ADF4 Tests the result of an earlier script command.
R $ADF4 A Condition number
R $ADF4 O:F Carry flag set if the condition is met
  $ADF4,$05 Stash #REGhl, #REGde, #REGbc and the condition number on the stack.
  $ADF9,$07 Load the flags from *#R$81E2 into #REGaf'.
  $AE00,$06 Call #R$91E2 to run the test from #R$8223.
  $AE06,$02 Restore the condition number from the stack.
  $AE08,$03 Restore #REGbc, #REGde and #REGhl from the stack.
  $AE0B,$01 Return.

c $AE0C Script Condition: Always
@ $AE0C label=ScriptCondition_Always
D $AE0C A condition which is always met.
  $AE0C,$01 Set the carry flag.
  $AE0D,$01 Return.

c $AE0E Script Condition: Zero
@ $AE0E label=ScriptCondition_Zero
D $AE0E Met if the last result was zero.
  $AE0E,$01 Switch to the stored flags.
  $AE0F,$02 Return with the carry flag set if the result was zero.
  $AE11,$01 Clear the carry flag.
  $AE12,$01 Return.

c $AE13 Script Condition: Not Zero
@ $AE13 label=ScriptCondition_NotZero
D $AE13 Met if the last result wasn't zero. This is the only condition which
. the levels use.
  $AE13,$01 Switch to the stored flags.
  $AE14,$02 Return with the carry flag set if the result wasn't zero.
  $AE16,$01 Clear the carry flag.
  $AE17,$01 Return.

c $AE18 Script Condition: Positive
@ $AE18 label=ScriptCondition_Positive
D $AE18 Met if the last result was positive.
  $AE18,$01 Switch to the stored flags.
  $AE19,$02 Return with the carry flag set if the result was positive.
  $AE1B,$01 Clear the carry flag.
  $AE1C,$01 Return.

c $AE1D Script Condition: Negative
@ $AE1D label=ScriptCondition_Negative
D $AE1D Met if the last result was negative.
  $AE1D,$01 Switch to the stored flags.
  $AE1E,$02 Return with the carry flag set if the result was negative.
  $AE20,$01 Clear the carry flag.
  $AE21,$01 Return.

c $AE22 Script Condition: Carry
@ $AE22 label=ScriptCondition_Carry
D $AE22 Met if the last result set the carry flag.
  $AE22,$01 Switch to the stored flags.
  $AE23,$01 Return.

c $AE24 Script Condition: No Carry
@ $AE24 label=ScriptCondition_NoCarry
D $AE24 Met if the last result didn't set the carry flag.
  $AE24,$02 Switch to the stored flags, and reverse the carry flag.
  $AE26,$01 Return.

c $AE27 Script Command: Wait
@ $AE27 label=ScriptCommand_Wait
D $AE27 Does nothing, so only the delay before the command matters.
  $AE27,$01 Return.

c $AE28 Script Command: Start Scrolling
@ $AE28 label=ScriptCommand_StartScrolling
D $AE28 Starts the landscape scrolling.
  $AE28,$05 Write #N$FF to *#R$81E3, for #R$A9A1 to deal with.
  $AE2D,$01 Return.

c $AE2E Script Command: Stop Scrolling
@ $AE2E label=ScriptCommand_StopScrolling
D $AE2E Stops the landscape scrolling.
  $AE2E,$05 Reset bit 5 of *#R$81DA.
  $AE33,$01 Return.

c $AE34 Script Command: Show Stars
@ $AE34 label=ScriptCommand_ShowStars
D $AE34 Makes the stars appear.
  $AE34,$05 Set bit 7 of *#R$81DA.
  $AE39,$01 Return.

c $AE3A Script Command: Hide Stars
@ $AE3A label=ScriptCommand_HideStars
D $AE3A Makes the stars disappear.
  $AE3A,$05 Reset bit 7 of *#R$81DA.
  $AE3F,$01 Return.

c $AE40 Script Command: Complete Level
@ $AE40 label=ScriptCommand_CompleteLevel
D $AE40 Ends the level, and takes away the player's special weapon.
  $AE40,$03 Call #R$AE2E.
  $AE43,$05 Write #N$02 to *#R$7F7C, as the level is complete.
  $AE48,$0B Clear the current player's special weapon and its strength.
  $AE53,$01 Return.

c $AE54 Script Command: Nothing
@ $AE54 label=ScriptCommand_Nothing
D $AE54 Does nothing.
  $AE54,$01 Return.

c $AE55 Script Command: Set Variable
@ $AE55 label=ScriptCommand_SetVariable
D $AE55 Writes a word to an address. The script gives the address, then the
. word. It's mostly used to count how many times to repeat something, with the
. counter at #R$81E4.
  $AE55,$04 Call #R$ADDC to fetch the address.
  $AE59,$03 Call #R$ADDC to fetch the word.
  $AE5C,$03 Write the word to the address.
  $AE5F,$01 Return.

c $AE60 Script Command: Copy Variable
@ $AE60 label=ScriptCommand_CopyVariable
D $AE60 Copies a word from the second address in the script to the first.
  $AE60,$04 Call #R$ADDC to fetch the first address.
  $AE64,$04 Call #R$ADDC to fetch the second address.
  $AE68,$04 Copy the word.
  $AE6C,$01 Return.

c $AE6D Script Command: Decrease Variable
@ $AE6D label=ScriptCommand_DecreaseVariable
D $AE6D Takes one from the word at an address, and keeps the flags so that the
. script can repeat something until it's zero.
  $AE6D,$04 Call #R$ADDC to fetch the address.
  $AE71,$04 Fetch the word, and stash the address on the stack.
  $AE75,$06 Take one from the word, setting the flags.
  $AE7B,$05 Restore the address from the stack, and write the word back.
  $AE80,$03 Call #R$ADD3.
  $AE83,$01 Return.

c $AE84 Script Command: Increase Variable
@ $AE84 label=ScriptCommand_IncreaseVariable
D $AE84 Adds one to the word at an address, and keeps the flags.
  $AE84,$04 Call #R$ADDC to fetch the address.
  $AE88,$04 Fetch the word, and stash the address on the stack.
  $AE8C,$06 Add one to the word, setting the flags.
  $AE92,$05 Restore the address from the stack, and write the word back.
  $AE97,$03 Call #R$ADD3.
  $AE9A,$01 Return.

c $AE9B Script Command: Test Variable
@ $AE9B label=ScriptCommand_TestVariable
D $AE9B Keeps the flags for the word at an address, without changing it.
  $AE9B,$04 Call #R$ADDC to fetch the address.
  $AE9F,$03 Fetch the word.
  $AEA2,$06 Add zero to it, setting the flags.
  $AEA8,$03 Call #R$ADD3.
  $AEAB,$01 Return.

c $AEAC Script Command: Add To Variable
@ $AEAC label=ScriptCommand_AddToVariable
D $AEAC Meant to add a word from the script to the one at an address, and keep
. the flags. It writes back the word from the script instead of the total, but
. none of the levels use it.
  $AEAC,$04 Call #R$ADDC to fetch the address.
  $AEB0,$05 Stash the address on the stack, and fetch the word.
  $AEB5,$03 Call #R$ADDC to fetch the word to add.
  $AEB8,$03 Add them together, setting the flags.
  $AEBB,$03 Call #R$ADD3.
  $AEBE,$04 Restore the address from the stack, and write the word from the
. script.
  $AEC2,$01 Return.

c $AEC3 Script Command: Return
@ $AEC3 label=ScriptCommand_Return
D $AEC3 Goes back to where the script was last called from.
  $AEC3,$0A Take the position off the script's stack, using *#R$81DF.
  $AECD,$04 Write it to *#R$81D8.
  $AED1,$01 Return.

c $AED2 Script Command: Save Restart Point
@ $AED2 label=ScriptCommand_SaveRestartPoint
D $AED2 Copies the level state into the current player's data. This is where
. they'll start again if they lose a life.
  $AED2,$08 Point #REGde at the saved level state in the current player's data.
  $AEDA,$08 Copy it from #R$81D7.
  $AEE2,$01 Return.

c $AEE3 Script Command: Freeze Landscape
@ $AEE3 label=ScriptCommand_FreezeLandscape
D $AEE3 Stops drawing the landscape, but leaves what's already on the screen.
. The large enemies need the memory which holds its tiles.
  $AEE3,$09 Point #REGix at #R$F12C, and set a counter for #N$12 rows.
  $AEEC,$03 Point #REGhl at #R$85E4, which doesn't draw anything.
N $AEEF What's already on the screen stays there, but it won't be drawn again.
@ $AEEF label=ScriptCommand_FreezeLandscape_RowLoop
  $AEEF,$0A Remove all of the tiles from the row.
  $AEF9,$07 Point #REGde' at the colours for the row.
  $AF00,$05 Point #REGhl' at the tiles for the same columns.
  $AF05,$03 Set a counter for #N$20 columns.
N $AF08 The colours are only needed where there's a tile.
@ $AF08 label=ScriptCommand_FreezeLandscape_ColumnLoop
  $AF08,$04 Clear the colour if there isn't a tile here.
N $AF0C Columns with a tile keep their colour, so they stay on the screen.
@ $AF0C label=ScriptCommand_FreezeLandscape_NextColumn
  $AF0C,$04 Move to the next column, and loop back to #R$AF08 until the row is
. done.
  $AF10,$05 Move to the next row, and loop back to #R$AEEF until all of the rows
. are done.
  $AF15,$01 Return.

c $AF16 Script Command: Remove First Enemy
@ $AF16 label=ScriptCommand_RemoveFirstEnemy
D $AF16 Removes the first enemy, if it's active.
  $AF16,$09 Return if the enemy at #R$F398 isn't active.
  $AF1F,$03 Call #R$994A.
  $AF22,$03 Call #R$992A.
  $AF25,$01 Return.

c $AF26 Script Command: Test Enemies
@ $AF26 label=ScriptCommand_TestEnemies
D $AF26 Looks for any enemies which are on the screen and can be destroyed.
. The result isn't zero if there are, so the script can wait until they've gone.
  $AF26,$09 Point #REGix at #R$F398, and set a counter for #N$05 enemies.
N $AF2F One enemy is enough to keep the script waiting.
@ $AF2F label=ScriptCommand_TestEnemies_Loop
  $AF2F,$07 Jump to #R$AF40 if the enemy isn't on the screen.
  $AF36,$04 Jump to #R$AF40 if it isn't active.
  $AF3A,$06 Jump to #R$AF45 unless it's one which can't be destroyed.
N $AF40 This enemy doesn't matter, as it's gone or can't be destroyed.
@ $AF40 label=ScriptCommand_TestEnemies_Next
  $AF40,$04 Move to the next enemy, and loop back to #R$AF2F until they've all
. been checked.
  $AF44,$01 There aren't any, so the result is zero.
N $AF45 The result is either zero, or a number which isn't.
@ $AF45 label=ScriptCommand_TestEnemies_Store
  $AF45,$03 Call #R$ADD3.
  $AF48,$01 Return.

c $AF49 Prepare Landscape
@ $AF49 label=Prepare_Landscape
D $AF49 Shows "PREPARE FOR COMBAT" while the landscape is scrolled to where
. the player will start.
  $AF49,$03 Call #R$8C3B.
  $AF4C,$03 Call #R$A685.
  $AF4F,$05 Write #N$60 to *#R$80B0.
  $AF54,$05 Write #N$4B to *#R$80B9.
  $AF59,$05 Call #R$A423 with message #N$18 ("PREPARE FOR COMBAT").
  $AF5E,$05 Write #N$10 to *#R$801F.
  $AF63,$05 Write #N$60 to *#R$801E.
  $AF68,$03 Call #R$8D35.
N $AF6B The landscape can only be drawn from the beginning, so it has to be
. scrolled all the way to the player's restart point.
  $AF6B,$03 Fetch the distance to scroll from *#R$81DB.
  $AF6E,$07 Write #N($0000,$04,$04) to *#R$81DB, as the scrolling will count it
. again.
  $AF75,$01 Keep the low byte of the distance in #REGa.
  $AF76,$06 Take away the #N$40 columns which have to be drawn.
  $AF7C,$02 Jump to #R$AF8F if that's exactly how many there are.
  $AF7E,$02 Jump to #R$AF85 if there are more than that.
  $AF80,$05 There are fewer than #N$40 columns, so draw all of them and jump to
. #R$AF8F.
N $AF85 Only the last #N$40 columns will be seen, so scroll the ones before
. them without drawing anything.
@ $AF85 label=Prepare_Landscape_Skip
  $AF85,$02 Copy the number of columns to skip into #REGbc.
  $AF87,$05 Call #R$AF90 with drawing turned off.
  $AF8C,$03 Set a counter for the last #N$40 columns.
N $AF8F These are the last columns before the player starts, so they have to
. be drawn.
@ $AF8F label=Prepare_Landscape_Draw
  $AF8F,$01 Turn drawing on.
N $AF90 This part is used for both the skipped and the drawn columns.
@ $AF90 label=Prepare_Landscape_Columns
  $AF90,$03 Write #REGa to *#R$7F76.
  $AF93,$03 Stash the column counter on the stack, and jump to #R$AF9A.
N $AF96 Every column after the first needs the landscape to be moved along.
@ $AF96 label=Prepare_Landscape_Loop
  $AF96,$01 Stash the column counter on the stack.
  $AF97,$03 Call #R$8AED.
N $AF9A Get this column ready, then make its tiles in three parts.
@ $AF9A label=Prepare_Landscape_Column
  $AF9A,$03 Call #R$894D.
  $AF9D,$02 Set a counter for #N$03 passes.
N $AF9F The column is made in three parts, in the same way as during the game.
@ $AF9F label=Prepare_Landscape_PassLoop
  $AF9F,$01 Stash the pass counter on the stack.
  $AFA0,$03 Call #R$8D45.
  $AFA3,$03 Call #R$896D.
  $AFA6,$03 Restore the pass counter from the stack, and loop back to #R$AF9F
. until it's zero.
  $AFA9,$06 Restore the column counter from the stack, and loop back to #R$AF96
. until it's zero.
  $AFAF,$01 Return.

c $AFB0 Initialise Game
@ $AFB0 label=Initialise_Game
D $AFB0 Sets up everything which only needs doing once.
  $AFB0,$03 Call #R$8516.
  $AFB3,$03 Call #R$858B.
  $AFB6,$01 Return.

c $AFB7 Start New Game
@ $AFB7 label=Start_NewGame
D $AFB7 Resets both players, and shuffles the order of the levels.
  $AFB7,$05 Write #N$01 to *#R$7F98.
  $AFBC,$06 Point *#R$7F99 at #R$7F9C.
  $AFC2,$0D Clear all #N$60 bytes of #R$7F9C and #R$7FCC.
  $AFCF,$05 Give player 1 #N$02 lives, as well as the one they're about to use.
N $AFD4 Player 2 gets one more, because #R$B149 takes a life when it changes
. to them.
  $AFD4,$05 Set the carry flag if this is a one player game.
  $AFD9,$02 Set every bit of #REGa in a two player game, or none in a one player
. game.
  $AFDB,$02,b$01 Keep only bits 0-1, which gives either #N$03 or #N$00 lives.
  $AFDD,$03 Write the result to player 2's lives at *#R$7FD0.
  $AFE0,$08 Write #N$40 to both players' speed.
  $AFE8,$08 Write #N$01 to both players' laser power.
  $AFF0,$07 Call #R$B062 for player 1.
  $AFF7,$07 Call #R$B062 for player 2.
N $AFFE Fill the middle of the level order with the numbers #N$03 to #N$08 at
. random, without using any of them twice.
  $AFFE,$03 Point #REGde at #R$8006.
  $B001,$02 Set how many entries to compare, starting with #N$01.
N $B003 Keep trying random numbers until there's one which hasn't been used.
@ $B003 label=Shuffle_Levels
  $B003,$02 Clear the entry, so that it can't match the new number.
  $B005,$03 Call #R$8544.
  $B008,$02,b$01 Keep only bits 0-2.
  $B00A,$04 Jump back to #R$B003 to try again if the number is #N$06 or higher.
  $B00E,$02 Add #N($03), to skip the first three levels.
  $B010,$04 Set a counter for the entries so far, and point #REGhl at #R$8006.
N $B014 Look at all of the levels which have been chosen so far.
@ $B014 label=Shuffle_Levels_Compare
  $B014,$03 Jump back to #R$B003 to try again if this level has been used
. already.
  $B017,$03 Move to the next entry, and loop back to #R$B014 until they've all
. been compared.
  $B01A,$03 Store the level, and move to the next entry.
  $B01D,$05 Jump back to #R$B003 until all six levels have been chosen.
  $B022,$01 Return.

c $B023 Start Life
@ $B023 label=Start_Life
D $B023 Gets everything ready for the current player to start playing.
  $B023,$03 Call #R$AD56.
  $B026,$03 Call #R$B28B.
  $B029,$03 Call #R$B2CF.
  $B02C,$03 Call #R$B21C.
  $B02F,$08 Convert *#R$7F98 to a character, and write it into the message at
. *#R$84BB.
  $B037,$03 Call #R$AF49.
  $B03A,$03 Call #R$A595.
  $B03D,$01 Disable interrupts, as #R$91C6 uses the stack pointer to clear
. memory.
  $B03E,$03 Call #R$91C6.
  $B041,$01 Enable interrupts.
  $B042,$05 Write #N$5A to *#R$80E6.
  $B047,$05 Write #N$FF to *#R$7F7B, as the ship is in one piece.
  $B04C,$03 Call #R$858B.
N $B04F Draw the status panel and everything on it.
  $B04F,$03 Call #R$A979.
  $B052,$05 Call #R$A4AE for player 1.
  $B057,$04 Call #R$A4AE for player 2.
  $B05B,$03 Call #R$A4EF.
  $B05E,$03 Call #R$9B75.
  $B061,$01 Return.

c $B062 Load Level
@ $B062 label=Load_Level
D $B062 Sets up a player's data for the start of their level.
R $B062 IX Pointer to the player's data
  $B062,$04 Reset the lives lost on this level.
  $B066,$04 Write #N$00 to *#R$81E3.
  $B06A,$09 Look up the player's position in the level order at #R$8003.
  $B073,$02 Set a counter to one more than the level number.
  $B075,$06 Start one entry before #R$6B2D, and move #N$08 bytes at a time.
N $B07B Each level uses #N$08 bytes.
@ $B07B label=Load_Level_Loop
  $B07B,$03 Move to the next level, and loop back to #R$B07B until the counter
. is zero.
  $B07E,$09 Point #REGhl at the level, and #REGde at the level state in the
. player's data.
  $B087,$05 Copy the #N$08 bytes for this level.
  $B08C,$08 Copy the #N$05 bytes which are the same for every level from
. #R$81FA.
  $B094,$01 Return.

c $B095 Show Title Screen
@ $B095 label=Show_TitleScreen
D $B095 Shows the title screen and plays the music, until the player presses
. something or the music ends.
R $B095 O:F Carry flag set if the player wants to start a game
  $B095,$03 Call #R$858B.
  $B098,$05 Call #R$A423 with message #N$15 (the credits).
  $B09D,$06 Use #COLOUR$05 for both scores.
  $B0A3,$06 Set the print position to #N$5AA0 (attribute buffer).
  $B0A9,$08 Call #R$A43E to print player 1's last score, with "0" for leading
. zeros.
  $B0B1,$06 Set the print position to #N$5AB8 (attribute buffer).
  $B0B7,$08 Call #R$A43E to print player 2's last score, with "0" for leading
. zeros.
  $B0BF,$03 Call #R$B446.
  $B0C2,$03 Call #R$A76F.
  $B0C5,$03 Call #R$A748.
  $B0C8,$01 Return.

c $B0C9 Show High Scores
@ $B0C9 label=Show_HighScores
D $B0C9 Shows the five best scores for ten seconds, or until fire is pressed.
R $B0C9 O:F Carry flag set if the player wants to start a game
  $B0C9,$03 Call #R$858B.
  $B0CC,$05 Call #R$A423 with message #N$16 (the background).
  $B0D1,$05 Write #COLOUR$46 to *#R$80AC.
  $B0D6,$03 Point #REGhl at #R$8261.
  $B0D9,$02 Set a counter for #N$05 scores.
N $B0DB Each entry is the player's initials, followed by their score.
@ $B0DB label=Show_HighScores_Loop
  $B0DB,$01 Stash the counter on the stack.
  $B0DC,$03 Call #R$A401 to print the player's initials.
  $B0DF,$04 Move past the initials to the score.
  $B0E3,$03 Use #COLOUR$46 for the score.
  $B0E6,$05 Call #R$A43E, with a full stop in place of each leading zero.
  $B0EB,$03 Restore the counter from the stack, and loop back to #R$B0DB until
. all of the scores are printed.
N $B0EE Leave the scores on the screen for ten seconds, unless fire is
. pressed.
  $B0EE,$03 Set a counter for #N$01F4 frames.
N $B0F1 Check on every frame, so that the player can start straight away.
@ $B0F1 label=Show_HighScores_WaitLoop
  $B0F1,$01 Wait for the next frame.
  $B0F2,$05 Call #R$A748, keeping the counter.
  $B0F7,$01 Return if fire is being pressed.
  $B0F8,$05 Decrease the counter and loop back to #R$B0F1 until it's zero.
  $B0FD,$01 Return.

u $B0FE
D $B0FE A single return instruction.
C $B0FE,$01 Return.

c $B0FF Handler: End Of Play
@ $B0FF label=Handler_EndOfPlay
D $B0FF Decides what happens next, after the current player has stopped playing.
R $B0FF A The reason, from *#R$7F7D
R $B0FF O:F Carry flag set if the game is over
  $B0FF,$01 Stash the reason on the stack.
  $B100,$05 Call #R$A6AE to wait for #N$32 frames (one second).
  $B105,$03 Call #R$85AD.
  $B108,$02 Restore the reason from the stack, and count it from zero.
  $B10A,$06 Call #R$91E2 to run the routine from #R$B111.
  $B110,$01 Return.

b $B111 Jump Table: End Of Play
@ $B111 label=JumpTable_EndOfPlay
D $B111 The routine for each reason that play can stop.
W $B111,$02 The ship was destroyed.
W $B113,$02 The level is complete.
W $B115,$02 Reason #N($03), which isn't used.
W $B117,$02 The player quit.

c $B119 Handler: Lost Life
@ $B119 label=Handler_LostLife
D $B119 Takes away the player's weapons, and either moves on to the next life
. or ends the game.
R $B119 O:F Carry flag set if the game is over
  $B119,$04 Point #REGix at the current player's data.
  $B11D,$03 Count another life lost on this level.
  $B120,$07 Remove the player's special weapon and its strength.
  $B127,$03 Call #R$9C03 to reduce the player's laser power and speed.
  $B12A,$06 Jump to #R$B142 if the player has any lives left.
N $B130 This was the player's last life. If there's nobody else left to play,
. #R$B149 takes one more from this player, which makes it negative.
  $B130,$07 Call #R$A7F7 to check for a high score, keeping the player's data
. pointer.
  $B137,$03 Call #R$B149.
  $B13A,$07 Jump to #R$B147 if there aren't any lives left to use.
  $B141,$01 Return.
N $B142 This player can carry on, but in a two player game it might be the
. other player's turn.
@ $B142 label=Handler_LostLife_Continue
  $B142,$03 Call #R$B149.
  $B145,$01 Clear the carry flag, as the game isn't over.
  $B146,$01 Return.
N $B147 Nobody has any lives left.
@ $B147 label=Handler_LostLife_GameOver
  $B147,$01 Set the carry flag, as the game is over.
  $B148,$01 Return.

c $B149 Start Next Turn
@ $B149 label=Start_NextTurn
D $B149 Changes to the other player if they have any lives left, then takes a
. life from whoever is about to play.
R $B149 IX Pointer to the current player's data
R $B149 O:IX Pointer to the next player's data
  $B149,$06 Jump to #R$B170 if this is a one player game.
  $B14F,$04 Fetch the current player from *#R$7F98.
  $B153,$04 Point #REGiy at #R$7F9C.
  $B157,$03 Jump to #R$B15E if it was player 2's turn.
  $B15A,$04 Point #REGiy at #R$7FCC.
N $B15E The other player has been found, but they might have finished already.
@ $B15E label=Start_NextTurn_TestLives
  $B15E,$06 Jump to #R$B170 if the other player doesn't have any lives left.
  $B164,$04 Point #REGix at the other player's data (using the stack).
  $B168,$04 Write the pointer to *#R$7F99.
M $B16C,$04 Change *#R$7F98 between #N$01 and #N$02.
  $B16C,$01 Fetch the current player.
  $B16D,$02,b$01 Flip bits 0-1.
  $B16F,$01 Write it back.
N $B170 See #POKE(infinite_lives,Infinite Lives).
@ $B170 label=Start_NextTurn_TakeLife
  $B170,$03 Take one life from the player.
  $B173,$01 Return.

c $B174 Start Next Level
@ $B174 label=Start_NextLevel
D $B174 Moves the current player on to their next level, going back to the
. first one after the last.
  $B174,$06 Point #REGix at the current player's data (using the stack).
  $B17A,$04 Move to the next position in the level order.
  $B17E,$04 Jump to #R$B183 unless that was the last of the #N$0C levels.
  $B182,$01 Go back to the first level.
N $B183 The position is always from #N$00 to #N$0B here.
@ $B183 label=Start_NextLevel_Load
  $B183,$03 Store the new position.
  $B186,$03 Call #R$B062.
  $B189,$01 Return.

c $B18A Quit Game
@ $B18A label=Quit_Game
D $B18A Abandons the game and goes straight back to the title screen.
  $B18A,$01 Disable interrupts.
  $B18B,$06 Point the interrupts at #R$A9E4.
  $B191,$03 Reset the stack pointer, as this doesn't return to the routine which
. called it.
  $B194,$03 Jump to #R$B203.

c $B197 Pause Game
@ $B197 label=Pause_Game
D $B197 Stops everything until the player presses fire to carry on, or "Q" to
. quit.
  $B197,$03 Call #R$ABF0.
N $B19A The game stays paused until the player chooses what to do.
@ $B19A label=Pause_Game_Loop
  $B19A,$03 Set a delay counter.
N $B19D This slows down how often the keys are read.
@ $B19D label=Pause_Game_Delay
  $B19D,$05 Decrease the delay counter and loop back to #R$B19D until it's zero.
  $B1A2,$04 Call #R$A748, and return if fire is being pressed.
  $B1A6,$04 Read from the keyboard;
. #TABLE(default,centre,centre,centre,centre,centre,centre)
. { =h,r2 Port Number | =h,c5 Bit }
. { =h 0 | =h 1 | =h 2 | =h 3 | =h 4 }
. { #N$FB | Q | W | E | R | T }
. TABLE#
  $B1AA,$04 Jump back to #R$B19A unless "Q" is being pressed.
  $B1AE,$05 Write #N$04 to *#R$7F7C, as the player quit.
  $B1B3,$01 Return.

c $B1B4 Play Game
@ $B1B4 label=Play_Game
D $B1B4 Hands over to the interrupt routine at #R$A9ED, which runs the game
. itself. This just does the waiting tasks until play stops.
R $B1B4 O:A The reason that play stopped, from *#R$7F7D
  $B1B4,$05 Write #N$C8 to *#R$7F6A.
  $B1B9,$05 Write #N$08 to *#R$7F6B.
  $B1BE,$06 Clear *#R$81C5, and allow every task in *#R$81C6.
  $B1C4,$05 Set bit 2 of *#R$81C5, to show the selected power-up.
  $B1C9,$13 Clear *#R$7F65, *#R$7F64, *#R$7F97, *#R$7F7C, *#R$7F7D and *#R$974C.
N $B1DC Change the interrupts straight after one has happened, so that the
. game starts on a whole frame.
  $B1DC,$03 Wait for the next frame, then disable interrupts.
  $B1DF,$06 Point the interrupts at #R$A9ED.
  $B1E5,$01 Enable interrupts.
N $B1E6 The interrupts are running the game now, so this only has to do the
. waiting tasks.
@ $B1E6 label=Play_Game_Loop
  $B1E6,$03 Call #R$AC07.
  $B1E9,$06 Jump to #R$B1F1 if *#R$7F7D shows that play has stopped.
  $B1EF,$02 Jump to #R$B1E6.
N $B1F1 Play has stopped, so take control back from the interrupt routine.
@ $B1F1 label=Play_Game_Stop
  $B1F1,$01 Disable interrupts.
  $B1F2,$06 Point the interrupts at #R$A9E4.
  $B1F8,$01 Enable interrupts.
  $B1F9,$03 Call #R$A98D.
  $B1FC,$03 Fetch the reason from *#R$7F7D.
  $B1FF,$01 Return.

c $B200 Main Loop
@ $B200 label=Main_Loop
D $B200 Alternates between the title screen and the high scores until the
. player starts a game, then plays it.
  $B200,$03 Call #R$AFB0.
N $B203 Each screen returns with the carry flag set if the player wants to
. start.
@ $B203 label=Main_Loop_Title
  $B203,$01 Clear the carry flag.
  $B204,$03 Call #R$B095.
  $B207,$03 Call #R$B0C9 if the player hasn't started a game.
  $B20A,$02 Jump back to #R$B203 if they still haven't.
  $B20C,$03 Call #R$AFB7.
N $B20F Each time round this loop is one life, or one level if the player
. completes it.
@ $B20F label=Main_Loop_Life
  $B20F,$03 Call #R$B023.
  $B212,$03 Call #R$B1B4.
  $B215,$03 Call #R$B0FF.
  $B218,$02 Jump back to #R$B20F unless the game is over.
  $B21A,$02 Jump to #R$B203.

c $B21C Reset Ship
@ $B21C label=Reset_Ship
D $B21C Puts the ship at its starting position, and sets up the special weapon
. if the player still has one.
  $B21C,$04 Point #REGiy at #R$F36C.
  $B220,$08 Set the horizontal position to #N$1400.
  $B228,$08 Set the vertical position to #N$0800.
  $B230,$04 Make the ship active.
  $B234,$04 Write #COLOUR$68 to the ship's colour.
  $B238,$0A Set the horizontal acceleration to #N($20), and the vertical
. acceleration to #N$40.
  $B242,$08 Make #R$F600 (the corner markers) inactive.
  $B24A,$04 Write #N$00 to *#R$80BF.
N $B24E Fill the whole trail with the starting position. The stack is the
. quickest way to do this, but an interrupt would overwrite it.
  $B24E,$01 Disable interrupts.
  $B24F,$04 Store the stack pointer in the instruction which restores it at
. #R$B262.
  $B253,$03 Point the stack pointer at the end of #R$80C0.
  $B256,$06 Load the starting position into #REGhl and #REGde.
  $B25C,$02 Set a counter for #N$08 positions.
N $B25E All of the trail positions are the same to begin with.
@ $B25E label=Reset_Ship_TrailLoop
  $B25E,$04 Write the position, and loop back to #R$B25E until the trail is
. full.
N $B262 The whole trail is at the ship's starting position.
@ $B262 label=Reset_Ship_RestoreStack
  $B262,$03 Restore the stack pointer. The value is written here by the
. instruction at #R$B24F.
  $B265,$01 Enable interrupts.
  $B266,$08 Make #R$F5D4 inactive.
  $B26E,$08 Make #R$F5A8 inactive.
  $B276,$04 Point #REGix at the current player's data.
  $B27A,$06 Return if the player doesn't have a special weapon.
N $B280 The routines which give the player a special weapon also set it up, so
. run the right one again.
  $B280,$04 Remove the special weapon.
  $B284,$06 Call #R$91E2 to run the routine from #R$80F0.
  $B28A,$01 Return.

c $B28B Reset Enemies
@ $B28B label=Reset_Enemies
D $B28B Clears all of the enemies, then everything they've fired.
  $B28B,$02 Set a counter for #N$05 enemies.
  $B28D,$04 Point #REGiy at #R$F398.
N $B291 None of the enemies should be left over from the last life.
@ $B291 label=Reset_Enemies_Loop
  $B291,$01 Stash the counter on the stack.
  $B292,$04 Make the enemy inactive.
  $B296,$08 Write #N$E0 and #N$80 to its values at offsets #N$26 and #N$27.
  $B29E,$05 Move to the next enemy.
  $B2A3,$03 Restore the counter from the stack, and loop back to #R$B291 until
. it's zero.
  $B2A6,$03 Call #R$B2AA.
  $B2A9,$01 Return.

c $B2AA Reset Enemy Shots
@ $B2AA label=Reset_EnemyShots
D $B2AA Clears everything which the enemies have fired.
  $B2AA,$02 Set a counter for #N$03 shots.
  $B2AC,$04 Point #REGiy at #R$F474.
N $B2B0 All of the enemy shots start out the same.
@ $B2B0 label=Reset_EnemyShots_Loop
  $B2B0,$01 Stash the counter on the stack.
  $B2B1,$04 Write #COLOUR$48 to the shot's colour.
  $B2B5,$04 Set the object type to #N$05.
  $B2B9,$04 Make the shot inactive.
  $B2BD,$09 Point its target at #R$F36C (the ship).
  $B2C6,$05 Move to the next shot.
  $B2CB,$03 Restore the counter from the stack, and loop back to #R$B2B0 until
. it's zero.
  $B2CE,$01 Return.

c $B2CF Reset Laser Shots
@ $B2CF label=Reset_LaserShots
D $B2CF Clears everything which the player has fired with the laser.
  $B2CF,$05 Write #N$04 to *#R$80BA.
  $B2D4,$02 Set a counter for #N$04 shots.
  $B2D6,$04 Point #REGiy at #R$F4F8.
N $B2DA All of the laser shots start out the same.
@ $B2DA label=Reset_LaserShots_Loop
  $B2DA,$01 Stash the counter on the stack.
  $B2DB,$04 Draw only the first character row of the shot.
  $B2DF,$04 Write #COLOUR$78 to the shot's colour.
  $B2E3,$04 Make the shot inactive.
  $B2E7,$05 Move to the next shot.
  $B2EC,$03 Restore the counter from the stack, and loop back to #R$B2DA until
. it's zero.
  $B2EF,$01 Return.

c $B2F0 Request Sound
@ $B2F0 label=Request_Sound
D $B2F0 Starts a sound effect, unless a more important one is already playing.
R $B2F0 A Sound number, or #N$00 to stop the sound
  $B2F0,$01 Stash #REGhl on the stack.
  $B2F1,$06 Jump to #R$B2F9 unless the sound should stop.
  $B2F7,$02 Use a silent sound, which is more important than any of the others.
N $B2F9 Sounds with a higher number are more important.
@ $B2F9 label=Request_Sound_TestCurrent
  $B2F9,$03 Jump to #R$B30A if it has a lower number than *#R$7F97.
  $B2FC,$01 Make this the current sound.
  $B2FD,$05 Write #N$80 to *#R$7F96, which makes #R$B30C start again.
  $B302,$05 Set bit 0 of *#R$81C5, to play the sound.
  $B307,$03 Write #N$80 to *#R$7F96 again.
N $B30A This leaves the current sound alone if it was more important.
@ $B30A label=Request_Sound_Return
  $B30A,$01 Restore #REGhl from the stack.
  $B30B,$01 Return.

c $B30C Play Sound
@ $B30C label=Play_Sound
D $B30C Plays the current sound effect from #R$7E5A until it finishes, or
. something more important needs doing. The interrupts carry on running the
. game, and are used to time the sound.
  $B30C,$03 Fetch *#R$7F97.
  $B30F,$02,b$01 Keep only bits 0-4, for the sound number.
  $B311,$03 Jump to #R$B441 if there isn't a sound.
  $B314,$0B Point #REGhl at the sound in #R$7E5A.
  $B31F,$08 Copy the first seven bytes to #R$7F8A.
  $B327,$01 Fetch the last byte, with the lengths.
  $B328,$02,b$01 Keep only bits 0-3.
  $B32A,$02 Store the length for the first pitch.
  $B32C,$06 Store the length for the second pitch.
  $B332,$04 Fetch the flags from *#R$7F90.
  $B336,$0C Start with both pitches from the sound.
  $B342,$06 Set *#R$7F95 to the length of the first section.
N $B348 If bit 7 of the flags is set, the two pitches are used together, with
. one for each half of the wave. Otherwise, only one of them is used at a time.
  $B348,$0A Use the first pitch for both halves of the wave, and jump to #R$B355
. if the pitches aren't used together.
  $B352,$03 Use the second pitch for the other half.
N $B355 The first section always starts with the first pitch.
@ $B355 label=Play_Sound_Start
  $B355,$03 Show that this is the first pitch.
N $B358 The same sound carries on until the next interrupt.
@ $B358 label=Play_Sound_WaveLoop
  $B358,$03 Set a counter for the two halves of the wave.
  $B35B,$02 Turn the speaker on for the first half.
N $B35D This runs twice, once with the speaker on and once with it off.
@ $B35D label=Play_Sound_HalfWave
  $B35D,$03 Fetch the pitch, and set the speaker.
N $B360 The pitch is how long to wait, so a lower number makes a higher sound.
@ $B360 label=Play_Sound_DelayLoop
  $B360,$05 Decrease the pitch and loop back to #R$B360 until it's zero.
  $B365,$03 Swap the pitches, and turn the speaker off for the second half.
  $B368,$03 Loop back to #R$B35D for the second half.
  $B36B,$07 Jump back to #R$B358 until *#R$7F96 shows that there's been an
. interrupt.
N $B372 Give the other tasks a chance to run.
  $B372,$0B Call #R$AC07, keeping all of the registers.
  $B37D,$03 Jump to #R$B441 to stop the sound if there was a task to run.
  $B380,$06 Fetch *#R$7F96, and clear it.
  $B386,$04 Jump back to #R$B30C if a new sound has been requested.
  $B38A,$04 Jump to #R$B39E if the pitches aren't used together.
  $B38E,$08 Change the first pitch.
  $B396,$06 Change the second pitch.
  $B39C,$02 Jump to #R$B3B0.
N $B39E Only change the pitch which is being used.
@ $B39E label=Play_Sound_ChangeOnePitch
  $B39E,$0A Jump to #R$B3AE if it's the first pitch.
  $B3A8,$06 Use the second pitch instead.
N $B3AE One of the two pitches has been chosen.
@ $B3AE label=Play_Sound_StorePitch
  $B3AE,$02 Change the pitch.
N $B3B0 The pitches have been changed for this frame.
@ $B3B0 label=Play_Sound_TestSection
  $B3B0,$06 Take one from *#R$7F95, and jump back to #R$B358 if there's more of
. this section.
  $B3B6,$07 Take one from *#R$7F8F, and jump to #R$B441 if that was the last
. one.
N $B3BD Get ready for the next section.
  $B3BD,$04 Fetch *#R$7F8E.
  $B3C1,$06 Add it to *#R$7F8B.
  $B3C7,$06 Add it to *#R$7F8D.
  $B3CD,$04 Jump to #R$B3D9 unless bit 5 of the flags is set.
  $B3D1,$06 Make the sections with the first pitch one frame shorter, and jump
. to #R$B3D9 if there's anything left.
  $B3D7,$02 Use at least one frame.
N $B3D9 The section lengths are ready, so see which way each pitch should go.
@ $B3D9 label=Play_Sound_TestFirstReverse
  $B3D9,$04 Jump to #R$B3EC unless bit 3 of the flags is set.
  $B3DD,$08 Jump to #R$B3EC if the pitches aren't used together, and it's the
. second pitch.
N $B3E5 This makes the pitch go up and down in turn.
@ $B3E5 label=Play_Sound_ReverseFirst
  $B3E5,$07 Reverse the change to the first pitch.
N $B3EC The second pitch has its own flag, so they don't have to do the same
. thing.
@ $B3EC label=Play_Sound_TestSecondReverse
  $B3EC,$04 Jump to #R$B3FF unless bit 4 of the flags is set.
  $B3F0,$08 Jump to #R$B3FF if the pitches aren't used together, and it's the
. first pitch.
N $B3F8 This makes the pitch go up and down in turn.
@ $B3F8 label=Play_Sound_ReverseSecond
  $B3F8,$07 Reverse the change to the second pitch.
N $B3FF Without this, the pitch carries on from where the last section finished.
@ $B3FF label=Play_Sound_TestReset
  $B3FF,$04 Jump to #R$B40F unless bit 6 of the flags is set.
  $B403,$0C Go back to the original pitches.
N $B40F The changes are finished, so set up the next section.
@ $B40F label=Play_Sound_ChoosePitch
  $B40F,$0B Start with the first pitch and its length.
  $B41A,$04 Jump to #R$B43B if the pitches are used together.
N $B41E Bits 0-2 of the flags choose which pitch to use. Bit 0 is for when
. there's an even number of sections left, bit 2 is for the last one and bit 1
. is for the others.
  $B41E,$04 Fetch *#R$7F8F and the flags.
  $B422,$04 Jump to #R$B42C if there's an even number left.
  $B426,$02 Jump to #R$B42A unless this is the last one.
  $B428,$02 Move past bit 0.
N $B42A The right bit is found by moving the others out of the way.
@ $B42A label=Play_Sound_NextFlag
  $B42A,$02 Move to the next bit.
N $B42C The bit for this section is now at the end.
@ $B42C label=Play_Sound_TestPitch
  $B42C,$08 Jump to #R$B438 with the length for the first pitch if the bit is
. set.
  $B434,$04 Use the second pitch and its length.
N $B438 One pitch has been chosen.
@ $B438 label=Play_Sound_SetPitch
  $B438,$03 Use the same pitch for both halves of the wave.
N $B43B The length and the pitches are ready.
@ $B43B label=Play_Sound_StartSection
  $B43B,$03 Write the length to *#R$7F95.
  $B43E,$03 Jump to #R$B358.
N $B441 The sound has finished.
@ $B441 label=Play_Sound_Finish
  $B441,$04 Write #N$00 to *#R$7F97.
  $B445,$01 Return.

c $B446 Play Title Music
@ $B446 label=Play_TitleMusic
D $B446 Plays the music for the title screen, with two notes at once. It stops
. early if the player presses fire or any key from "1" to "5".
N $B446 #HTML(#AUDIO0(title-music.wav)(#INCLUDE(TitleMusic)))
  $B446,$01 Disable interrupts, as they would spoil the sound.
  $B447,$03 Point #REGhl at #R$FF1C.
  $B44A,$02 Set a counter for #N$07 phrases.
N $B44C Phrases can be used more than once, so the music is a list of their
. addresses.
@ $B44C label=Play_TitleMusic_Phrase
  $B44C,$04 Fetch the address of the next phrase.
N $B450 The player can stop the music before any of its notes.
@ $B450 label=Play_TitleMusic_Loop
  $B450,$05 Call #R$A748, using the shadow registers to protect the music
. pointers.
  $B455,$02 Jump to #R$B4A7 if fire is being pressed.
  $B457,$04 Read from the keyboard;
. #TABLE(default,centre,centre,centre,centre,centre,centre)
. { =h,r2 Port Number | =h,c5 Bit }
. { =h 0 | =h 1 | =h 2 | =h 3 | =h 4 }
. { #N$F7 | 1 | 2 | 3 | 4 | 5 }
. TABLE#
  $B45B,$01 Flip the bits, so that they're set for keys which are being pressed.
  $B45C,$02,b$01 Keep only bits 0-4.
  $B45E,$02 Jump to #R$B4A7 if any of the keys are being pressed.
N $B460 A length can come before any note, so there might be more than one
. byte to read.
@ $B460 label=Play_TitleMusic_Next
  $B460,$05 Jump to #R$B4A5 if this is the end of the phrase.
  $B465,$01 Move to the next byte of the phrase.
  $B466,$04 Jump to #R$B473 if this is a note.
N $B46A Anything from #N$C0 upwards sets the length of the notes which follow.
  $B46A,$07 Write the lower half of the byte multiplied by #N$10 to *#R$B4AE.
  $B471,$02 Jump to #R$B460.
N $B473 Play one note. The two sounds have slightly different pitches, which
. makes it sound fuller.
@ $B473 label=Play_TitleMusic_Note
  $B473,$03 Stash the phrase list pointer, phrase pointer and phrase counter on
. the stack.
  $B476,$08 Look up the pitch of the note from #R$FF01.
  $B47E,$02 Make the second pitch one lower than the first.
  $B480,$04 Load the length of the note from *#R$B4AD.
  $B484,$02 Set the counter for the first pitch, and start with the speaker off.
N $B486 Both pitches are counted on every pass, until the note is finished.
@ $B486 label=Play_TitleMusic_NoteLoop
  $B486,$03 Decrease the first pitch counter, and jump to #R$B48C unless it's
. zero.
  $B489,$02,b$01 Set bit 4, for the speaker.
  $B48B,$01 Reset the first pitch counter.
N $B48C The two pitches are counted separately, which is how both can be heard.
@ $B48C label=Play_TitleMusic_SecondPitch
  $B48C,$03 Decrease the second pitch counter, and jump to #R$B492 unless it's
. zero.
  $B48F,$02,b$01 Set bit 4, for the speaker.
  $B491,$01 Reset the second pitch counter.
N $B492 Either pitch can set the bit for the speaker.
@ $B492 label=Play_TitleMusic_Speaker
  $B492,$02 Add #N($08), which carries into bit 4 if bit 3 was already set.
  $B494,$02,b$01 Keep only bit 4.
  $B496,$02 Send it to the speaker.
  $B498,$02 Move the bit down, so that each click lasts for two passes.
  $B49A,$06 Decrease the length and loop back to #R$B486 until it's zero.
  $B4A0,$03 Restore the phrase counter, phrase pointer and phrase list pointer
. from the stack.
  $B4A3,$02 Jump to #R$B450.
N $B4A5 The phrase has ended.
@ $B4A5 label=Play_TitleMusic_NextPhrase
  $B4A5,$02 Decrease the phrase counter and loop back to #R$B44C until the music
. has finished.
N $B4A7 The music has either finished or been stopped.
@ $B4A7 label=Play_TitleMusic_Finish
  $B4A7,$01 Enable interrupts.
  $B4A8,$01 Return.

u $B4A9
D $B4A9 Clears the carry flag.
C $B4A9,$01 Clear the carry flag.
C $B4AA,$01 Return.

u $B4AB
  $B4AB,$02

g $B4AD Title Music Note Length
@ $B4AD label=TitleMusic_NoteLength
D $B4AD How long each note lasts. Only the high byte ever changes.
  $B4AD,$01
@ $B4AE label=TitleMusic_NoteLength_High
  $B4AE,$01

b $B4AF Graphics: Power-Up Icons
@ $B4AF label=Graphics_PowerUpIcons
D $B4AF The icons on the status panel, for the selected power-up.
N $B4AF Speed.
  $B4AF,$20,$08 #UDGARRAY$02,$46,$04($B4AF-$B4C7-$08)(power-up-icon-1)
N $B4CF Laser power.
  $B4CF,$20,$08 #UDGARRAY$02,$46,$04($B4CF-$B4E7-$08)(power-up-icon-2)
N $B4EF Bombs.
  $B4EF,$20,$08 #UDGARRAY$02,$46,$04($B4EF-$B507-$08)(power-up-icon-3)
N $B50F Homing missiles.
  $B50F,$20,$08 #UDGARRAY$02,$46,$04($B50F-$B527-$08)(power-up-icon-4)
N $B52F Seeker missile.
  $B52F,$20,$08 #UDGARRAY$02,$46,$04($B52F-$B547-$08)(power-up-icon-5)

b $B54F Graphics: Special Characters
@ $B54F label=Graphics_SpecialCharacters
D $B54F The game's own characters, numbered from #N$80 so that #R$A321 can
. print them. They're used for the logos on the title screen.
  $B54F,$08 #N((#PC-$B54F)/$08+$80): #UDG(#PC)
L $B54F,$08,$36

c $B6FF Initialise Data
@ $B6FF label=Initialise_Data
D $B6FF Moves some of the data into place, and inverts some of the graphics.
  $B6FF,$01 Disable interrupts, as the data goes over the system variables.
  $B700,$03 Set the stack pointer to just below where the data will go.
  $B703,$0B Copy the data from #R$BC00 to #R$5C00.
  $B70E,$06 Point #REGhl at #R$E000, and set a counter for #N$0748 bytes.
N $B714 Sprites are drawn from inverted graphics, but these are stored normally.
@ $B714 label=Initialise_Data_InvertLoop
  $B714,$03 Invert the byte.
  $B717,$01 Move to the next byte.
  $B718,$05 Decrease the counter and loop back to #R$B714 until it's zero.
  $B71D,$06 Point #REGhl at #R$F048, and set a counter for #N($00C0,$04,$04)
. bytes.
N $B723 The power-up is stored separately, but has to be inverted as well.
@ $B723 label=Initialise_Data_SecondInvertLoop
  $B723,$03 Invert the byte.
  $B726,$01 Move to the next byte.
  $B727,$05 Decrease the counter and loop back to #R$B723 until it's zero.
  $B72C,$03 Jump to #R$B200.

g $B72F Landscape Map
@ $B72F label=LandscapeMap
D $B72F Most of the landscape map, which runs from #R$B6FF(#N$B700) to
. #R$BC00(#N$BFFF). Each page holds two rows, with #N$40 colours and #N$40 tile
. numbers for each one. #R$8C3B clears it, and #R$8DCA draws the landscape into
. it.
  $B72F,$04D1

b $BC00 Graphics: Landscape Tiles
@ $BC00 label=Graphics_LandscapeTiles
D $BC00 The tiles for the landscape, which #R$B6FF moves to #R$5C00. They're
. stored as the first line of every tile, then the second line of every tile and
. so on. The last #N$24 are for the second large enemy.
N $BC00 #UDGARRAY$20,$47,$02,$0100($BC00-$BCFF-$01)(landscape-tiles)
N $BC00 The second large enemy.
. #LET(a$=$C800;$C800;$C800;$C800;$BCEC;$BCF2;$C800;$C800;$C800)
. #LET(b$=$C800;$C800;$BCE2;$BCE7;$BCED;$BCF3;$BCF8;$BCFC;$C800)
. #LET(c$=$BCDC;$BCDF;$BCE3;$BCE8;$BCEE;$BCF4;$BCF9;$BCFD;$C800)
. #LET(d$=$BCDD;$BCE0;$BCE4;$BCE9;$BCEF;$BCF5;$BCFA;$BCFE;$C800)
. #LET(e$=$C800;$C800;$BCE5;$BCEA;$BCF0;$BCF6;$BCFB;$BCFF;$C800)
. #LET(f$=$BCDE;$BCE1;$BCE6;$BCEB;$BCF1;$BCF7;$C800;$C800;$C800)
. #LET(g$=$C800;$C800;$C800;$C800;$C800;$C800;$C800;$C800;$C800)
. #LET(h$=#FORMAT0({a$};{b$};{c$};{d$};{e$};{f$};{g$}))
. #UDGARRAY#($09,$47,$04,$0100(#FORMAT0({h$})))(large-enemy-2)
  $BC00,$0800,$20

b $C400 Graphics: Enemies
@ $C400 label=Graphics_Enemies
D $C400 The tiles for each enemy, which #R$B6FF moves to #R$6400. They go down
. each column in turn. There's one for each entry in #R$6A65, shown here in its
. own colour.
  $C400,$20,$08
. #UDGARRAY$02,$05,$04($C400-$C410-$10;$C408-$C418-$10)(enemy-0)
  $C420,$20,$08
. #UDGARRAY$02,$07,$04($C420-$C430-$10;$C428-$C438-$10)(enemy-1)
  $C440,$20,$08
. #UDGARRAY$02,$43,$04($C440-$C450-$10;$C448-$C458-$10)(enemy-2)
  $C460,$20,$08
. #UDGARRAY$02,$42,$04($C460-$C470-$10;$C468-$C478-$10)(enemy-3)
  $C480,$20,$08
. #UDGARRAY$02,$43,$04($C480-$C490-$10;$C488-$C498-$10)(enemy-4)
  $C4A0,$20,$08
. #UDGARRAY$02,$05,$04($C4A0-$C4B0-$10;$C4A8-$C4B8-$10)(enemy-5)
  $C4C0,$20,$08
. #UDGARRAY$02,$42,$04($C4C0-$C4D0-$10;$C4C8-$C4D8-$10)(enemy-6)
  $C4E0,$20,$08
. #UDGARRAY$02,$44,$04($C4E0-$C4F0-$10;$C4E8-$C4F8-$10)(enemy-7)
  $C500,$20,$08
. #UDGARRAY$02,$43,$04($C500-$C510-$10;$C508-$C518-$10)(enemy-8)
  $C520,$20,$08
. #UDGARRAY$02,$07,$04($C520-$C530-$10;$C528-$C538-$10)(enemy-9)
  $C540,$20,$08
. #UDGARRAY$02,$06,$04($C540-$C550-$10;$C548-$C558-$10)(enemy-10)
  $C560,$20,$08
. #UDGARRAY$02,$07,$04($C560-$C570-$10;$C568-$C578-$10)(enemy-11)
  $C580,$20,$08
. #UDGARRAY$02,$06,$04($C580-$C590-$10;$C588-$C598-$10)(enemy-12)
  $C5A0,$20,$08
. #UDGARRAY$02,$07,$04($C5A0-$C5B0-$10;$C5A8-$C5B8-$10)(enemy-13)
  $C5C0,$20,$08
. #UDGARRAY$02,$06,$04($C5C0-$C5D0-$10;$C5C8-$C5D8-$10)(enemy-14)
  $C5E0,$20,$08
. #UDGARRAY$02,$47,$04($C5E0-$C5F0-$10;$C5E8-$C5F8-$10)(enemy-15)
N $C600 There isn't an enemy here, only a pattern of crosses which is never
. used.
  $C600,$20,$08
. #UDGARRAY$02,$47,$04($C600-$C610-$10;$C608-$C618-$10)(enemy-unused)
N $C620 The wide enemies.
  $C620,$30,$08
. #UDGARRAY$03,$05,$04($C620-$C640-$10;$C628-$C648-$10)(enemy-16)
  $C650,$30,$08
. #UDGARRAY$03,$42,$04($C650-$C670-$10;$C658-$C678-$10)(enemy-17)
  $C680,$30,$08
. #UDGARRAY$03,$43,$04($C680-$C6A0-$10;$C688-$C6A8-$10)(enemy-18)
  $C6B0,$30,$08
. #UDGARRAY$03,$42,$04($C6B0-$C6D0-$10;$C6B8-$C6D8-$10)(enemy-19)

b $C6E0 Graphics: Large Enemy
@ $C6E0 label=Graphics_LargeEnemy
D $C6E0 The tiles for the first large enemy. #R$8098 says where each of them
. goes, so that empty ones don't have to be stored.
N $C6E0 The whole enemy.
. #LET(a$=$E000;$E000;$E000;$E000;$C758;$C788;$C7B8;$C7E0;$E000)
. #LET(b$=$E000;$C6F0;$C708;$C730;$C760;$C790;$C7C0;$C7E8;$E000)
. #LET(c$=$C6E0;$C6F8;$C710;$C738;$C768;$C798;$C7C8;$C7F0;$E000)
. #LET(d$=$C6E8;$C700;$C718;$C740;$C770;$C7A0;$C7D0;$C7F8;$E000)
. #LET(e$=$E000;$E000;$C720;$C748;$C778;$C7A8;$C7D8;$E000;$E000)
. #LET(f$=$E000;$E000;$C728;$C750;$C780;$C7B0;$E000;$E000;$E000)
. #LET(g$=$E000;$E000;$E000;$E000;$E000;$E000;$E000;$E000;$E000)
. #LET(h$=#FORMAT0({a$};{b$};{c$};{d$};{e$};{f$};{g$}))
. #UDGARRAY#($09,$47,$04(#FORMAT0({h$})))(large-enemy-1)
  $C6E0,$08 #UDG(#PC)
L $C6E0,$08,$24,$02

g $C800 Scrolling Tiles
@ $C800 label=ScrollingTiles
D $C800 Most of the tiles made by #R$89C9, which run from #R$BC00(#N$C000) to
. the end of this block. Each tile has a copy for each of its four positions.
. #R$8F0C uses the first half for the large enemies, once #R$AEE3 has stopped
. the landscape from being drawn.
  $C800,$1800

b $E000 Graphics: Ship
@ $E000 label=Graphics_Ship
D $E000 The ship, at each of its eight pixel positions. The empty bytes before
. it are needed to draw it between two character rows. #R$B6FF inverts the
. graphics.
  $E000,$08
  $E008,$48,$18
. #UDGARRAY$03,$46,$04($E008-$E038-$18;$E010-$E040-$18;$E018-$E048-$18)(ship-1)
  $E050,$48,$18
. #UDGARRAY$03,$46,$04($E050-$E080-$18;$E058-$E088-$18;$E060-$E090-$18)(ship-2)
  $E098,$48,$18
. #UDGARRAY$03,$46,$04($E098-$E0C8-$18;$E0A0-$E0D0-$18;$E0A8-$E0D8-$18)(ship-3)
  $E0E0,$48,$18
. #UDGARRAY$03,$46,$04($E0E0-$E110-$18;$E0E8-$E118-$18;$E0F0-$E120-$18)(ship-4)
  $E128,$48,$18
. #UDGARRAY$03,$46,$04($E128-$E158-$18;$E130-$E160-$18;$E138-$E168-$18)(ship-5)
  $E170,$48,$18
. #UDGARRAY$03,$46,$04($E170-$E1A0-$18;$E178-$E1A8-$18;$E180-$E1B0-$18)(ship-6)
  $E1B8,$48,$18
. #UDGARRAY$03,$46,$04($E1B8-$E1E8-$18;$E1C0-$E1F0-$18;$E1C8-$E1F8-$18)(ship-7)
  $E200,$48,$18
. #UDGARRAY$03,$46,$04($E200-$E230-$18;$E208-$E238-$18;$E210-$E240-$18)(ship-8)

b $E248 Graphics: Corner Markers
@ $E248 label=Graphics_CornerMarkers
D $E248 The corner markers which are used to aim the homing missiles, at each
. of their eight pixel positions.
  $E248,$48,$18
. #UDGARRAY$03,$47,$04($E248-$E278-$18;$E250-$E280-$18;$E258-$E288-$18)(mark-1)
  $E290,$48,$18
. #UDGARRAY$03,$47,$04($E290-$E2C0-$18;$E298-$E2C8-$18;$E2A0-$E2D0-$18)(mark-2)
  $E2D8,$48,$18
. #UDGARRAY$03,$47,$04($E2D8-$E308-$18;$E2E0-$E310-$18;$E2E8-$E318-$18)(mark-3)
  $E320,$48,$18
. #UDGARRAY$03,$47,$04($E320-$E350-$18;$E328-$E358-$18;$E330-$E360-$18)(mark-4)
  $E368,$48,$18
. #UDGARRAY$03,$47,$04($E368-$E398-$18;$E370-$E3A0-$18;$E378-$E3A8-$18)(mark-5)
  $E3B0,$48,$18
. #UDGARRAY$03,$47,$04($E3B0-$E3E0-$18;$E3B8-$E3E8-$18;$E3C0-$E3F0-$18)(mark-6)
  $E3F8,$48,$18
. #UDGARRAY$03,$47,$04($E3F8-$E428-$18;$E400-$E430-$18;$E408-$E438-$18)(mark-7)
  $E440,$48,$18
. #UDGARRAY$03,$47,$04($E440-$E470-$18;$E448-$E478-$18;$E450-$E480-$18)(mark-8)

b $E488 Graphics: Explosion
@ $E488 label=Graphics_Explosion
D $E488 The eight frames of an explosion.
  $E488,$30,$18
. #UDGARRAY$02,$47,$04($E488-$E4A0-$18;$E490-$E4A8-$18;$E498-$E4B0-$18)(blast-1)
  $E4B8,$30,$18
. #UDGARRAY$02,$47,$04($E4B8-$E4D0-$18;$E4C0-$E4D8-$18;$E4C8-$E4E0-$18)(blast-2)
  $E4E8,$30,$18
. #UDGARRAY$02,$47,$04($E4E8-$E500-$18;$E4F0-$E508-$18;$E4F8-$E510-$18)(blast-3)
  $E518,$30,$18
. #UDGARRAY$02,$47,$04($E518-$E530-$18;$E520-$E538-$18;$E528-$E540-$18)(blast-4)
  $E548,$30,$18
. #UDGARRAY$02,$47,$04($E548-$E560-$18;$E550-$E568-$18;$E558-$E570-$18)(blast-5)
  $E578,$30,$18
. #UDGARRAY$02,$47,$04($E578-$E590-$18;$E580-$E598-$18;$E588-$E5A0-$18)(blast-6)
  $E5A8,$30,$18
. #UDGARRAY$02,$47,$04($E5A8-$E5C0-$18;$E5B0-$E5C8-$18;$E5B8-$E5D0-$18)(blast-7)
  $E5D8,$30,$18
. #UDGARRAY$02,$47,$04($E5D8-$E5F0-$18;$E5E0-$E5F8-$18;$E5E8-$E600-$18)(blast-8)

b $E608 Graphics: Laser Shot
@ $E608 label=Graphics_LaserShot
D $E608 A shot from the ship's laser, at each of its four pixel positions.
  $E608,$10,$08
. #UDGARRAY$02,$47,$04($E608-$E610-$08)(laser-shot-1)
  $E618,$10,$08
. #UDGARRAY$02,$47,$04($E618-$E620-$08)(laser-shot-2)
  $E628,$10,$08
. #UDGARRAY$02,$47,$04($E628-$E630-$08)(laser-shot-3)
  $E638,$10,$08
. #UDGARRAY$02,$47,$04($E638-$E640-$08)(laser-shot-4)

b $E648 Graphics: Round Shot
@ $E648 label=Graphics_RoundShot
D $E648 A shot from an enemy or a special weapon, at each of its eight pixel
. positions.
  $E648,$20,$10
. #UDGARRAY$02,$47,$04($E648-$E658-$10;$E650-$E660-$10)(round-shot-1)
  $E668,$20,$10
. #UDGARRAY$02,$47,$04($E668-$E678-$10;$E670-$E680-$10)(round-shot-2)
  $E688,$20,$10
. #UDGARRAY$02,$47,$04($E688-$E698-$10;$E690-$E6A0-$10)(round-shot-3)
  $E6A8,$20,$10
. #UDGARRAY$02,$47,$04($E6A8-$E6B8-$10;$E6B0-$E6C0-$10)(round-shot-4)
  $E6C8,$20,$10
. #UDGARRAY$02,$47,$04($E6C8-$E6D8-$10;$E6D0-$E6E0-$10)(round-shot-5)
  $E6E8,$20,$10
. #UDGARRAY$02,$47,$04($E6E8-$E6F8-$10;$E6F0-$E700-$10)(round-shot-6)
  $E708,$20,$10
. #UDGARRAY$02,$47,$04($E708-$E718-$10;$E710-$E720-$10)(round-shot-7)
  $E728,$20,$10
. #UDGARRAY$02,$47,$04($E728-$E738-$10;$E730-$E740-$10)(round-shot-8)

b $E748 Graphics: Status Panel
@ $E748 label=Graphics_StatusPanel
D $E748 The bottom third of the screen, followed by the colours for the last
. five rows. #R$ACA6 uses this memory for enemy graphics during play, so #R$A98D
. puts the panel back afterwards.
N $E748 #SCR$02,$00,$13,$20,$05,$D748,$ECE8(status-panel)
  $E748,$0800,$20 Pixels.
  $EF48,$A0,$20 Attributes.

g $EFE8 Enemy Sprite Buffer
@ $EFE8 label=EnemySpriteBuffer
D $EFE8 The end of the memory for the enemy sprites, which starts at #R$E748.
  $EFE8,$60

b $F048 Graphics: Power-Up
@ $F048 label=Graphics_PowerUp
D $F048 A power-up, with a different shape at each of its four pixel positions
. so that it seems to spin as it moves. #R$B6FF inverts the graphics.
  $F048,$30,$10
. #UDGARRAY$03,$47,$04($F048-$F068-$10;$F050-$F070-$10)(power-up-1)
  $F078,$30,$10
. #UDGARRAY$03,$47,$04($F078-$F098-$10;$F080-$F0A0-$10)(power-up-2)
  $F0A8,$30,$10
. #UDGARRAY$03,$47,$04($F0A8-$F0C8-$10;$F0B0-$F0D0-$10)(power-up-3)
  $F0D8,$30,$10
. #UDGARRAY$03,$47,$04($F0D8-$F0F8-$10;$F0E0-$F100-$10)(power-up-4)

u $F108
  $F108,$24

g $F12C Playing Area Rows
@ $F12C label=PlayingAreaRows
D $F12C Everything needed to draw each of the #N$12 rows of the playing area,
. #N$20 bytes each. The landscape on each row is made up of runs of tiles from
. #R$F800.
. #TABLE(default,centre,left)
. { =h Offset | =h Contents }
. { #N$00 | Address of the colours in the landscape map (two bytes) }
. { #N$02 | Address in the attribute buffer (two bytes) }
. { #N$04 | Address in the screen buffer (two bytes) }
. { #N$06 | Address of the first run (two bytes) }
. { #N$08 | Number of tiles on the row }
. { #N$0A | Number of runs on the row }
. { #N$0B | Bit and address for the next tile to be removed (two bytes) }
. { #N$0D | Address of the last run (two bytes) }
. { #N$0F | The last tile which was made }
. { #N$10 | Bit and address for the next tile to be made (two bytes) }
. { #N$12 | Tiles left in the last run }
. { #N$13 | Gap since the last run }
. { #N$14 | Flags (bit 7 for being in a run, bit 6 for having a new tile) }
. { #N$15 | Number of sprites on the row }
. { #N$16 | Address of the first sprite (two bytes) }
. { #N$18 | Speed of the star (two bytes) }
. { #N$1A | Position of the star (two bytes) }
. { #N$1C | Screen address and pixel of the star (two bytes) }
. { #N$1E | Flags and colour of the star (two bytes) }
. TABLE#
W $F12C,$08,$02
  $F134,$05
W $F139,$02
  $F13B,$07
W $F142,$0A,$02
L $F12C,$20,$12

g $F36C Objects
@ $F36C label=Object_Ship
D $F36C Everything which moves around the screen. Each object uses #N$2C bytes.
. #TABLE(default,centre,left)
. { =h Offset | =h Contents }
. { #N$00 | Address of the sprite (two bytes) }
. { #N$02 | Animation frame }
. { #N$03 | Horizontal position (two bytes) }
. { #N$05 | Vertical position (two bytes) }
. { #N$07 | Type, which picks a routine from #R$80FA }
. { #N$08 | Flags (bit 7 for active, bit 5 for being on the screen) }
. { #N$09 | Address of its entries in #R$F62C (two bytes) }
. { #N$0B | A bit for each character row to draw }
. { #N$0C | Points for destroying it }
. { #N$0D | Hits left for an enemy, or a bit for each enemy being touched }
. { #N$0E | Horizontal speed (two bytes) }
. { #N$10 | Horizontal acceleration (two bytes) }
. { #N$12 | Vertical speed (two bytes) }
. { #N$14 | Vertical acceleration (two bytes) }
. { #N$16 | Direction, from #N$00 to #N$3F }
. { #N$17 | Speed, for objects which use a direction }
. { #N$18 | Chance of firing }
. { #N$19 | Speed of its shots, and how far they can turn }
. { #N$1A | Entry number in #R$8075 }
. { #N$1B | Timer for the current movement command }
. { #N$1C | Current movement command }
. { #N$1D | Position in the movement pattern (two bytes) }
. { #N$1F | Repeat counter for the movement pattern }
. { #N$20 | How often its shots can turn }
. { #N$21 | How its shots are aimed }
. { #N$22 | How long its shots last }
. { #N$23 | The memory used by the sprite }
. { #N$24 | The object's own bit, for collisions }
. { #N$25 | Colour, which is in the PAPER as sprites are inverted }
. { #N$26 | Time left, bounces left, or the power-up in an explosion }
. { #N$27 | Turning timer, or the delay before an explosion }
. { #N$28 | How often it can turn }
. { #N$29 | Pointer to the object's target (two bytes) }
. { #N$2B | How far it can turn each time }
. TABLE#
N $F36C The ship.
W $F36C,$02
  $F36E,$01
W $F36F,$04,$02
  $F373,$02
W $F375,$02
  $F377,$03
W $F37A,$08,$02
  $F382,$07
W $F389,$02
  $F38B,$0A
W $F395,$02
  $F397,$01
N $F398 The five enemies.
@ $F398 label=Object_Enemies
W $F398,$02
  $F39A,$01
W $F39B,$04,$02
  $F39F,$02
W $F3A1,$02
  $F3A3,$03
W $F3A6,$08,$02
  $F3AE,$07
W $F3B5,$02
  $F3B7,$0A
W $F3C1,$02
  $F3C3,$01
L $F398,$2C,$05,$02
N $F474 The three enemy shots.
@ $F474 label=Object_EnemyShots
W $F474,$02
  $F476,$01
W $F477,$04,$02
  $F47B,$02
W $F47D,$02
  $F47F,$03
W $F482,$08,$02
  $F48A,$07
W $F491,$02
  $F493,$0A
W $F49D,$02
  $F49F,$01
L $F474,$2C,$03,$02
N $F4F8 The four laser shots.
@ $F4F8 label=Object_LaserShots
W $F4F8,$02
  $F4FA,$01
W $F4FB,$04,$02
  $F4FF,$02
W $F501,$02
  $F503,$03
W $F506,$08,$02
  $F50E,$07
W $F515,$02
  $F517,$0A
W $F521,$02
  $F523,$01
L $F4F8,$2C,$04,$02
N $F5A8 These two are used by the special weapons.
@ $F5A8 label=Object_SpecialWeapon_Second
W $F5A8,$02
  $F5AA,$01
W $F5AB,$04,$02
  $F5AF,$02
W $F5B1,$02
  $F5B3,$03
W $F5B6,$08,$02
  $F5BE,$07
W $F5C5,$02
  $F5C7,$0A
W $F5D1,$02
  $F5D3,$01
@ $F5D4 label=Object_SpecialWeapon_First
W $F5D4,$02
  $F5D6,$01
W $F5D7,$04,$02
  $F5DB,$02
W $F5DD,$02
  $F5DF,$03
W $F5E2,$08,$02
  $F5EA,$07
W $F5F1,$02
  $F5F3,$0A
W $F5FD,$02
  $F5FF,$01
N $F600 The corner markers, which are used to aim the homing missiles.
@ $F600 label=Object_CornerMarkers
W $F600,$02
  $F602,$01
W $F603,$04,$02
  $F607,$02
W $F609,$02
  $F60B,$03
W $F60E,$08,$02
  $F616,$07
W $F61D,$02
  $F61F,$0A
W $F629,$02
  $F62B,$01

g $F62C Sprite Drawing Entries
@ $F62C label=SpriteDrawingEntries
D $F62C One entry for each character row that an object might cover, filled in
. by #R$8FC2 and drawn by #R$85CA.
. #TABLE(default,centre,left)
. { =h Offset | =h Contents }
. { #N$00 | Address of the next entry for this object (two bytes) }
. { #N$02 | Address of #R$8603, which draws it (two bytes) }
. { #N$04 | Address of the graphics (two bytes) }
. { #N$06 | Colour and width (two bytes) }
. { #N$08 | Screen column and size of each column (two bytes) }
. { #N$0A | Address of the next sprite on the same row (two bytes) }
. TABLE#
W $F62C,$01D4,$0C

g $F800 Landscape Runs
@ $F800 label=LandscapeRuns
D $F800 Room for #N$60 runs of up to four landscape tiles, eight bytes each.
. #R$8C3B sets this up.
. #TABLE(default,centre,left)
. { =h Offset | =h Contents }
. { #N$00 | Address of the routine to draw it (two bytes) }
. { #N$02 | First tile }
. { #N$03 | Gap before the run }
. { #N$04 | Address of the next run (two bytes) }
. { #N$06 | Number of tiles }
. TABLE#
W $F800,$02
  $F802,$02
W $F804,$02
  $F806,$02
L $F800,$08,$60

g $FB00 Mirrored Bytes
@ $FB00 label=MirroredBytes
D $FB00 Every byte written backwards, used to draw mirrored graphics. #R$8C3B
. sets this up.
  $FB00,$0100,$10

g $FC00 Enemy Columns
@ $FC00 label=EnemyColumns
D $FC00 Four bytes for each column, with a bit set for each enemy or enemy
. shot which is there. #R$A685 also uses this for the colours of the text, when
. the game isn't being played.
  $FC00,$0100,$10

g $FD00 Enemy Rows
@ $FD00 label=EnemyRows
D $FD00 Eight bytes for each row, with a bit set for each enemy or enemy shot
. which is there. The end of this page is the stack for #R$8D72.
  $FD00,$FD,$10

g $FDFD Interrupt Jump
@ $FDFD label=Interrupt_Jump
D $FDFD Every interrupt comes here. #R$8516 replaces this with a jump
. instruction, and the address is changed to choose between the interrupt
. routines. Until then, it holds part of the loader.
  $FDFD,$01
@ $FDFE label=Interrupt_Jump_Address
W $FDFE,$02

g $FE00 Interrupt Vector Table
@ $FE00 label=InterruptVectorTable
D $FE00 Filled with #N$FD by #R$8516, so that every interrupt goes to #R$FDFD.
. Until then, it holds part of the loader.
  $FE00,$0101

b $FF01 Title Music Pitches
@ $FF01 label=Table_TitleMusicPitches
D $FF01 The delay for each note, where a lower number is a higher pitch.
  $FF01,$1B

b $FF1C Title Music Phrase List
@ $FF1C label=Table_TitleMusicPhrases
D $FF1C The order to play the phrases in.
W $FF1C,$0E,$02

b $FF2A Title Music
@ $FF2A label=Data_TitleMusic
D $FF2A Each byte below #N$C0 is a note from #R$FF01. Anything from #N$C0
. upwards sets the length of the notes which follow. The names are for the
. nearest notes, as the pitches are a little sharp.
N $FF2A Phrase #N$01.
  $FF2A,$03 Length #N$01: B3, A#3.
  $FF2D,$02 Length #N$02: G#3.
  $FF2F,$02 Length #N$06: A#3.
  $FF31,$02 Length #N$02: D#4.
  $FF33,$02 Length #N$04: C#4.
  $FF35,$03 Length #N$01: C#4, A#3.
  $FF38,$02 Length #N$02: F3.
  $FF3A,$02 Length #N$06: A#3.
  $FF3C,$02 Length #N$02: F#4.
  $FF3E,$02 Length #N$04: F4.
  $FF40,$03 Length #N$01: G#4, F#4.
  $FF43,$03 Length #N$02: F4, G#4.
  $FF46,$02 Length #N$08: D#4.
  $FF48,$02 Length #N$02: F4.
  $FF4A,$03 Length #N$01: F#4, E4.
  $FF4D,$08 Length #N$02: D#4, E4, E4, D#4, D#4, C#4, C#4.
  $FF55,$03 Length #N$01: F#4, E4.
  $FF58,$08 Length #N$02: D#4, E4, E4, D#4, D#4, C#4, C#4.
  $FF60,$01 Terminator.
N $FF61 Phrase #N$02.
@ $FF61 label=Data_TitleMusic_SecondPhrase
  $FF61,$31 Length #N$02: A#4, F#4, D#4, F#4, A#4, F#4, D#4, F#4, B4, G#4,
. D#4, G#4, B4, G#4, D#4, G#4, C#5, A#4, F4, A#4, C#5, A#4, F4, A#4, D#5, A#4,
. F#4, A#4, D#5, A#4, F#4, A#4, F#5, C#5, A4, C#5, F#5, C#5, A4, C#5, F#4, F#4,
. F4, F4, D#4, D#4, C#4, C#4.
  $FF92,$02 Length #N$0A: F4.
  $FF94,$04 Length #N$02: D#4, C#4, D#4.
  $FF98,$03 Length #N$08: F4, F4.
  $FF9B,$01 Terminator.
N $FF9C Phrase #N$03.
@ $FF9C label=Data_TitleMusic_ThirdPhrase
  $FF9C,$11 Length #N$01: A#4, G#4, F#4, G#4, D#5, G#4, F#4, G#4, A#4, G#4,
. F#4, G#4, D#5, G#4, F#4, G#4.
  $FFAD,$01 Terminator.
N $FFAE Phrase #N$04.
@ $FFAE label=Data_TitleMusic_FourthPhrase
  $FFAE,$19 Length #N$02: A#3, G#3, F#3, G#3, F4, D#4, D4, F4, D#4, A#3, D#4,
. F4, G#4, F#4, G#4, B4, F4, A#3, D#4, B4, A#4, A4, F#4, F4.
  $FFC7,$05 Length #N$04: F#3, F#3, F#3, F#3.
  $FFCC,$02 Length #N$06: F#4.
  $FFCE,$03 Length #N$01: F#3, F#4.
  $FFD1,$02 Length #N$0A: F#3.
  $FFD3,$01 Terminator.

u $FFD4
  $FFD4,$03

g $FFD7 Safe Ship Flag
@ $FFD7 label=SafeShipFlag
D $FFD7 If this wasn't #N$00 then #R$9A5B would never destroy the ship, but
. nothing in the game changes it.
  $FFD7,$01

g $FFD8 Current Landscape Colours
@ $FFD8 label=CurrentLandscapeColours
D $FFD8 The set of colours from #R$72A9 which is being used to draw the
. landscape.
  $FFD8,$08

g $FFE0 Used Tiles
@ $FFE0 label=UsedTiles
D $FFE0 Has a bit for each of the #N$0100 scrolling tiles, which is set while
. the tile is being used. Bit 0 of each byte covers the first #N$20 tiles, bit 1
. covers the next #N$20 and so on.
  $FFE0,$20
