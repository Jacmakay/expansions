local s,id=GetID()
function s.initial_effect(c)
local e1=Effect.CreateEffect(c)
e1:SetType(EFFECT_TYPE_IGNITION)
e1:SetCode(EVENT_FREE_CHAIN)
e1:SetRange(LOCATION_HAND)
e1:SetCondition(s.cond)
e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
e1:SetTarget(s.sptg)
e1:SetOperation(s.spop)
e1:SetCountLimit(1,{id,1})
c:RegisterEffect(e1)
local e2=Effect.CreateEffect(c)
e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
e2:SetCode(EVENT_SUMMON_SUCCESS)
e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
e2:SetTarget(s.decktg)
e2:SetOperation(s.decksp)
e2:SetCountLimit(1,{id,2})
e2:SetProperty(EFFECT_FLAG_DELAY)
c:RegisterEffect(e2)
local e3=e2:Clone()
e3:SetCode(EVENT_SPSUMMON_SUCCESS)
c:RegisterEffect(e3)
local e4=Effect.CreateEffect(c)
e4:SetType(EFFECT_TYPE_QUICK_O)
e4:SetCode(EVENT_FREE_CHAIN)
e4:SetRange(LOCATION_MZONE)
e4:SetCondition(s.main)
e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
e4:SetTarget(s.linktg)
e4:SetOperation(s.linkop)
e4:SetCountLimit(1,{id,4})
c:RegisterEffect(e4)
end
function s.main() return Duel.IsMainPhase() end
function s.cond(e,tp) return not Duel.IsExistingMatchingCard(function(c) return not c:IsFaceup() or not c:IsRace(RACE_CYBERSE) end,tp,LOCATION_MZONE,0,1,nil) end
function s.ign(c) return c:IsSetCard(0x135) and c:IsMonster() end
function s.spfilter(c,e,tp) return s.ign(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND) end
function s.spop(e,tp) local c=e:GetHandler() if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end end
function s.decksp(e,tp) if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp) if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end end
function s.decktg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.linkfilter(c) return c:IsRace(RACE_CYBERSE) and c:IsLinkMonster() end
function s.linktg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(function(c) return s.linkfilter(c) and c:IsLinkSummonable(e:GetHandler()) end,tp,LOCATION_EXTRA,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.linkop(e,tp) local c=e:GetHandler() if not c:IsRelateToEffect(e) then return end local g=Duel.SelectMatchingCard(tp,function(lc) return s.linkfilter(lc) and lc:IsLinkSummonable(c) end,tp,LOCATION_EXTRA,0,1,1,nil) if #g>0 then Duel.LinkSummon(tp,g:GetFirst(),c) end end
