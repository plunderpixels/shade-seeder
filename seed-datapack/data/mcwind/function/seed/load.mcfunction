scoreboard objectives add mcw.seed dummy
# low 32 bits come from /seed
execute store result score #lo mcw.seed run seed
# seeded from full world seed only, shader finds high 32 with this
random reset mcwind:seed 0 true false
execute store result score #r1 mcw.seed run random value 0..2147483646 mcwind:seed
execute store result score #r2 mcw.seed run random value 0..2147483646 mcwind:seed
execute store result score #r3 mcw.seed run random value 0..2147483646 mcwind:seed
kill @e[type=minecraft:text_display,tag=mcw.seed]
