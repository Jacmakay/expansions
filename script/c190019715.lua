local s,id=GetID()
local SET=0x135
function s.initial_effect(c)
local e1=Effect.CreateEffect(c)
e1:SetType(EFFECT_TYPE_IGNITION)
e1:SetCode(EVENT_FREE_CHAIN)
e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
e1:SetCountLimit(1,{id,1})
e1:SetCondition(function(e,tp) return Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and s.ign(c) end,tp,LOCATION_MZONE,0,1,nil) end)
e1:SetTarget(s.selftg)
e1:SetOperation(s.selfop)
c:RegisterEffect(e1)
local e2=Effect.CreateEffect(c)
e2:SetType(EFFECT_TYPE_IGNITION)
e2:SetCode(EVENT_FREE_CHAIN)
e2:SetRange(LOCATION_MZONE)
e2:SetCountLimit(1,{id,2})

e2:SetTarget(s.difftg)
e2:SetOperation(s.diffop)
c:RegisterEffect(e2)

end
function s.ign(c) return c:IsSetCard(SET) and c:IsMonster() end
function s.sp(c,e,tp) return s.ign(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.selftg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end end
function s.selfop(e,tp) local c=e:GetHandler() if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sp,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,e:GetHandler(),e,tp) end end
function s.revop(e,tp) if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end local g=Duel.SelectMatchingCard(tp,s.sp,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,e:GetHandler(),e,tp) if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end end
function s.df(c,e,tp) return s.sp(c,e,tp) and not c:IsAttribute(e:GetHandler():GetAttribute()) end
function s.difftg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.df,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end end
function s.diffop(e,tp) if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end local g=Duel.SelectMatchingCard(tp,s.df,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp) if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end end
-- Attribute wildcard is implemented by the receiving Link Monster group check.
