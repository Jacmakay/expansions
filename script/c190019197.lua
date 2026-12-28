-- Ichigo Bankai Sage Mode
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,false,190019100,s.material)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)

end
s.listed_names={190019100}

function s.material(c,fc,sumtype,tp,sub,mg,sg,contact)
 return c:IsRace(RACE_SPELLCASTER,fc,sumtype,tp)
end

function s.recycle(c)
 return c:IsType(TYPE_SPELL) and c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.recycle,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.recycle,tp,LOCATION_GRAVE,0,2,2,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.apply(c,source,code,value)
 local e=Effect.CreateEffect(source)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(code)
 e:SetValue(value)
 e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(e)
end

function s.spell(c)
 return c:IsSpell() -- face-down cards are not excluded by the supplied wording
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_SZONE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 s.apply(c,c,EFFECT_UPDATE_ATTACK,1000)
 if not Duel.IsExistingMatchingCard(s.spell,tp,0,LOCATION_SZONE,1,nil) or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,s.spell,tp,0,LOCATION_SZONE,1,1,nil)
 if #g>0 and Duel.Destroy(g,REASON_EFFECT)>0 and c:IsRelateToEffect(e) and c:IsFaceup() then
  s.apply(c,c,EFFECT_PIERCE,1)
 end
end
