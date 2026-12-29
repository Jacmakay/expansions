-- Six Samurai Soul- Eclipse Shogun
local s,id=GetID()
local B=0x3
s.listed_series={0x3d,0x16d}
function s.initial_effect(c)
 c:EnableReviveLimit()
 c:EnableCounterPermit(B)
 Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(function(mc) return mc:IsRace(RACE_WARRIOR) end),1,99)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_COUNTER)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetCountLimit(1,{id,0})
 e1:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) end)
 e1:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return e:GetHandler():IsCanAddCounter(B,5) end end)
 e1:SetOperation(function(e) local c=e:GetHandler() if c:IsRelateToEffect(e) and c:IsFaceup() then c:AddCounter(B,5) end end)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EFFECT_UPDATE_ATTACK)
 e2:SetValue(function(e) return 300*Duel.GetCounter(e:GetHandlerPlayer(),1,0,B) end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_NEGATE|CATEGORY_DESTROY)
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_CHAINING)
 e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DAMAGE_CAL)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCountLimit(1,{id,1})
 e3:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp and Duel.IsChainNegatable(ev) end)
 e3:SetCost(s.negcost)
 e3:SetTarget(s.negtg)
 e3:SetOperation(s.negop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,2))
 e4:SetCategory(CATEGORY_REMOVE)
 e4:SetType(EFFECT_TYPE_QUICK_O)
 e4:SetCode(EVENT_FREE_CHAIN)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCountLimit(1,{id,2})
 e4:SetCost(s.bancost)
 e4:SetTarget(s.bantg)
 e4:SetOperation(s.banop)
 c:RegisterEffect(e4)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,B,2,REASON_COST) end
 Duel.RemoveCounter(tp,1,0,B,2,REASON_COST)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
 if re:GetHandler():IsRelateToEffect(re) then Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0) end
end
function s.negop(e,tp,eg,ep,ev,re)
 if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then Duel.Destroy(re:GetHandler(),REASON_EFFECT) end
end
function s.bancost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,B,3,REASON_COST) end
 Duel.RemoveCounter(tp,1,0,B,3,REASON_COST)
end
function s.bantg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.banop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,2,nil)
 if #g>0 then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
end
