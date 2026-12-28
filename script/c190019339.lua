-- Bankai, Ryu Force, Domain Expansion?! I Can do it all!
-- Creation Pack 3 Over Tempest | custom Rush Duel
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019339,slot))
 return e
end

-- Deck/Extra Deck compatibility: effect and cost checks are separate.
local function able_to_deck_or_extra(c)
 return c:IsAbleToDeck() or c:IsAbleToExtra()
end
local function able_to_deck_or_extra_as_cost(c)
 if c:IsType(TYPE_FUSION|TYPE_RITUAL|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK) then
  return c:IsAbleToExtraAsCost()
 end
 return c:IsAbleToDeckAsCost()
end

local function add(c,code,value,range)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(code) e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(range or LOCATION_MZONE) e:SetValue(value) c:RegisterEffect(packProtectionHint(e)) return e
end
local function field(c,code,value,tr1,tr2,target)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_FIELD) e:SetCode(code)
 e:SetRange(LOCATION_MZONE) e:SetTargetRange(tr1,tr2)
 if target then e:SetTarget(target) end
 e:SetValue(value) c:RegisterEffect(packProtectionHint(e)) return e
end
local function temp(c,code,v,reset)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(code) a:SetValue(v)
 a:SetReset(reset or (RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)) c:RegisterEffect(packProtectionHint(a))
end
local function permanent(c,code,v) temp(c,code,v,RESET_EVENT|RESETS_STANDARD) end
local function nextend(tp)
 return RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN
end
local function opt(tp) return Duel.SelectYesNo(tp,aux.Stringid(id,0)) end
local function onfield(c) return not c:IsMonster() or c:IsNotMaximumModeSide() end
local function match(tp,f,loc,opp,n,ex,...)
 return Duel.IsExistingMatchingCard(f,tp,loc,opp,n or 1,ex,...)
end
local function selectg(tp,f,loc,opp,min,max,hint,ex,...)
 Duel.Hint(HINT_SELECTMSG,tp,hint)
 return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,ex,...)
end
local function handfilter(c,f) return f(c) and c:IsAbleToHand() and not c:IsType(TYPE_FUSION|TYPE_RITUAL|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK) end
local function recover(tp,f,optional)
 if not match(tp,handfilter,LOCATION_GRAVE,0,1,nil,f) or (optional and not opt(tp)) then return false end
 local g=selectg(tp,handfilter,LOCATION_GRAVE,0,1,1,HINTMSG_ATOHAND,nil,f)
 Duel.SendtoHand(g,nil,REASON_EFFECT)
 local h=g:Filter(Card.IsLocation,nil,LOCATION_HAND)
 if #h>0 then Duel.ConfirmCards(1-tp,h) return true end return false
end
local function spfilter(c,e,tp,f) return f(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
local function revive(e,tp,f,loc,optional)
 loc=loc or LOCATION_GRAVE
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or not match(tp,spfilter,loc,0,1,nil,e,tp,f) or (optional and not opt(tp)) then return false end
 local g=selectg(tp,spfilter,loc,0,1,1,HINTMSG_SPSUMMON,nil,e,tp,f)
 return Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
end
local function destroy(tp,f,n,optional)
 f=f or onfield
 if not match(tp,f,0,LOCATION_ONFIELD) or (optional and not opt(tp)) then return false end
 local g=selectg(tp,f,0,LOCATION_ONFIELD,1,n or 1,HINTMSG_DESTROY,nil)
 return Duel.Destroy(g,REASON_EFFECT)>0
end
local function shufflefilter(c) return onfield(c) and able_to_deck_or_extra(c) end
local function shuffleopp(tp,loc,n,optional)
 if not match(tp,shufflefilter,0,loc) or (optional and not opt(tp)) then return false end
 local g=selectg(tp,shufflefilter,0,loc,1,n,HINTMSG_TODECK,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 return g:IsExists(Card.IsLocation,1,nil,LOCATION_DECK|LOCATION_EXTRA)
end
local function deckcostfilter(c,f) return f(c) and able_to_deck_or_extra_as_cost(c) end
local function recycle(n,f)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return match(tp,deckcostfilter,LOCATION_GRAVE,0,n,nil,f) end
  local g=selectg(tp,deckcostfilter,LOCATION_GRAVE,0,n,n,HINTMSG_TODECK,nil,f)
  Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
 end
end
local function mill(n)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,n) end
  Duel.DiscardDeck(tp,n,REASON_COST)
 end
end
local function discard(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return match(tp,Card.IsAbleToGraveAsCost,LOCATION_HAND,0) end
 Duel.SendtoGrave(selectg(tp,Card.IsAbleToGraveAsCost,LOCATION_HAND,0,1,1,HINTMSG_TOGRAVE,nil),REASON_COST)
end
local function ignition(c,cost,hard)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE)
 if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end
 if cost then e:SetCost(cost) end e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(packProtectionHint(e))
end
local function activate(c,cost,hard)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_ACTIVATE) e:SetCode(EVENT_FREE_CHAIN)
 if hard then e:SetCountLimit(1,id) end if cost then e:SetCost(cost) end
 e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
