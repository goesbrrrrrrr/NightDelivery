local S={}
local roads=require(game:GetService("ReplicatedStorage"):WaitForChild("Roads"))
S.nights={"Новая работа","Чужие окна","Неверный адрес","Предыдущий курьер","Закрытый двор","После 04:44","Последняя доставка"}
S.orders={
 {11,2,"Забери коробку из багажника. Первый дом слева. На домофоне набери 2 и нажми вызов. В лифте тебе на первый. Посылку оставь у двери. Получишь 300 ₽."},
 {14,15,"Дом справа, за качелями. Ключ под ковриком не трогай. Отказ без оплаты. После трёх адресов откроется касса."},
 {18,27,"На Котельную можно свернуть у качелей или у шлагбаума. У дома обвалился угол. Если постучат изнутри, молчи. Потом вернись на склад."},
 {12,6,"На втором этаже горит свет. Посмотри на окна. В лифте потеряли старую накладную, поищи на полу."},
 {13,17,"Цифры на доме перевёрнуты. Средний слева. На домофоне набери номер квартиры, даже если попросят номер дома."},
 {16,32,"Они опять стоят у окон. Не маши им. Накладная должна быть на площадке, у лифта."},
 {13,36,"В доме девять этажей, по четыре квартиры. Если лифт покажет десятый, повернись и спустись. В открытую дверь не входи."},
 {19,9,"За аркой поверни направо. Кирпичная общага с пожарной лестницей. На пятом этаже слышно, как сверху двигают мебель. Над ним только крыша."},
 {14,24,"В коробке пустые кассеты. На каждой твоё имя. Остановись, настрой приёмник [ C ]. Что слышно на этой частоте?"},
 {20,31,"На пассажирском сиденье остался блокнот сменщика. Пока машина стоит, загляни в него. Только не вырывай страницы."},
 {12,8,"Вчера этот адрес был зачёркнут. Если погаснет свет, ищи красный щиток у окна. Лифт без него не поедет."},
 {19,19,"У предыдущего курьера тоже была белая шестёрка. И номер такой же. Проверь блокнот в машине."},
 {16,11,"Справа между домами 14 и 16 открылся проход в ограде. За ним лежит лист со списком жильцов."},
 {14,18,"На детской площадке давно никого нет. На обратном пути загляни за ограду к югу от последнего дома."},
 {15,34,"К утру ворота запрут. Последний шанс забрать ведомость за оградой между домами 14 и 16."},
 {11,4,"В 04:44 связь обрывается. Набери это время на домофоне. Поздним SMS не верь. Даже с моего номера."},
 {13,20,"04:45. Памятка отменена. Доставь лично. Подойди к дальней двери и жди, пока погаснет свет."},
 {18,28,"У тебя остались мои ключи. Остановись. Пока за окном стихают шаги, проверь приёмник [ C ]."},
 {12,13,"Сегодня диспетчерская закрыта. Ты всё равно знаешь дорогу. Первую коробку я подписал за тебя."},
 {14,22,"Здесь жил последний, кто отказался. Посмотри, кто указан получателем в следующей накладной."},
 {13,36,"Получатель — ты. Это твоя квартира. Оставь посылку у двери или откажись. С тремя уликами можно отвезти её назад к окну выдачи."},
}
-- Optional transmissions on a parked car's radio. All story information is
-- readable without sound and no ending is gated on finding a frequency.
S.radio={
 [9]={station=7,source="Пост № 1",message="«Он оставил блокнот в машине. Если вернётся, скажите, что вещи сменщика мы храним ровно десять лет»."},
 [12]={station=15,source="Городская служба",message="«Ведомость об эвакуации передали в архив. Вход со двора, между четырнадцатым и шестнадцатым. Ворота заедают»."},
 [15]={station=4,source="Справочная",message="«Последний автобус уйдёт без водителя. Точное время отправления есть на остановке напротив киоска»."},
 [18]={station=18,source="Запись за 1997 год",message="«Седьмая ночь. В накладной мой адрес. Если это услышит следующий, собери три бумаги и отнеси их в окно выдачи»."},
 [20]={station=8,source="Знакомый голос",message="«Можешь не ехать к себе. Просто скажи, что отказываешься. Я уже у шлагбаума»."},
}
S.clues={
 {"Накладная № 0044","На выцветшей копии стоит сегодняшнее число. Год — 1997. В графе «получатель» моя подпись."},
 {"Блокнот","Страницы загнуты так, как я загибал в школе. На полях записан номер моей машины. Дальше мой почерк. «Я не сменщик. Я — это ты. Досчитай до семи»."},
 {"Ведомость","Северск-17. Эвакуация завершена 14.10.1997. Вывезены все, кроме одного человека. Должность — ночной курьер."},
}
-- The last slip is a glimpse of tomorrow's delivery, outside the three
-- permanent clues. Missing it has no effect on a player's ending.
S.slip={"Следующая накладная","Под дверью зашуршало. На бланке мой адрес. В графах курьера и получателя одна и та же подпись. Моя."}
S.documents={
 {"ЭКСПРЕСС   24","№ 0044","НАКЛАДНАЯ","14.10.1997",{"Пункт выдачи     Северск-17","Смена            01 / 07","Отправитель      склад № 17","Получатель       курьер","Оплата           300 руб."},"КОПИЯ"},
 {"ЛИЧНОЕ","стр. 7","ПАМЯТКА","04:44",{"Белая шестёрка. М 444 РА 36.","Коробку у двери не открывай.","Если забудешь, кто ты,","сосчитай смены по накладным.","После седьмой вернись."},"НЕ ЗАБУДЬ"},
 {"ГОРОДСКОЙ ШТАБ","№ 17","ВЕДОМОСТЬ","14.10.1997",{"Эвакуация        завершена","Остановка        ул. Мира","Рейс             17","Остался          1 человек","Должность        курьер"},"АРХИВ"},
 {"ЭКСПРЕСС   24","№ 0021","НАКЛАДНАЯ","04:44",{"Маршрут          Мира, 13","Квартира         36","Курьер           ты","Получатель       ты","Вручить лично    да"},"УЛ. МИРА, 13"},
}
S.endings={
 D={"Сотрудник месяца","Из-за двери тянется рука в твоей куртке. Будильник звонит в 23:17. На столе лежит чистый бланк первой смены."},
 R={"Увольнение","Шлагбаум поднимается. В зеркале гаснет Северск-17. На сотом километре звонит телефон. «Первый рейс. Дом слева за берёзами...»"},
 B={"Конец смены","В окне выдачи ты видишь своё отражение. Под стеклом остаются три бумаги и коробка. Впервые за десять лет на часах 04:46."}
}
function S.shift(p) return math.min(7,math.ceil((#p.log+(p.shop and 0 or 1))/3)) end
function S.time(index)
 return ({[16]="04:41",[17]="04:45",[18]="04:45",[21]="04:44"})[index]
  or ({"23:17","01:38","04:12"})[(index-1)%3+1]
end
S.intercom={
 [5]={code="17",voice="— Назови номер дома. Я открою.",hint="Диспетчер просил номер квартиры. Набери 17."},
 [16]={code="0444",voice="— В какое время линия замолкает?",hint="В SMS указано 04:44. Набери все четыре цифры."},
}
function S.address(i)
 local q=S.orders[i]
 return ("%s, %d   /   кв. %d"):format(roads.blocks[q[1]].street,q[1],q[2])
end
function S.house(n) return roads.blocks[n].address end
function S.call(i)
 return S.intercom[i] or {code=tostring(S.orders[i][2]),voice="Квартира "..S.orders[i][2],hint="В сообщении указана квартира "..S.orders[i][2].."."}
end
function S.fresh(seed)
 return {log="",shop=false,mask=0,fuel=100,battery=100,cash=0,upgrade=false,seed=seed or math.random(0,5)}
end
function S.has(p,i) return bit32.btest(p.mask,2^(i-1)) end
-- Once a document is in the journal the dispatcher reacts to the discovery.
local followup={
 [6]={1,"Они опять стоят у окон. Не маши им. И спрячь накладную. Здесь никто не должен знать, что ты её нашёл."},
 [12]={2,"На обложке блокнота номер белой шестёрки сменщика. М 444 РА 36. Посмотри потом на свой."},
 [14]={3,"На площадке давно никого нет. Ведомость у тебя, сам видишь. Слышишь, как скрипят качели?"},
 [15]={3,"Лист сложи вчетверо и убери подальше. Если на обратном пути заметишь свет за оградой, не останавливайся."},
}
function S.message(p,i)
 local extra=followup[i]
 return extra and S.has(p,extra[1]) and extra[2] or S.orders[i][3]
end
-- Ordered rows shared by the register, journal, checkpoint validation and server.
-- flag 0 uses the original headlamp field. A cell refills the flashlight directly.
S.goods={
 {id="cell",price=100,title="Батарейка",tag="РАСХОДНИК",desc="Сразу заряжает фонарик до 100%. При полном заряде деньги останутся у тебя."},
 {id="light",price=600,title="Галогенные фары",tag="НА ВСЮ НЕДЕЛЮ",desc="Освещают 25 метров вместо 15. В седьмую ночь уличные фонари не загорятся сразу."},
 {id="brakes",price=800,flag=1,title="Новые тормоза",tag="НА ВСЮ НЕДЕЛЮ",desc="Тормозной путь с пробелом короче на треть. Легче остановиться у подъезда на полном ходу."},
 {id="bag",price=1100,flag=2,title="Органайзер",tag="НА ВСЮ НЕДЕЛЮ",desc="Коробка переедет на пассажирское место. Садись за руль с любой стороны, посылку возьмёшь автоматически."},
 {id="finder",price=1300,flag=4,title="Пеленгатор",tag="НА ВСЮ НЕДЕЛЮ",desc="Отмечает подъезд даже в тумане. Когда рядом есть улика, указывает, где её искать."},
 {id="coffee",price=200,flag=8,title="Горячий кофе",tag="НА ОДНУ СМЕНУ",desc="В следующую смену бежишь на 20% быстрее. Тревога пройдёт через 5 секунд даже на ходу."},
 {id="ticket",price=2700,flag=16,title="Билет на 04:46",tag="ПОСЛЕ ФИНАЛА",desc="Открывает дополнительную сцену на остановке после любой концовки. Можно купить и на последнюю зарплату."},
}
local goods={}
for _,item in S.goods do goods[item.id]=item end
function S.owns(p,id)
 if id=="light" then return p.upgrade end
 if id=="cell" then return p.battery==100 end
 return bit32.btest(p.gear or 0,goods[id].flag)
end
function S.revenue(p)
 local _,paid=p.log:gsub("D","")
 return paid*300
end
local function purchase(q,id)
 local item=goods[id]
 if not item or S.owns(q,id) or q.cash<item.price then return false end
 if id=="cell" then q.battery=100
 elseif id=="light" then q.upgrade=true
 else q.gear=bit32.bor(q.gear or 0,item.flag) end
 q.cash-=item.price
 return true
end
local function integer(n,limit)
 return type(n)=="number" and n>=0 and n<=limit and n%1==0
end
function S.valid(p)
 if type(p)~="table" or type(p.log)~="string" or #p.log>21 or not p.log:match("^[DR]*B?$") then return false end
 for k,max in {mask=7,fuel=100,battery=100,cash=6300,seed=5} do
  if not integer(p[k],max) then return false end
 end
 if type(p.shop)~="boolean" or type(p.upgrade)~="boolean" then return false end
 if p.shop and (#p.log==0 or #p.log%3~=0 or #p.log==21) then return false end
 if p.log:find("B") and (#p.log~=21 or p.mask~=7) then return false end
 for id,night in {2,4,5} do
  if S.has(p,id) and S.shift(p)<night then return false end
 end
 if p.gear~=nil and not integer(p.gear,31) then return false end
 local bound=p.cash
 for _,item in S.goods do
  if item.id~="cell" and S.owns(p,item.id) then bound+=item.price end
 end
 return p.cash%100==0 and bound<=S.revenue(p)
end
-- Portable decimal checkpoint for private Studio play. No external economy.
function S.code(p)
 local bits=0
 for i=1,#p.log do if p.log:sub(i,i)=="D" then bits+=2^(i-1) end end
 local mode=(p.shop and 1 or 0)+(p.upgrade and 2 or 0)+(p.log:find("B") and 4 or 0)
 local body
 if (p.gear or 0)==0 then
  body=("%02d%07d%d%03d%03d%02d%d%d"):format(#p.log,bits,p.mask,p.fuel,p.battery,p.cash/100,p.seed,mode)
 else
  -- Prefix 30..51 selects the packed layout. Both chunks stay below 100000.
  local meters=(p.mask*101+p.fuel)*101+p.battery
  local kit=((p.cash/100*6+p.seed)*8+mode)*32+p.gear
  body=("%02d%07d%05d%06d"):format(#p.log+30,bits,meters,kit)
 end
 local total=0 for j=1,#body do total+=j*tonumber(body:sub(j,j)) end
 return body..("%02d"):format(total%97)
end
function S.decode(s)
 if type(s)~="string" or #s~=22 or s:find("%D") then return end
 local function num(a,b) return tonumber(s:sub(a,b or a)) end
 local count=num(1,2)
 local p=S.fresh(num(19)) local mode=num(20)
 if count>=30 then
  count-=30
  local meters,kit=num(10,14),num(15,20)
  p.battery=meters%101 meters=math.floor(meters/101)
  p.fuel=meters%101 p.mask=math.floor(meters/101)
  p.gear=kit%32 kit=math.floor(kit/32)
  mode=kit%8 kit=math.floor(kit/8)
  p.seed=kit%6 p.cash=math.floor(kit/6)*100
 else
  p.mask=num(10) p.fuel=num(11,13) p.battery=num(14,16) p.cash=num(17,18)*100
 end
 if count>21 then return end
 p.shop=bit32.btest(mode,1) p.upgrade=bit32.btest(mode,2)
 for i=1,count do p.log..=if i==21 and mode>=4 then "B" elseif bit32.btest(num(3,9),2^(i-1)) then "D" else "R" end
 if S.valid(p) and S.code(p)==s then return p end
end
function S.apply(p,index,action,a,fuel,battery)
 if not S.valid(p) or not integer(fuel,100) or not integer(battery,100) then return false end
 if index~=#p.log+1 then return false end
 if action=="reset" and index==22 then return S.fresh() end
 local q=table.clone(p)
 if index==22 then
  if action~="ticket" or not purchase(q,action) then return false end
 elseif p.shop then
  -- The courier can still use the torch on the walk back from the third door.
  q.battery=math.min(p.battery,battery)
  if action=="next" then q.shop=false q.fuel=100
  elseif not purchase(q,action) then return false end
 else
  if action=="clue" and (a==1 or a==2 or a==3) and S.shift(p)==({2,4,5})[a] and not S.has(p,a) then
   q.mask+=2^(a-1)
  elseif (action=="D" and a==S.orders[index][2]) or action=="R" or (action=="B" and index==21 and p.mask==7) then
   q.log..=action q.shop=index%3==0 and index<21
   if action=="D" then q.cash+=300 end
   if index%3==0 and S.owns(q,"coffee") then q.gear=bit32.bxor(q.gear,goods.coffee.flag) end
  else return false end
  q.fuel=math.min(p.fuel,fuel) q.battery=math.min(p.battery,battery)
 end
 if S.valid(q) then return q end
 return false
end
return S
