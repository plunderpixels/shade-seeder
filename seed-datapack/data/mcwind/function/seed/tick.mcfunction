# the shader reads this line left to right: /lo/r1/r2/r3/
# text_opacity 254 so vanilla sends it through the translucent pass
execute unless entity @e[type=minecraft:text_display,tag=mcw.seed] as @p at @s anchored eyes positioned ^ ^ ^0.6 run summon minecraft:text_display ~ ~ ~ {Tags:["mcw.seed"],billboard:"center",background:0,text_opacity:-2b,line_width:1000,transformation:[0.05f,0f,0f,0f,0f,0.05f,0f,0f,0f,0f,0.05f,0f,0f,0f,0f,1f],text:{text:"/",font:"mcwind:seed",extra:[{score:{name:"#lo",objective:"mcw.seed"}},"/",{score:{name:"#r1",objective:"mcw.seed"}},"/",{score:{name:"#r2",objective:"mcw.seed"}},"/",{score:{name:"#r3",objective:"mcw.seed"}},"/"]}}
# anchored eyes must be resolved as player, if on display it is 0 and the text ends up too low
execute as @p at @s anchored eyes positioned ^ ^ ^0.6 as @e[type=minecraft:text_display,tag=mcw.seed] run tp @s ~ ~ ~
