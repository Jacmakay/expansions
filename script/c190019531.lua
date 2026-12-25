local s,id=GetID()
function s.ign(c,cost,hard)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE)
 if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end
 e:SetCost(cost) e:SetOperation(s.op) c:RegisterEffect(e) return e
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
 for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(code) e:SetValue(n) e:SetReset(RESET_EVENT|RESETS_STANDARD) c:RegisterEffect(e) end
end
function s.add(tp,f,optional)
 if not Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil) then return end
 if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil) if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.initial_effect(c)
 c:EnableReviveLimit() Fusion.AddProcMixRep(c,true,true,function(x) return x:IsRace(RACE_DRAGON) and x:IsAttribute(ATTRIBUTE_DARK) end,2,2,74677422)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1) e:SetCondition(function(e) return e:GetHandler():IsStatus(STATUS_SPSUMMON_TURN) and e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION) end) e:SetOperation(s.op) c:RegisterEffect(e)
end
function s.op(e,tp)
 local c=e:GetHandler() Duel.Destroy(Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD):Filter(function(x) return x~=c end,nil),REASON_EFFECT)
 Duel.SendtoGrave(Duel.GetFieldGroup(tp,0,LOCATION_MZONE),REASON_EFFECT) Duel.Damage(1-tp,2400,REASON_EFFECT)
 if c:IsRelateToEffect(e) then local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_SET_BASE_ATTACK) a:SetValue(2400) a:SetReset(RESET_EVENT|RESETS_STANDARD) c:RegisterEffect(a) end
 for _,code in ipairs({EFFECT_CANNOT_SUMMON,EFFECT_CANNOT_SPECIAL_SUMMON}) do local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(code) a:SetProperty(EFFECT_FLAG_PLAYER_TARGET) a:SetTargetRange(1,0) a:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(a,tp) end
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) a:SetCode(EVENT_PHASE|PHASE_END) a:SetCountLimit(1) a:SetOperation(function() Duel.Damage(tp,4000,REASON_EFFECT) end) a:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(a,tp)
end
