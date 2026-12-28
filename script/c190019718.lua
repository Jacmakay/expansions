local s,id=GetID()
local SET=0x135
local SET_STARDUST=0xa3
local SET_SHOOTING=0xa50
s.listed_series={SET,SET_STARDUST,SET_SHOOTING}
function s.initial_effect(c)
c:EnableReviveLimit()
Link.AddProcedure(c,nil,2,4,function(g) return g:IsExists(s.mat,1,nil) end)
local e1=Effect.CreateEffect(c)
e1:SetType(EFFECT_TYPE_QUICK_O)
e1:SetDescription(aux.Stringid(id,9))
e1:SetCode(EVENT_CHAINING)
e1:SetRange(LOCATION_MZONE)
e1:SetCountLimit(1,{id,1})
e1:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return rp~=tp and Duel.IsChainNegatable(ev) end)
e1:SetCost(s.cost)
e1:SetTarget(s.negtg)
e1:SetOperation(s.negop)
c:RegisterEffect(e1)

end
-- Include the custom Shooting archetype and official Shooting monsters
-- that do not have the custom setcode in the standard database.
function s.mat(c)
 return c:IsSetCard(SET) or c:IsSetCard(SET_STARDUST) or c:IsSetCard(SET_SHOOTING)
  or c:IsCode(24696097,35952884,40939228,68431965,63180841,33897356)
end
function s.cf(c) return c:IsAbleToRemoveAsCost() and ((c:IsSetCard(SET) and c:IsType(TYPE_LINK)) or (c:IsRace(RACE_DRAGON) and c:IsType(TYPE_SYNCHRO))) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) local c=e:GetHandler() if chk==0 then return c:IsAbleToRemoveAsCost() and Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,1,nil) end local g=Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,1,1,nil) Duel.Remove(g,POS_FACEUP,REASON_COST) if Duel.Remove(c,POS_FACEUP,REASON_COST+REASON_TEMPORARY)>0 then local x=Effect.CreateEffect(c) x:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS) x:SetCode(EVENT_PHASE+PHASE_END) x:SetCountLimit(1) x:SetReset(RESET_PHASE+PHASE_END) x:SetOperation(function() Duel.ReturnToField(c) end) Duel.RegisterEffect(x,tp) end end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0) end
function s.negop(e,tp,eg,ep,ev,re) if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then Duel.Destroy(eg,REASON_EFFECT) end end
