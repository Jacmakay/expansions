-- Cero: The True Meaning of Despair
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCategory(CATEGORY_TOGRAVE|CATEGORY_DAMAGE)
 e:SetCondition(s.condition)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.boss(c)
 return c:IsFaceup() and c:IsLevel(12) and c:IsRace(RACE_FIEND) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_RITUAL)
end
function s.condition(e,tp)
 local a=Duel.GetAttacker()
 return a and a:IsControler(1-tp) and Duel.IsExistingMatchingCard(s.boss,tp,LOCATION_MZONE,0,1,nil)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local a=Duel.GetAttacker()
 if chk==0 then return a and a:IsAbleToGrave() end
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,a,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,math.max(0,a:GetBaseAttack())//2)
end
function s.operation(e,tp)
 local a=Duel.GetAttacker()
 if not a or not a:IsControler(1-tp) or not a:IsLocation(LOCATION_MZONE) then return end
 local atk=math.max(0,a:GetBaseAttack())
 if Duel.SendtoGrave(a,REASON_EFFECT)>0 and a:IsLocation(LOCATION_GRAVE) then
  Duel.Damage(1-tp,atk//2,REASON_EFFECT)
 end
end
