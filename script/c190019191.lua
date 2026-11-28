-- War To Zen: Goodbye Destruction
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TOHAND)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_SUMMON_SUCCESS)
 e:SetCondition(s.condition)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e2=e:Clone()
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e2)
end
function s.high(c)
 return c:IsFaceup() and c:IsLevelAbove(9)
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
 return eg:IsExists(Card.IsSummonPlayer,1,nil,1-tp)
  and Duel.IsExistingMatchingCard(s.high,tp,LOCATION_MZONE,0,1,nil)
end
function s.filter(c)
 return c:IsStatus(STATUS_SUMMON_TURN) or c:IsStatus(STATUS_SPSUMMON_TURN) or c:IsStatus(STATUS_FLIP_SUMMON_TURN)
end
function s.returnable(c)
 return s.filter(c) and (c:IsAbleToHand() or (c:IsType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK) and c:IsAbleToExtra()))
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.returnable,tp,0,LOCATION_MZONE,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,1-tp,LOCATION_MZONE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local g=Duel.SelectMatchingCard(tp,s.returnable,tp,0,LOCATION_MZONE,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) end
end
