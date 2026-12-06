-- Edo Azamina Rucia Murcielago
local s,id=GetID()

local H={}
function H.named(...)
 local codes={...}; return function(c) return c:IsCode(table.unpack(codes)) end
end
function H.exists(tp,f,loc,opp,n) return Duel.IsExistingMatchingCard(f,tp,loc,opp or 0,n or 1,nil) end
function H.select(tp,f,loc,opp,min,max,hint)
 Duel.Hint(HINT_SELECTMSG,tp,hint); return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,nil)
end
function H.mill(tp,chk,n)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,n) end
 return Duel.DiscardDeck(tp,n,REASON_COST)==n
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

function s.initial_effect(c)
 H.ign(c,CATEGORY_DRAW|CATEGORY_SPECIAL_SUMMON,function(e,tp,chk) return H.mill(tp,chk,2) end,function(e,tp) return Duel.IsPlayerCanDraw(tp,1) end,function(e,tp)
  if H.draw(tp,1)>0 then H.revive(e,tp,H.named(190019835,190019831),true) end
 end)
end
s.listed_names={190019835,190019831}
