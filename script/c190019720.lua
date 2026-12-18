local s,id=GetID()
local SET=0x135
function s.initial_effect(c)
local e1=Effect.CreateEffect(c)
e1:SetType(EFFECT_TYPE_ACTIVATE)
e1:SetCode(EVENT_FREE_CHAIN)
e1:SetCountLimit(1,{id,1})

e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
e1:SetTarget(s.searchtg)
e1:SetOperation(s.searchop)
c:RegisterEffect(e1)
local e2=Effect.CreateEffect(c)
e2:SetType(EFFECT_TYPE_FIELD)
e2:SetCode(EFFECT_UPDATE_ATTACK)
e2:SetRange(LOCATION_FZONE)
e2:SetTargetRange(LOCATION_MZONE,0)
e2:SetTarget(function(e,c) return c:IsRace(RACE_CYBERSE) end)
e2:SetValue(s.atk)
c:RegisterEffect(e2)
local e3=Effect.CreateEffect(c)
e3:SetType(EFFECT_TYPE_IGNITION)
e3:SetCode(EVENT_FREE_CHAIN)
e3:SetRange(LOCATION_FZONE)
e3:SetCountLimit(1,{id,3})

e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
e3:SetTarget(s.revtg)
e3:SetOperation(s.revop)
c:RegisterEffect(e3)

end
function s.ign(c) return c:IsSetCard(SET) and c:IsMonster() end
function s.sp(c,e,tp) return s.ign(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.selftg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end end
function s.selfop(e,tp) local c=e:GetHandler() if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sp,tp,LOCATION_GRAVE,0,1,e:GetHandler(),e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.revop(e,tp) if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end local g=Duel.SelectMatchingCard(tp,s.sp,tp,LOCATION_GRAVE,0,1,1,e:GetHandler(),e,tp) if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end end
function s.searchtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 -- The search is optional and chosen when this card resolves.
 if Duel.IsExistingMatchingCard(s.th,tp,LOCATION_DECK,0,1,nil) then
  local info=Duel.SetPossibleOperationInfo or Duel.SetOperationInfo
  info(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 end
end
function s.th(c) return s.ign(c) and c:IsAbleToHand() end
function s.searchop(e,tp) if Duel.IsExistingMatchingCard(s.th,tp,LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then local g=Duel.SelectMatchingCard(tp,s.th,tp,LOCATION_DECK,0,1,1,nil) Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end end
function s.atk(e,c) local g=Duel.GetMatchingGroup(Card.IsMonster,e:GetHandlerPlayer(),LOCATION_GRAVE,0,nil) local a=0 for tc in aux.Next(g) do a=a|tc:GetAttribute() end local n=0 while a>0 do n=n+(a&1) a=a>>1 end return n*300 end
