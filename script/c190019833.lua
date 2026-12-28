-- Edo Ulquiorra Cifer - Resurreccion Segunda Etapa
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019833,slot))
 return e
end

local H={}
local ENDRESET=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
function H.darkfiend(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_FIEND) end
function H.recycle(c)
 if not c:IsMonster() then return false end
 if c:IsType(TYPE_FUSION|TYPE_RITUAL) then return c:IsAbleToExtraAsCost() end
 return c:IsAbleToDeckOrExtraAsCost()
end
function H.named(...)
 local codes={...}; return function(c) return c:IsCode(table.unpack(codes)) end
end
function H.andf(a,b) return function(c) return a(c) and b(c) end end
function H.exists(tp,f,loc,opp,n) return Duel.IsExistingMatchingCard(f,tp,loc,opp or 0,n or 1,nil) end
function H.select(tp,f,loc,opp,min,max,hint)
 Duel.Hint(HINT_SELECTMSG,tp,hint); return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,nil)
end
function H.recost(tp,chk,f,n)
 f=H.andf(f,H.recycle)
 if chk==0 then return H.exists(tp,f,LOCATION_GRAVE,0,n) end
 local g=H.select(tp,f,LOCATION_GRAVE,0,n,n,HINTMSG_TODECK)
 return Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)==n
end
function H.effect(c,code,val,reset,count)
 local x=Effect.CreateEffect(c); x:SetType(EFFECT_TYPE_SINGLE); x:SetCode(code); x:SetValue(val)
 if reset then x:SetReset(reset,count or 1) end; c:RegisterEffect(packProtectionHint(x)); return x
end
function H.live(e) local c=e:GetHandler(); return c:IsFaceup() and c:IsRelateToEffect(e) end
function H.protect(c,all,returnextra)
 local e=Effect.CreateEffect(c); e:SetType(EFFECT_TYPE_SINGLE); e:SetProperty(EFFECT_FLAG_SINGLE_RANGE); e:SetRange(LOCATION_MZONE); e:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e:SetValue(all and 1 or function(e,re,rp) return rp~=e:GetHandlerPlayer() end); c:RegisterEffect(packProtectionHint(e))
 if returnextra then
  local x=e:Clone() do local f,g=x:GetProperty() x:SetProperty(f & ~EFFECT_FLAG_CLIENT_HINT,g) x:SetDescription(0) end; x:SetCode(EFFECT_CANNOT_TO_DECK); x:SetValue(function(e,tc,p,r,re) return p~=e:GetHandlerPlayer() and (r&REASON_EFFECT)~=0 end); c:RegisterEffect(x)
 end
end
function H.register(c,typ,code,category,cost,check,op,cond,hard)
 local e=Effect.CreateEffect(c); e:SetType(typ); e:SetCode(code); e:SetCategory(category)
 if typ==EFFECT_TYPE_IGNITION then e:SetRange(LOCATION_MZONE); e:SetCountLimit(1) end
 if hard then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) end
 if cond then e:SetCondition(cond) end
 if cost then e:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return cost(e,tp,0) end; cost(e,tp,1) end) end
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return not check or check(e,tp) end end)
 e:SetOperation(op); c:RegisterEffect(packProtectionHint(e)); return e
end
function H.ign(c,cat,cost,check,op) return H.register(c,EFFECT_TYPE_IGNITION,EVENT_FREE_CHAIN,cat,cost,check,op) end
function H.destroyable(c) return c:IsDestructable() end
function H.dest(tp,max) if not H.exists(tp,H.destroyable,0,LOCATION_ONFIELD) then return 0 end; return Duel.Destroy(H.select(tp,H.destroyable,0,LOCATION_ONFIELD,1,max,HINTMSG_DESTROY),REASON_EFFECT) end
function H.canopp(tp) return H.exists(tp,H.destroyable,0,LOCATION_ONFIELD) end
function H.draw(tp,n) if Duel.IsPlayerCanDraw(tp,n) then return Duel.Draw(tp,n,REASON_EFFECT) end; return 0 end
function H.revivefilter(e,tp,f)
 return aux.NecroValleyFilter(function(c) return f(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end)
end
function H.canrev(e,tp,f) return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and H.exists(tp,H.revivefilter(e,tp,f),LOCATION_GRAVE) end
function H.revive(e,tp,f,opt)
 if not H.canrev(e,tp,f) or (opt and not Duel.SelectYesNo(tp,aux.Stringid(id,0))) then return false end
 local g=H.select(tp,H.revivefilter(e,tp,f),LOCATION_GRAVE,0,1,1,HINTMSG_SPSUMMON)
 return #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
end
function H.choice(tp,options)
 local labels,keys={},{}; for i,v in ipairs(options) do if v then labels[#labels+1]=aux.Stringid(id,i-1); keys[#keys+1]=i end end
 if #keys==0 then return 0 end; if #keys==1 then return keys[1] end
 return keys[Duel.SelectOption(tp,table.unpack(labels))+1]
end
function H.down(e,tp,n)
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 for c in g:Iter() do H.effect(c,EFFECT_UPDATE_ATTACK,-n,ENDRESET,2) end
end

function s.initial_effect(c)
 c:EnableReviveLimit(); H.protect(c,true,false)
 local f=H.named(190019832)
 H.ign(c,CATEGORY_DESTROY|CATEGORY_DRAW|CATEGORY_ATKCHANGE|CATEGORY_RECOVER|CATEGORY_SPECIAL_SUMMON,function(e,tp,chk) return H.recost(tp,chk,H.darkfiend,2) end,function(e,tp) return (H.canopp(tp) and Duel.IsPlayerCanDraw(tp,1)) or H.exists(tp,Card.IsFaceup,0,LOCATION_MZONE) or H.canrev(e,tp,f) end,function(e,tp)
  local op=H.choice(tp,{H.canopp(tp) and Duel.IsPlayerCanDraw(tp,1),H.exists(tp,Card.IsFaceup,0,LOCATION_MZONE),H.canrev(e,tp,f)})
  if op==1 then if H.dest(tp,2)>0 then H.draw(tp,1) end
  elseif op==2 then H.down(e,tp,2500); if H.live(e) then H.effect(e:GetHandler(),EFFECT_EXTRA_ATTACK,1,ENDRESET) end
  elseif op==3 then Duel.Recover(tp,3000,REASON_EFFECT); H.revive(e,tp,f,false) end
 end)
end
s.listed_names={190019832}
