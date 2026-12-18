local s,id=GetID()
local SET=0x135
function s.initial_effect(c)
local e1=Effect.CreateEffect(c)
e1:SetType(EFFECT_TYPE_QUICK_O)
e1:SetCode(EVENT_FREE_CHAIN)
e1:SetRange(LOCATION_HAND)
e1:SetCountLimit(1,{id,1})
e1:SetCondition(s.cond)
e1:SetCost(s.cost)
e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
e1:SetTarget(s.selftg)
e1:SetOperation(s.selfop)
c:RegisterEffect(e1)
local e2=Effect.CreateEffect(c)
e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
e2:SetCode(EVENT_SUMMON_SUCCESS)
e2:SetCountLimit(1,{id,2})
e2:SetProperty(EFFECT_FLAG_DELAY)
e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
e2:SetTarget(s.decktg)
e2:SetOperation(s.deckop)
c:RegisterEffect(e2)
local e4=e2:Clone()
e4:SetCode(EVENT_SPSUMMON_SUCCESS)
c:RegisterEffect(e4)
local e3=Effect.CreateEffect(c)
e3:SetType(EFFECT_TYPE_QUICK_O)
e3:SetCode(EVENT_FREE_CHAIN)
e3:SetRange(LOCATION_MZONE)
e3:SetCountLimit(1,{id,3})

e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
e3:SetTarget(s.handlinktg)
e3:SetOperation(s.handlinkop)
c:RegisterEffect(e3)

end
function s.ign(c) return c:IsSetCard(SET) and c:IsMonster() end
function s.sp(c,e,tp) return s.ign(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.selftg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND)
end
function s.selfop(e,tp) local c=e:GetHandler() if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sp,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,e:GetHandler(),e,tp) end end
function s.revop(e,tp) if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end local g=Duel.SelectMatchingCard(tp,s.sp,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,e:GetHandler(),e,tp) if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end end
function s.cond(e,tp) return not Duel.IsExistingMatchingCard(function(c) return not c:IsFaceup() or not s.ign(c) end,tp,LOCATION_MZONE,0,1,nil) end
function s.cf(c) return c:IsSetCard(SET) and c:IsAbleToGraveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_HAND,0,1,e:GetHandler()) end local g=Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_HAND,0,1,1,e:GetHandler()) Duel.SendtoGrave(g,REASON_COST) end
function s.df(c,e,tp) return not c:IsCode(id) and s.sp(c,e,tp) end
function s.decktg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.df,tp,LOCATION_DECK,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.deckop(e,tp) if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end local g=Duel.SelectMatchingCard(tp,s.df,tp,LOCATION_DECK,0,1,1,nil,e,tp) Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
function s.lf(c,mc,g) return c:IsRace(RACE_CYBERSE) and c:IsLinkSummonable(mc,g) end
function s.handlinktg(e,tp,eg,ep,ev,re,r,rp,chk) local c=e:GetHandler() local g=Duel.GetFieldGroup(tp,LOCATION_HAND,0) g:AddCard(c) if chk==0 then return Duel.IsExistingMatchingCard(s.lf,tp,LOCATION_EXTRA,0,1,nil,c,g) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.handlinkop(e,tp) local c=e:GetHandler() if not c:IsRelateToEffect(e) then return end local g=Duel.GetFieldGroup(tp,LOCATION_HAND,0) g:AddCard(c) local sg=Duel.SelectMatchingCard(tp,s.lf,tp,LOCATION_EXTRA,0,1,1,nil,c,g) if #sg>0 then Duel.LinkSummon(tp,sg:GetFirst(),c,g) end end
