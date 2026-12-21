local s,id=GetID()
local BOTON=160208031
local TUBARDICHE=160208025
local BALLET=160208033
function s.initial_effect(c)
 c:EnableReviveLimit()
 if BOTON~=0 then local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_CHANGE_CODE) a:SetProperty(EFFECT_FLAG_SINGLE_RANGE) a:SetRange(LOCATION_MZONE|LOCATION_GRAVE) a:SetValue(BOTON) c:RegisterEffect(a) end
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)

end
function s.cf(c) return Card.IsSpell(c) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,2,nil) end Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST) end
function s.af(c)
 return c:IsSpell() and c:IsAbleToHand() and (c:IsCode(CARD_FUSION,BALLET,160004045,160005061,160011055,160022043,160203037,160203038,160208034) or c:IsOriginalCode(190019677))
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsCanChangePosition,tp,0,LOCATION_MZONE,1,nil) end end
function s.op(e,tp) local c=e:GetHandler() local g=Duel.SelectMatchingCard(tp,Card.IsCanChangePosition,tp,0,LOCATION_MZONE,1,1,nil) if #g==0 then return end Duel.ChangePosition(g,POS_FACEUP_DEFENSE) if c:IsRelateToEffect(e) then s.boost(c,EFFECT_UPDATE_ATTACK,1000,RESET_PHASE|PHASE_END) s.boost(c,EFFECT_PIERCE,1,RESET_PHASE|PHASE_END) end if s.optional(tp,s.af) then Duel.BreakEffect() s.add(tp,s.af) end end

function s.add(tp,f) local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil) if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) return true end return false end
function s.optional(tp,f) return Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) end
function s.boost(c,code,v,reset,count) local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(code) e:SetValue(v) e:SetReset(RESET_EVENT|RESETS_STANDARD|reset,count or 1) c:RegisterEffect(e) end
