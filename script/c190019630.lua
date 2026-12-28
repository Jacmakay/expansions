-- Dominus Technique: Tetra Barrier (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_CHANGE_CODE)
 n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 n:SetRange(LOCATION_GRAVE)
 n:SetValue(190019628)
 c:RegisterEffect(n)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_POSITION)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCondition(s.condition)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.canchange,tp,0,LOCATION_MZONE,1,nil) end
end

function s.condition(e,tp)
 local a=Duel.GetAttacker()
 return a and a:IsControler(1-tp)
end
function s.canchange(c)
 return c:IsPosition(POS_FACEUP_ATTACK) and c:IsCanChangePositionRush()
end
function s.operation(e,tp)
 local g=Duel.GetMatchingGroup(s.canchange,tp,0,LOCATION_MZONE,nil)
 if #g>0 then Duel.ChangePosition(g,POS_FACEUP_DEFENSE) end
end
