-- Majesty Zero of Destruction
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_CANNOT_TO_DECK then slot=7
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019818,slot))
 return e
end

local H={}
local DAWN=190019199
local SEVENS=CARD_SEVENS_ROAD_MAGICIAN or 160301001
local ENDRESET=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
function H.zero(c) return c:IsMonster() and not c:IsType(TYPE_XYZ|TYPE_LINK) and c:GetLevel()==0 end
function H.spell(c) return c:IsMonster() and c:IsRace(RACE_SPELLCASTER) end
function H.recycle(c)
 if not c:IsMonster() then return false end
 if c:IsType(TYPE_FUSION|TYPE_RITUAL) then return c:IsAbleToExtraAsCost() end
 return c:IsAbleToDeckOrExtraAsCost()
end
function H.deck(c) return c:IsAbleToDeck() or c:IsAbleToExtra() end
function H.named(...)
 local codes={...}; return function(c) return c:IsCode(table.unpack(codes)) end
end
function H.andf(a,b) return function(c) return a(c) and b(c) end end
function H.exists(tp,f,loc,opp,n) return Duel.IsExistingMatchingCard(f,tp,loc,opp or 0,n or 1,nil) end
function H.select(tp,f,loc,opp,min,max,hint)
 Duel.Hint(HINT_SELECTMSG,tp,hint); return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,nil)
end
function H.paircost(tp,chk,f1,f2)
 local a=Duel.GetMatchingGroup(H.andf(f1,H.recycle),tp,LOCATION_GRAVE,0,nil)
 local b=Duel.GetMatchingGroup(H.andf(f2,H.recycle),tp,LOCATION_GRAVE,0,nil)
 a:Match(function(c) return b:IsExists(aux.TRUE,1,c) end,nil)
 if chk==0 then return #a>0 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK); local g=a:Select(tp,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK); g:Merge(b:Select(tp,1,1,g:GetFirst()))
 return Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)==2
end
function H.effect(c,code,val,reset,count)
 local x=Effect.CreateEffect(c); x:SetType(EFFECT_TYPE_SINGLE); x:SetCode(code); x:SetValue(val)
 if reset then x:SetReset(reset,count or 1) end; c:RegisterEffect(packProtectionHint(x)); return x
end
function H.live(e) local c=e:GetHandler(); return c:IsFaceup() and c:IsRelateToEffect(e) end
function H.atk(e,n,lasting)
 if H.live(e) then H.effect(e:GetHandler(),EFFECT_UPDATE_ATTACK,n,ENDRESET,lasting or 1) end
end
function H.protect(c,all,returnextra)
 local e=Effect.CreateEffect(c); e:SetType(EFFECT_TYPE_SINGLE); e:SetProperty(EFFECT_FLAG_SINGLE_RANGE); e:SetRange(LOCATION_MZONE); e:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e:SetValue(all and 1 or function(e,re,rp) return rp~=e:GetHandlerPlayer() end); c:RegisterEffect(packProtectionHint(e))
 if returnextra then
  local x=e:Clone(); x:SetCode(EFFECT_CANNOT_TO_DECK); x:SetValue(function(e,tc,p,r,re) return p~=e:GetHandlerPlayer() and (r&REASON_EFFECT)~=0 end); c:RegisterEffect(packProtectionHint(x))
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
function H.dawn(tp) return H.exists(tp,H.named(DAWN),LOCATION_GRAVE) end

function s.initial_effect(c)
    -- Level 0 support: allow the original Level in every location.
    do
        local level0=Effect.CreateEffect(c)
        level0:SetType(EFFECT_TYPE_SINGLE)
        level0:SetCode(EFFECT_ALLOW_NEGATIVE)
        level0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
        level0:SetValue(1)
        c:RegisterEffect(level0)
    end
 c:EnableReviveLimit(); Fusion.AddProcMix(c,false,false,DAWN,SEVENS); H.protect(c,false,true)
 H.ign(c,CATEGORY_DESTROY|CATEGORY_ATKCHANGE|CATEGORY_TODECK,function(e,tp,chk) return H.paircost(tp,chk,H.zero,H.spell) end,function(e,tp) return H.canopp(tp) end,function(e,tp)
  if H.dest(tp,1)==0 then return end; H.atk(e,1000)
  if H.dawn(tp) and H.exists(tp,H.deck,0,LOCATION_ONFIELD) and H.exists(tp,aux.NecroValleyFilter(H.deck),0,LOCATION_GRAVE) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
   local g=H.select(tp,H.deck,0,LOCATION_ONFIELD,1,1,HINTMSG_TODECK); g:Merge(H.select(tp,aux.NecroValleyFilter(H.deck),0,LOCATION_GRAVE,1,1,HINTMSG_TODECK)); Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
  end
 end)
end
s.listed_names={DAWN,SEVENS}; s.material={DAWN,SEVENS}
