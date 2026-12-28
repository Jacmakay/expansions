-- OuTerverSe Origin O.T.E.S.
local s,id=GetID()
-- Canonical OuTerverSe name ID used by Project Ignis Rush Duel scripts.
local ORIGINAL=160022200
s.listed_names={ORIGINAL}
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_SPSUMMON_PROC)
 e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e1:SetRange(LOCATION_HAND)
 e1:SetCondition(s.spcon)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_CHANGE_CODE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetValue(ORIGINAL)
 c:RegisterEffect(e2)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.original(c)
 return c:IsCode(ORIGINAL)
end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.original,tp,LOCATION_GRAVE,0,1,nil)
end
function s.member(c)
 return c:IsMonster() and c:IsCode(ORIGINAL)
end
function s.recycle(c)
 return s.member(c) and c:IsAbleToDeckOrExtraAsCost()
end
function s.valid(g)
 if #g~=2 then return false end
 local a,b=g:GetFirst(),g:GetNext()
 -- 'original Types' is interpreted as original monster races (Spellcaster, Galaxy, etc.).
 return a:GetOriginalRace()~=b:GetOriginalRace()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.recycle,tp,LOCATION_GRAVE,0,nil)
 if chk==0 then return aux.SelectUnselectGroup(g,e,tp,2,2,s.valid,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.valid,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.spfilter(c,e,tp)
 return s.member(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():CanChangeIntoTypeRush(RACE_GALAXY) end
 Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not c:CanChangeIntoTypeRush(RACE_GALAXY) then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CHANGE_RACE)
 e1:SetValue(RACE_GALAXY)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(e1)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or not Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp) then return end
 if not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
