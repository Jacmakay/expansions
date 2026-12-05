-- Finality Void Requiem
-- Creation Pack 3 Over Tempest | 190019345
-- Draft EDOPro Rush Duel script. See README and manifest.
local s,id=GetID()
local REF_FINALITY=190019471 -- @RESOLVE:FINALITY
local REF_REQUIEM=160010025 -- @RESOLVE:REQUIEM
local REF_REQUIEM_ALT=160453005 -- screenshot-confirmed alternate artwork

local M=LOCATION_MZONE
local G=LOCATION_GRAVE
local H=LOCATION_HAND
local X=LOCATION_EXTRA
local S=LOCATION_SZONE
local F=LOCATION_ONFIELD
local function any(c) return true end
local function mon(c) return c:IsMonster() end
local function face(c) return c:IsFaceup() end
local function code(...)
 local ids={...}; return function(c) return c:IsCode(table.unpack(ids)) end
end
local function race(r) return function(c) return c:IsMonster() and c:IsRace(r) end end
local function attr(a) return function(c) return c:IsMonster() and c:IsAttribute(a) end end
local function both(a,b) return function(c) return a(c) and b(c) end end
local function either(a,b) return function(c) return a(c) or b(c) end end
local function ex(tp,f,loc,opp,n,except) return Duel.IsExistingMatchingCard(f,tp,loc,opp,n or 1,except) end
local function sel(tp,f,loc,opp,min,max,except,hint)
 Duel.Hint(HINT_SELECTMSG,tp,hint or HINTMSG_SELECT)
 return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,except)
