-- Paranormal Tricker of Destruction
local s,id=GetID()

local H={}
local DAWN=190019199
local LINAC=CARD_TRANSAMU_RAINAC or CARD_TRANSAM_LINAC or 160446016
local FZERO=190019175
local ENDRESET=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
function H.darkspell(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_SPELLCASTER) end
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
function H.handfilter(f) return function(c) return f(c) and c:IsAbleToHand() end end
function H.add(tp,f,opt)
 f=aux.NecroValleyFilter(H.handfilter(f)); if not H.exists(tp,f,LOCATION_GRAVE) then return false end
 if opt and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
 local g=H.select(tp,f,LOCATION_GRAVE,0,1,1,HINTMSG_ATOHAND)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g); return true end
 return false
end
function H.recost(tp,chk,f,n)
 f=H.andf(f,H.recycle)
 if chk==0 then return H.exists(tp,f,LOCATION_GRAVE,0,n) end
 local g=H.select(tp,f,LOCATION_GRAVE,0,n,n,HINTMSG_TODECK)
 return Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)==n
end
function H.effect(c,code,val,reset,count)
 local x=Effect.CreateEffect(c); x:SetType(EFFECT_TYPE_SINGLE); x:SetCode(code); x:SetValue(val)
 if reset then x:SetReset(reset,count or 1) end; c:RegisterEffect(x); return x
end
function H.live(e) local c=e:GetHandler(); return c:IsFaceup() and c:IsRelateToEffect(e) end
function H.name(c,code,loc)
 local e=Effect.CreateEffect(c); e:SetType(EFFECT_TYPE_SINGLE); e:SetProperty(EFFECT_FLAG_SINGLE_RANGE); e:SetCode(EFFECT_CHANGE_CODE); e:SetRange(loc); e:SetValue(code); c:RegisterEffect(e)
end
function H.register(c,typ,code,category,cost,check,op,cond,hard)
 local e=Effect.CreateEffect(c); e:SetType(typ); e:SetCode(code); e:SetCategory(category)
 if typ==EFFECT_TYPE_IGNITION then e:SetRange(LOCATION_MZONE); e:SetCountLimit(1) end
 if hard then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) end
 if cond then e:SetCondition(cond) end
 if cost then e:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return cost(e,tp,0) end; cost(e,tp,1) end) end
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return not check or check(e,tp) end end)
 e:SetOperation(op); c:RegisterEffect(e); return e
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
 H.name(c,DAWN,LOCATION_GRAVE)
 H.ign(c,CATEGORY_TOHAND,function(e,tp,chk) return H.recost(tp,chk,H.darkspell,1) end,nil,function(e,tp)
  if not H.live(e) then return end
  H.effect(e:GetHandler(),EFFECT_CHANGE_CODE,LINAC,ENDRESET)
  H.add(tp,H.named(FZERO),true)
 end)
end
s.listed_names={DAWN,LINAC,FZERO}
