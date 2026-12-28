-- Perfect Dragonic Requiem Technique: Zerogaigias Curse | Rush Duel
local s,id=GetID()
function s.initial_effect(c)

 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end

function s.revivable(tc,e,tp)
 return tc:IsRace(RACE_HIGHDRAGON) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.canrevive(e,tp)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.revivable,tp,LOCATION_GRAVE,0,1,nil,e,tp)
end
function s.revive(e,tp)
 if not s.canrevive(e,tp) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.revivable,tp,LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
 if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then return tc end
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.canrevive(e,tp) end
end

function s.operation(e,tp)
 local c=e:GetHandler()

 Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
 local tc=s.revive(e,tp)
 if tc then
  Duel.BreakEffect()
  Duel.Damage(tp,math.max(0,tc:GetAttack()),REASON_EFFECT)
 end
end