end
local function select_group(tp,g,min,max,hint)
 if #g<min then return Group.CreateGroup() end
 Duel.Hint(HINT_SELECTMSG,tp,hint or HINTMSG_SELECT)
 return g:Select(tp,min,math.min(max,#g),nil)
end
local function shuffle(g,reason)
 if #g==0 then return 0 end
 return Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,reason or REASON_EFFECT)
end
local function handfilter(f) return function(c) return f(c) and c:IsAbleToHand() end end
local function deckfilter(f) return function(c) return f(c) and c:IsAbleToDeckOrExtraAsCost() end end
local function gravefilter(f) return function(c) return f(c) and c:IsAbleToGraveAsCost() end end
local function add(tp,f,opt)
 local g=Duel.GetMatchingGroup(handfilter(f),tp,G,0,nil)
 if #g==0 or (opt and not Duel.SelectYesNo(tp,aux.Stringid(id,0))) then return 0 end
 g=select_group(tp,g,1,1,HINTMSG_ATOHAND)
 local n=Duel.SendtoHand(g,nil,REASON_EFFECT)
 if n>0 then Duel.ConfirmCards(1-tp,g) end
 return n
end
local function spfilter(f,e,tp) return function(c) return f(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end end
local function cansp(e,tp,f,loc) return Duel.GetLocationCount(tp,M)>0 and ex(tp,spfilter(f,e,tp),loc or G,0) end
local function revive(e,tp,f,opt,loc)
 if not cansp(e,tp,f,loc) or (opt and not Duel.SelectYesNo(tp,aux.Stringid(id,0))) then return nil end
 local g=sel(tp,spfilter(f,e,tp),loc or G,0,1,1,nil,HINTMSG_SPSUMMON)
 local tc=g:GetFirst()
 if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then return tc end
end
local function destroy(tp,f,loc,min,max,opt)
 local g=Duel.GetMatchingGroup(f,tp,0,loc,nil)
 if #g<min or (opt and not Duel.SelectYesNo(tp,aux.Stringid(id,0))) then return 0 end
 return Duel.Destroy(select_group(tp,g,min,max,HINTMSG_DESTROY),REASON_EFFECT)
end
local function bounce(tp,f,loc,min,max,opt)
 local g=Duel.GetMatchingGroup(function(c) return f(c) and c:IsAbleToDeck() end,tp,0,loc,nil)
 if #g<min or (opt and not Duel.SelectYesNo(tp,aux.Stringid(id,0))) then return 0 end
 return shuffle(select_group(tp,g,min,max,HINTMSG_TODECK))
end
local function reset(tp,nextturn)
 if nextturn then return RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN, (Duel.GetTurnPlayer()==tp and 1 or 2) end
 return RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,1
end
local function mod(c,src,ec,v,tp,duration)
 local e=Effect.CreateEffect(src); e:SetType(EFFECT_TYPE_SINGLE); e:SetCode(ec); e:SetValue(v)
 if duration=='permanent' then e:SetReset(RESET_EVENT|RESETS_STANDARD)
 else local r,n=reset(tp,duration=='opponent'); e:SetReset(r,n) end
 c:RegisterEffect(e)
end
local function alive(e) local c=e:GetHandler(); return c:IsFaceup() and c:IsRelateToEffect(e) end
local function no_destroy(e,re,rp) return rp~=e:GetHandlerPlayer() end
local function protect(c,src,tp,duration) mod(c,src,EFFECT_INDESTRUCTABLE_EFFECT,no_destroy,tp,duration) end
local function mill(n) return function(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,n) end
 Duel.DiscardDeck(tp,n,REASON_COST)
end end
local function pay(n) return function(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.CheckLPCost(tp,n) end
 Duel.PayLPCost(tp,n)
end end
local function discard(f,n) return function(e,tp,eg,ep,ev,re,r,rp,chk)
 local ff=gravefilter(f); if chk==0 then return ex(tp,ff,H,0,n) end
 Duel.SendtoGrave(sel(tp,ff,H,0,n,n,nil,HINTMSG_TOGRAVE),REASON_COST)
end end
local function recycle(f,n) return function(e,tp,eg,ep,ev,re,r,rp,chk)
 local ff=deckfilter(f); if chk==0 then return ex(tp,ff,G,0,n) end
 shuffle(sel(tp,ff,G,0,n,n,nil,HINTMSG_TODECK),REASON_COST)
end end
local function register(c,kind,cost,check,op,hard,event,cond,cat)
 local e=Effect.CreateEffect(c)
 if kind=='monster' then e:SetType(EFFECT_TYPE_IGNITION); e:SetRange(M); if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end
 else e:SetType(EFFECT_TYPE_ACTIVATE); e:SetCode(event or EVENT_FREE_CHAIN); if hard then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) end end
 if cat then e:SetCategory(cat) end
 if cond then e:SetCondition(cond) end
 if cost then e:SetCost(cost) end
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return not check or check(e,tp) end end)
 e:SetOperation(op); c:RegisterEffect(e); return e
end
local function single(c,ec,val,range,cond)
 local e=Effect.CreateEffect(c); e:SetType(EFFECT_TYPE_SINGLE); e:SetCode(ec)
 if range then e:SetProperty(EFFECT_FLAG_SINGLE_RANGE); e:SetRange(range) end
 if val~=nil then e:SetValue(val) end; if cond then e:SetCondition(cond) end; c:RegisterEffect(e); return e
end
local function namechange(c,n,range)
 single(c,EFFECT_CHANGE_CODE,n,range or M)
end
local function handproc(c,f,send,free)
 local function filter(x) return x:IsFaceup() and f(x) and x:IsAbleToGraveAsCost() end
 local e=Effect.CreateEffect(c); e:SetType(EFFECT_TYPE_FIELD); e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE); e:SetRange(H)
 e:SetCondition(function(e,sc) if sc==nil then return true end; local tp=sc:GetControler()
  if free and free(tp) and Duel.GetLocationCount(tp,M)>0 then return true end
  return send and Duel.GetLocationCount(tp,M)>-1 and ex(tp,filter,M,0) or false
 end)
 e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,sc)
  if free and free(tp) and Duel.GetLocationCount(tp,M)>0 then return end
  if send then Duel.SendtoGrave(sel(tp,filter,M,0,1,1,nil,HINTMSG_TOGRAVE),REASON_COST) end
 end)
 c:RegisterEffect(e)
