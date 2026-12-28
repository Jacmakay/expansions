-- Quandrafinales — The Main Event (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_ATKCHANGE)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.can(e,tp,s.revive) end
end

function s.can(e,tp,f)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil,e,tp)
end
function s.summon(e,tp,f)
 if not s.can(e,tp,f) then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 return #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.temp(c,src,code,v,n)
 local x=Effect.CreateEffect(src)
 x:SetType(EFFECT_TYPE_SINGLE)
 x:SetCode(code)
 x:SetValue(v)
 x:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,n)
 c:RegisterEffect(x)
end


function s.dark(c)
 return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_FIEND|RACE_WARRIOR)
end

function s.enemy(c)
 return c:IsFaceup() and c:IsNotMaximumModeSide()
end

function s.revive(c,e,tp)
 return s.dark(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.operation(e,tp)
 if not s.summon(e,tp,s.revive) then return end
 local g=Duel.GetMatchingGroup(s.enemy,tp,0,LOCATION_MZONE,nil)
 if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  for tc in g:Iter() do s.temp(tc,e:GetHandler(),EFFECT_UPDATE_ATTACK,-1000,1) end
 end
end