end
local function galaxy(c) return c:IsMonster() and c:IsRace(RACE_GALAXY) end
local function reptile(c) return c:IsMonster() and c:IsRace(RACE_REPTILE) and c:IsAttribute(ATTRIBUTE_DARK) end
local function any(c) return true end
local function monster(c) return c:IsMonster() end
local function iscode(code) return function(c) return c:IsCode(code) end end
local function facecode(code) return function(c) return c:IsFaceup() and c:IsCode(code) end end
local function ownface(tp,code) return match(tp,facecode(code),LOCATION_MZONE,0) end
local function reduce(c,n,reset) temp(c,EFFECT_UPDATE_ATTACK,-n,reset) end
local function opponents(tp) return Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil) end
local function change_def(tp) for tc in aux.Next(opponents(tp)) do Duel.ChangePosition(tc,POS_FACEUP_DEFENSE) end end
local function attacks(c,n) temp(c,EFFECT_EXTRA_ATTACK,n-1) end
local function protection(c,all)
 add(c,EFFECT_INDESTRUCTABLE_EFFECT,function(e,re,rp) return all or rp~=e:GetHandlerPlayer() end)
end
local function namechange(c,code,gy) add(c,EFFECT_CHANGE_CODE,code,LOCATION_MZONE|(gy and LOCATION_GRAVE or 0)) end
local function summonproc(c,filter,send)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE) e:SetRange(LOCATION_HAND)
 e:SetCondition(function(e,c)
  if not c then return true end local tp=c:GetControler()
  if send then return match(tp,function(tc) return filter(tc) and tc:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,tc)>0 end,LOCATION_MZONE,0) end
  return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and match(tp,filter,LOCATION_MZONE,0)
 end)
 if send then
  e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,c)
   local g=selectg(tp,function(tc) return filter(tc) and tc:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,tc)>0 end,LOCATION_MZONE,0,1,1,HINTMSG_TOGRAVE,nil)
   if #g==0 then return false end g:KeepAlive() e:SetLabelObject(g) return true
  end)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,c) local g=e:GetLabelObject() if g then Duel.SendtoGrave(g,REASON_COST) g:DeleteGroup() end end)
 end c:RegisterEffect(e)
end
local function contactfilter(tp) return Duel.GetMatchingGroup(aux.FaceupFilter(able_to_deck_or_extra_as_cost),tp,LOCATION_MZONE,0,nil) end
local function contactop(g,tp,c) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION) end
local function fusion(c,contact,...)
 c:EnableReviveLimit() Fusion.AddProcMix(c,false,true,...)
 if contact then Fusion.AddContactProc(c,contactfilter,contactop,nil,nil,SUMMON_TYPE_FUSION) end
end
local function ritmat(c) return c:IsMonster() and c:IsAbleToGrave() and c:GetLevel()>0 end
local function ritualcheck(sg,e,tp,mg,rc)
 return sg:GetSum(Card.GetLevel)>=rc:GetLevel() and Duel.GetMZoneCount(tp,sg)>0
end
local function ritualfilter(c,e,tp,f,mf)
 if not f(c) or not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true,POS_FACEUP) then return false end
 local mg=Duel.GetMatchingGroup(mf,tp,LOCATION_MZONE,0,nil)
 return #mg>0 and aux.SelectUnselectGroup(mg,e,tp,1,#mg,function(sg,e,tp,mg) return ritualcheck(sg,e,tp,mg,c) end,0)
