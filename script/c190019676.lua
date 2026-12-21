local s,id=GetID()
local BOTON=160208031
local TUBARDICHE=160208025
local BALLET=160208033
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,TUBARDICHE,BOTON)
 Fusion.AddContactProc(c,s.contact,s.contactop,nil,nil,SUMMON_TYPE_FUSION,nil,false)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1,id) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)

end
function s.contact(tp) return Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsAbleToDeckOrExtraAsCost() end,tp,LOCATION_MZONE,0,nil) end
function s.contactop(g,tp) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,nil),REASON_COST) end
function s.af(c) return (c:GetOriginalCode()==190019677 or (BALLET~=0 and c:IsCode(BALLET))) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end end
function s.op(e,tp) local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil) for c in aux.Next(g) do s.boost(c,EFFECT_UPDATE_ATTACK,-2500,RESET_PHASE|PHASE_END,2) s.boost(c,EFFECT_UPDATE_DEFENSE,-2500,RESET_PHASE|PHASE_END,2) end if #g>0 and s.optional(tp,s.af) then Duel.BreakEffect() if s.add(tp,s.af) then Duel.Draw(tp,1,REASON_EFFECT) end end end

function s.add(tp,f) local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil) if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) return true end return false end
function s.optional(tp,f) return Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) end
function s.boost(c,code,v,reset,count) local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(code) e:SetValue(v) e:SetReset(RESET_EVENT|RESETS_STANDARD|reset,count or 1) c:RegisterEffect(e) end
