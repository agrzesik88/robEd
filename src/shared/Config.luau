local C = {}
C.Size=15
C.Cell=5
C.Worlds={
 {name="Neon City",color=Color3.fromRGB(25,110,255),unlock=0},
 {name="Frozen Circuit",color=Color3.fromRGB(75,220,255),unlock=3},
 {name="Magma Core",color=Color3.fromRGB(255,85,40),unlock=8},
 {name="Lost Canopy",color=Color3.fromRGB(40,240,125),unlock=15},
 {name="Astral Drift",color=Color3.fromRGB(170,75,255),unlock=25},
 {name="Solar Vault",color=Color3.fromRGB(255,180,35),unlock=40},
}
C.Rarities={
 {"Common",500,{"Sunny","Tangerine","Sprout","Pebble"}},
 {"Uncommon",250,{"Mint","Blush","Azure","Lime"}},
 {"Rare",150,{"Glacier","Ruby","Orbit","Pearl"}},
 {"Epic",70,{"Volt","Ember","Specter","Nova"}},
 {"Legendary",25,{"Solar","Phoenix","Froststar","Bloom"}},
 {"Mythic",5,{"Eclipse","Cosmos","Aurora","Prism"}},
}
C.Skins={}
for r,row in ipairs(C.Rarities) do
 for i,name in ipairs(row[3]) do
  local id=(r-1)*4+i
  C.Skins[id]={name=name,rarity=row[1],chance=row[2]/40,color=id==1 and Color3.fromRGB(255,240,0) or Color3.fromHSV((id*.137)%1,.76,1)}
 end
end
C.PassId=0 -- Optional guaranteed cosmetic pass, never connected to capsules.
C.Skins[25]={name="Chrome Founder",rarity="Guaranteed cosmetic",chance=0,color=Color3.fromRGB(220,240,255)}
return C
