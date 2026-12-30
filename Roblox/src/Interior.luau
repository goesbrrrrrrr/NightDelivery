-- The same landing is visited again on later nights. Keep its finishes stable.
local Interior={}
local roads=require(game:GetService("ReplicatedStorage"):WaitForChild("Roads"))
local hex=Color3.fromHex
local buildings={
 [11]={"36645E","B8AE93","30514C","FFE3A7","УТЕРЯНЫ\nКЛЮЧИ"},
 [12]={"425F74","B0AE96","2D404D","A1DFDA","ПРОПАЛ\nКОТ"},
 [13]={"2E5046","9D997F","203734","B6CDA3","ИЩЕМ\nКУРЬЕРА"},
 [14]={"76503B","BEA680","492D22","FFD49B","МЕНЯЮ\nКВАРТИРУ"},
 [15]={"5E6043","ADA48A","353E31","CBC590","ЖИЛЬЦАМ\nСОБРАНИЕ"},
 [16]={"41535A","ACA99C","20363F","A8CCEA","РЕМОНТ\nЛИФТА"},
 [18]={"322F2B","766951","2A2421","E58F5C","ЖИЛЬЦЫ\nОТСЕЛЕНЫ"},
 [19]={"4B5341","B9A28C","233D2F","A8D9A6","ДЕЖУРСТВО\nПО ЭТАЖУ"},
 [20]={"434952","A2A695","302D41","8BCCDC","ВЫЗОВ\nМЕХАНИКА"}
}
local timber={"614331","453C32","663524","384845","523126","393336"}
local textiles={"754331","4B5846","5D4631","485658"}

function Interior.prepare(hall,houseNumber,floorNumber,orderIndex)
 local swatch=buildings[houseNumber] or buildings[11]
 local colors={Enamel=hex(swatch[1]),Wall=hex(swatch[2]),Stripe=hex(swatch[3]),Barrier=hex(swatch[1])}
 for _,part in hall:GetChildren() do
  if colors[part.Name] then part.Color=colors[part.Name] end
 end
 hall.Building.Print.Ink.Text=(houseNumber<18 and "УЛ. МИРА" or roads.blocks[houseNumber].street).."   "..houseNumber
 hall.Level.Print.Ink.Text="ЛИФТ     "..floorNumber.."   ↓"
 hall.Ad3.Print.Ink.Text=swatch[5]
 hall.Ad2.Print.Ink.Text=orderIndex>=13 and "ЭВАКУАЦИЯ\n14.10.97" or "ЖЭК 17\n14.10.97"
 hall.Rules.Print.Ink.Text=orderIndex==17 and "ПОДОЖДИ МЕНЯ" or "СОБЛЮДАЙТЕ  ТИШИНУ"
 hall.Tube2.Lamp.Color=hex(swatch[4])
 hall.Tube1.Lamp.Color=hex(orderIndex==17 and "B24830" or "B6D7CC")
 hall.Tube3.Lamp.Color=hex(houseNumber%2==0 and "CBBCA1" or "F5B464")
 for i=1,4 do
  local n=(floorNumber-1)*4+i
  local text=tostring(n)
  hall["Flag"..i].Print.Ink.Text=text
  hall["Flag"..i].Print.LightInfluence=.62
  hall["Apt"..i].Print.LightInfluence=.76
  hall["Box"..i].Print.Ink.Text=text
  hall["Door"..i].Color=hex(timber[(houseNumber+n)%#timber+1])
  hall["Mat"..i].Color=hex(textiles[(houseNumber+floorNumber+i)%#textiles+1])
  hall["Leak"..i].Transparency=(houseNumber+floorNumber)%4+1==i and .13 or 1
 end
end
return Interior