end
local function fusion(c,contact,...)
 c:EnableReviveLimit(); Fusion.AddProcMix(c,false,true,...)
 if contact then Fusion.AddContactProc(c,function(tp)
  return Duel.GetMatchingGroup(function(tc) return tc:IsFaceup() and tc:IsAbleToDeckOrExtraAsCost() end,tp,M,0,nil)
 end,function(g,tp,fc) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION) end,nil,nil,SUMMON_TYPE_FUSION) end
end
local function levelup(e,tp,c,n) mod(c,e:GetHandler(),EFFECT_UPDATE_LEVEL,n,tp,'permanent') end
local function limit_extra_next(e,tp)
 local c=e:GetHandler(); local flag=id+100000000
 local tracker=Effect.CreateEffect(c); tracker:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS); tracker:SetCode(EVENT_SPSUMMON_SUCCESS)
 tracker:SetOperation(function(e2,p,eg)
  if Duel.GetTurnPlayer()~=tp then return end
  if eg:IsExists(function(tc) return tc:IsControler(tp) and tc:IsPreviousLocation(X) end,1,nil) then Duel.RegisterFlagEffect(tp,flag,RESET_PHASE|PHASE_END,0,1) end
 end)
 tracker:SetReset(RESET_PHASE|PHASE_END|RESET_SELF_TURN,1); Duel.RegisterEffect(tracker,tp)
 local lim=Effect.CreateEffect(c); lim:SetType(EFFECT_TYPE_FIELD); lim:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON); lim:SetProperty(EFFECT_FLAG_PLAYER_TARGET); lim:SetTargetRange(1,0)
 lim:SetTarget(function(e2,tc) return Duel.GetTurnPlayer()==tp and tc:IsLocation(X) and Duel.GetFlagEffect(tp,flag)>0 end)
 lim:SetReset(RESET_PHASE|PHASE_END|RESET_SELF_TURN,1); Duel.RegisterEffect(lim,tp)
end
local function no_attack(e,tp)
 local lim=Effect.CreateEffect(e:GetHandler()); lim:SetType(EFFECT_TYPE_FIELD); lim:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE); lim:SetTargetRange(M,0); lim:SetReset(RESET_PHASE|PHASE_END); Duel.RegisterEffect(lim,tp)
end

function s.darkgal(tc) return tc:IsMonster() and tc:IsRace(RACE_GALAXY) and tc:IsAttribute(ATTRIBUTE_DARK) and tc:IsLevelBelow(8) end
function s.initial_effect(c)
 handproc(c,code(REF_REQUIEM,REF_REQUIEM_ALT),true,function(tp) return ex(tp,code(REF_REQUIEM,REF_REQUIEM_ALT),G,0) or ex(tp,both(face,code(REF_FINALITY)),M,0) end)
 register(c,"monster",recycle(race(RACE_GALAXY),2),nil,function(e,tp)
 local choices={}; local labels={}
  local function opt(b,i) if b then choices[#choices+1]=i; labels[#labels+1]=aux.Stringid(id,i-1) end end
  opt(ex(tp,Card.IsAbleToDeck,0,F),1); opt(cansp(e,tp,s.darkgal),2); opt(alive(e),3); opt(alive(e) and Duel.GetLP(tp)<Duel.GetLP(1-tp),4)
  if #choices==0 then return end; local v=choices[Duel.SelectOption(tp,table.unpack(labels))+1]
  if v==1 then bounce(tp,any,F,1,2,false)
  elseif v==2 then local tc=revive(e,tp,s.darkgal,false); if tc and tc:IsCode(REF_REQUIEM,REF_REQUIEM_ALT) then Duel.Draw(tp,1,REASON_EFFECT) end
  elseif v==3 then mod(c,c,EFFECT_UPDATE_ATTACK,1500,tp,'permanent'); local g=Duel.GetMatchingGroup(both(face,code(REF_FINALITY)),tp,M,0,nil); if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then mod(select_group(tp,g,1,1,HINTMSG_FACEUP):GetFirst(),c,EFFECT_UPDATE_ATTACK,1500,tp,'permanent') end
  elseif v==4 then mod(c,c,EFFECT_UPDATE_ATTACK,Duel.GetLP(1-tp)-Duel.GetLP(tp),tp,'permanent') end
 end,false,nil,nil,nil)
end
