-- Obelisk the Tormentor
-- Creation Pack 3 Over Tempest | 190019371
-- Draft EDOPro Rush Duel script. See README and manifest.
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019371,slot))
 return e
end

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
 c:RegisterEffect(packProtectionHint(e))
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
 e:SetOperation(op); c:RegisterEffect(packProtectionHint(e)); return e
end
local function single(c,ec,val,range,cond)
 local e=Effect.CreateEffect(c); e:SetType(EFFECT_TYPE_SINGLE); e:SetCode(ec)
 if range then e:SetProperty(EFFECT_FLAG_SINGLE_RANGE); e:SetRange(range) end
 if val~=nil then e:SetValue(val) end; if cond then e:SetCondition(cond) end; c:RegisterEffect(packProtectionHint(e)); return e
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

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler(); local f=function(tc) return tc:IsReleasable() end
 if chk==0 then return c:GetAttackAnnouncedCount()==0 and ex(tp,f,M,0,2,c) end
 Duel.Release(sel(tp,f,M,0,2,2,c,HINTMSG_RELEASE),REASON_COST)
end
function s.initial_effect(c)
 aux.AddNormalSummonProcedure(c,true,false,3,3)
 aux.AddNormalSetProcedure(c)
 single(c,EFFECT_INDESTRUCTABLE_EFFECT,no_destroy,M)
 local t=Effect.CreateEffect(c); t:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS); t:SetCode(EVENT_SUMMON_SUCCESS); t:SetOperation(function(e,tp) Duel.SetChainLimitTillChainEnd(function(re,rp,cp) return rp==tp or not re:IsActiveType(TYPE_TRAP) end) end); c:RegisterEffect(t)
 local ep=Effect.CreateEffect(c); ep:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F); ep:SetRange(M); ep:SetCode(EVENT_PHASE|PHASE_END); ep:SetCountLimit(1); ep:SetCondition(function(e) return e:GetHandler():IsSpecialSummoned() end); ep:SetOperation(function(e) if alive(e) then Duel.SendtoGrave(c,REASON_EFFECT) end end); c:RegisterEffect(ep)
 register(c,"monster",s.cost,function(e,tp) return ex(tp,face,0,M) end,function(e,tp)
 Duel.Destroy(Duel.GetMatchingGroup(face,tp,0,M,nil),REASON_EFFECT)
 if alive(e) then mod(c,c,EFFECT_CANNOT_ATTACK_ANNOUNCE,1,tp) end
 end,false,nil,nil,nil)
end
