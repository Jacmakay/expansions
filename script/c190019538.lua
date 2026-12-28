local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019538,slot))
 return e
end
function s.ign(c,cost,hard)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE)
 if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end
 e:SetCost(cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e) return e
end
function s.mill(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.earth(c) return c:IsAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_MACHINE) end
function s.equal(c) return c:GetBaseAttack()==c:GetBaseDefense() end
function s.rec(c) return s.earth(c) and c:IsAbleToDeckAsCost() end
function s.recycle(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.rec,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.pay(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,e:GetHandler()) end
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,e:GetHandler()),REASON_COST)
end
function s.boost(c,n)
 for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(code) e:SetValue(n) e:SetReset(RESET_EVENT|RESETS_STANDARD) c:RegisterEffect(packProtectionHint(e)) end
end
function s.add(tp,f,optional)
 if not Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil) then return end
 if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil) if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.initial_effect(c)
 c:EnableReviveLimit() Fusion.AddProcMixRep(c,true,true,function(x) return s.earth(x) and s.equal(x) end,4,4)
 local p=Effect.CreateEffect(c) p:SetType(EFFECT_TYPE_SINGLE) p:SetCode(EFFECT_INDESTRUCTABLE_EFFECT) p:SetValue(1) c:RegisterEffect(packProtectionHint(p))
 local e=s.ign(c,s.recycle,false) e:SetCondition(function(e) return e:GetHandler():IsStatus(STATUS_SPSUMMON_TURN) end)
end
function s.op(e,tp)
 if not Duel.IsExistingMatchingCard(function(x) return x:IsFaceup() and x:IsAbleToGrave() end,tp,0,LOCATION_MZONE,1,nil) then return end
 local g=Duel.SelectMatchingCard(1-tp,function(x) return x:IsFaceup() and x:IsAbleToGrave() end,1-tp,LOCATION_MZONE,0,1,1,nil)
 local x=g:GetFirst() if not x then return end local n=math.max(0,math.floor(x:GetBaseAttack()/2))
 if Duel.SendtoGrave(x,REASON_EFFECT)>0 and x:IsLocation(LOCATION_GRAVE) then local c=e:GetHandler() if c:IsRelateToEffect(e) and c:IsFaceup() then s.boost(c,n) end Duel.Recover(tp,n,REASON_EFFECT) end
end

function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsStatus(STATUS_SPSUMMON_TURN) and Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsAbleToGrave() end,tp,0,LOCATION_MZONE,1,nil) end
end
