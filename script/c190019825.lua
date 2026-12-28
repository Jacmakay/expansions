-- Endbringer of Absolute Zero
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
 e:SetDescription(aux.Stringid(190019825,slot))
 return e
end

local H={}
local DAWN=190019199
local ENDRESET=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
function H.zero(c) return c:IsMonster() and not c:IsType(TYPE_XYZ|TYPE_LINK) and c:GetLevel()==0 end
function H.andf(a,b) return function(c) return a(c) and b(c) end end
function H.exists(tp,f,loc,opp,n) return Duel.IsExistingMatchingCard(f,tp,loc,opp or 0,n or 1,nil) end
function H.select(tp,f,loc,opp,min,max,hint)
 Duel.Hint(HINT_SELECTMSG,tp,hint); return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,nil)
end
function H.discard(tp,chk,f)
 f=H.andf(f or aux.TRUE,Card.IsAbleToGraveAsCost)
 if chk==0 then return H.exists(tp,f,LOCATION_HAND) end
 local g=H.select(tp,f,LOCATION_HAND,0,1,1,HINTMSG_TOGRAVE); return Duel.SendtoGrave(g,REASON_COST)==1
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
 c:EnableReviveLimit(); Fusion.AddProcMix(c,false,false,DAWN,190019824); H.protect(c,false,true)
 H.ign(c,CATEGORY_ATKCHANGE,function(e,tp,chk) return H.discard(tp,chk) end,nil,function(e,tp)
  H.atk(e,Duel.GetMatchingGroupCount(H.zero,tp,LOCATION_GRAVE,0,nil)*500,2)
  if H.live(e) then H.effect(e:GetHandler(),EFFECT_EXTRA_ATTACK,1,ENDRESET) end
 end)
end
s.listed_names={DAWN,190019824}; s.material={DAWN,190019824}