end
local function ritual(e,tp,f,mf,bonus)
 if not match(tp,ritualfilter,LOCATION_EXTRA,0,1,nil,e,tp,f,mf) then return end
 local rc=selectg(tp,ritualfilter,LOCATION_EXTRA,0,1,1,HINTMSG_SPSUMMON,nil,e,tp,f,mf):GetFirst()
 local mg=Duel.GetMatchingGroup(mf,tp,LOCATION_MZONE,0,nil)
 local sg=aux.SelectUnselectGroup(mg,e,tp,1,#mg,function(sg,e,tp,mg) return ritualcheck(sg,e,tp,mg,rc) end,1,tp,HINTMSG_TOGRAVE)
 if #sg==0 then return end
 local b=bonus and sg:IsExists(Card.IsCode,1,nil,bonus)
 rc:SetMaterial(sg) Duel.SendtoGrave(sg,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then
  rc:CompleteProcedure() if b then permanent(rc,EFFECT_UPDATE_ATTACK,1000) end
 end
end
local A=190019478 local V=190019283 local H=190019323

function s.start(e,tp)
 local c=e:GetHandler() tp=c:GetControler()
 if Duel.GetFlagEffect(tp,id+10)>0 then return end
 Duel.RegisterFlagEffect(tp,id+10,0,0,1)
 local old=Duel.GetFieldCard(tp,LOCATION_FZONE,0) if old then Duel.SendtoGrave(old,REASON_RULE) end
 Duel.MoveToField(c,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
end
function s.window(e) local n=Duel.GetTurnCount() return n>=5 and n<=13 end
function s.countsum(e,tp,eg,ep,ev,re,r,rp)
 for p=0,1 do if eg:IsExists(Card.IsSummonPlayer,1,nil,p) then Duel.RegisterFlagEffect(p,id+1,RESET_PHASE|PHASE_END,0,1) end end
end
function s.summonlimit(e,c,sump) return Duel.GetFlagEffect(sump,id+1)>=3 end
function s.spelllimit(e,re,tp) return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetHandler():IsSpell() and Duel.GetCustomActivityCount(id,tp,ACTIVITY_CHAIN)>=2 end
function s.countattack(e,tp)
 local c=Duel.GetAttacker() if c and c:GetFlagEffect(id+2)==0 then c:RegisterFlagEffect(id+2,RESET_PHASE|PHASE_END,0,1) Duel.RegisterFlagEffect(c:GetControler(),id+3,RESET_PHASE|PHASE_END,0,1) end
end
function s.attacklimit(e,c) return c:GetFlagEffect(id+2)==0 and Duel.GetFlagEffect(c:GetControler(),id+3)>=2 end

function s.initial_effect(c)
 activate(c,nil)
 local st=Effect.CreateEffect(c) st:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) st:SetCode(EVENT_STARTUP) st:SetRange(LOCATION_HAND|LOCATION_DECK) st:SetOperation(s.start) c:RegisterEffect(st)
 for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE,EFFECT_INDESTRUCTABLE_EFFECT,EFFECT_DECREASE_TRIBUTE}) do
  local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(code) a:SetRange(LOCATION_FZONE)
  if code==EFFECT_DECREASE_TRIBUTE then a:SetTargetRange(LOCATION_HAND,0) a:SetTarget(function(e,tc) return tc:IsLevelAbove(7) and tc:IsAttribute(ATTRIBUTE_LIGHT|ATTRIBUTE_DARK) end) a:SetValue(1)
  elseif code==EFFECT_INDESTRUCTABLE_EFFECT then a:SetTargetRange(LOCATION_MZONE,0) a:SetTarget(function(e,tc) return tc:IsFaceup() and tc:IsCode(A) end) a:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
  else a:SetTargetRange(LOCATION_MZONE,0) a:SetTarget(function(e,tc) return tc:IsFaceup() and tc:IsAttribute(ATTRIBUTE_LIGHT|ATTRIBUTE_DARK) end) a:SetValue(500) end c:RegisterEffect(packProtectionHint(a))
 end
 for _,code in ipairs({EFFECT_CANNOT_SUMMON,EFFECT_CANNOT_SPECIAL_SUMMON,EFFECT_CANNOT_ACTIVATE}) do
  local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(code) a:SetProperty(EFFECT_FLAG_PLAYER_TARGET) a:SetRange(LOCATION_FZONE) a:SetTargetRange(1,1) a:SetCondition(s.window)
  if code==EFFECT_CANNOT_ACTIVATE then a:SetValue(s.spelllimit) else a:SetTarget(s.summonlimit) end c:RegisterEffect(packProtectionHint(a))
 end
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(EFFECT_CANNOT_ATTACK) a:SetRange(LOCATION_FZONE) a:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE) a:SetCondition(s.window) a:SetTarget(s.attacklimit) c:RegisterEffect(a)
 if not s.global_check then s.global_check=true
  Duel.AddCustomActivityCounter(id,ACTIVITY_CHAIN,function(re) return not (re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetHandler():IsSpell()) end)
  for _,code in ipairs({EVENT_SUMMON_SUCCESS,EVENT_SPSUMMON_SUCCESS}) do local g=Effect.CreateEffect(c) g:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) g:SetCode(code) g:SetOperation(s.countsum) Duel.RegisterEffect(packProtectionHint(g),0) end
  local g=Effect.CreateEffect(c) g:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) g:SetCode(EVENT_ATTACK_ANNOUNCE) g:SetOperation(s.countattack) Duel.RegisterEffect(g,0)
 end
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 
end
