local s,id=GetID()
local BOTON=160208031
local TUBARDICHE=160208025
local BALLET=160208033
function s.initial_effect(c)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(EFFECT_SPSUMMON_PROC) a:SetProperty(EFFECT_FLAG_UNCOPYABLE) a:SetRange(LOCATION_HAND) a:SetCondition(function(e,c) if c==nil then return true end local tp=c:GetControler() return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and (Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and s.wind(c) end,tp,LOCATION_MZONE,0,1,nil)) end) c:RegisterEffect(a)
 if TUBARDICHE~=0 then local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_CHANGE_CODE) a:SetProperty(EFFECT_FLAG_SINGLE_RANGE) a:SetRange(LOCATION_MZONE|LOCATION_GRAVE) a:SetValue(TUBARDICHE) c:RegisterEffect(a) end
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)

end
function s.cf(c) return s.wind(c) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,3,nil) end Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,3,3,nil),nil,SEQ_DECKSHUFFLE,REASON_COST) end
function s.sf(c,e,tp) return ((c:GetOriginalCode()==190019674 or c:GetOriginalCode()==190019678) or (BOTON~=0 and c:IsCode(BOTON))) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sf,tp,LOCATION_GRAVE,0,1,nil,e,tp) end end
function s.op(e,tp) if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end local g=Duel.SelectMatchingCard(tp,s.sf,tp,LOCATION_GRAVE,0,1,1,nil,e,tp) if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 and Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_SZONE,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then Duel.BreakEffect() if Duel.Destroy(Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_SZONE,1,1,nil),REASON_EFFECT)>0 then Duel.Draw(tp,1,REASON_EFFECT) end end end

function s.wind(c) return c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_WARRIOR) and c:IsMonster() end
