-- Zaraiken Endbringer of Zero Destruction
local s,id=GetID()

local H={}
local DM=CARD_DARK_MAGICIAN or 160002000
local BB=CARD_BUSTER_BLADER or 160005000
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
 if reset then x:SetReset(reset,count or 1) end; c:RegisterEffect(x); return x
end
function H.live(e) local c=e:GetHandler(); return c:IsFaceup() and c:IsRelateToEffect(e) end
function H.atk(e,n,lasting)
 if H.live(e) then H.effect(e:GetHandler(),EFFECT_UPDATE_ATTACK,n,ENDRESET,lasting or 1) end
end
function H.ssproc(c)
 local e=Effect.CreateEffect(c); e:SetType(EFFECT_TYPE_FIELD); e:SetCode(EFFECT_SPSUMMON_PROC); e:SetProperty(EFFECT_FLAG_UNCOPYABLE); e:SetRange(LOCATION_HAND)
 e:SetCondition(function(e,c) if c==nil then return true end; local tp=c:GetControler(); return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and H.exists(tp,H.zero,LOCATION_GRAVE) end); c:RegisterEffect(e)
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
function H.choice(tp,options)
 local labels,keys={},{}; for i,v in ipairs(options) do if v then labels[#labels+1]=aux.Stringid(id,i-1); keys[#keys+1]=i end end
 if #keys==0 then return 0 end; if #keys==1 then return keys[1] end
 return keys[Duel.SelectOption(tp,table.unpack(labels))+1]
end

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
 H.ssproc(c)
 H.ign(c,CATEGORY_ATKCHANGE,function(e,tp,chk) return H.discard(tp,chk) end,nil,function(e,tp)
  if not H.live(e) then return end
  local op=H.choice(tp,{true,true}); H.effect(e:GetHandler(),EFFECT_CHANGE_CODE,op==1 and BB or DM,ENDRESET); H.atk(e,op==1 and 2600 or 2500)
 end)
end
s.listed_names={BB,DM}
