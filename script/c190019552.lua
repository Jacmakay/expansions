local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019552,slot))
 return e
end
local V,N,W=190019091,190019548,190019555
function s.gz(c) return c:IsMonster() and c:IsRace(RACE_GALAXY|RACE_ZOMBIE) end
function s.rec(c) return s.gz(c) and c:IsAbleToDeckAsCost() end
function s.recycle(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.rec,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.mill(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,s.n) end
 Duel.DiscardDeck(tp,s.n,REASON_COST)
end
function s.add(tp,f)
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g==0 then return false end
 if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) return true end
 return false
end
function s.rf(c,e,tp) return s.pick(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
function s.canrev(e,tp) return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.rf,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
function s.rev(e,tp) if not s.canrev(e,tp) then return false end
 local g=Duel.SelectMatchingCard(tp,s.rf,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 return Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 end
function s.ign(c,cost,hard,spell)
 local e=Effect.CreateEffect(c) e:SetDescription(aux.Stringid(id,0))
 if spell then e:SetType(EFFECT_TYPE_ACTIVATE) e:SetCode(EVENT_FREE_CHAIN) else e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) end
 if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end
 if cost then e:SetCost(cost) end e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e) return e
end
function s.contact(c,a,b)
 c:EnableReviveLimit() Fusion.AddProcMix(c,true,true,a,b)
 Fusion.AddContactProc(c,function(tp) return Duel.GetMatchingGroup(function(x) return x:IsFaceup() and x:IsAbleToDeckAsCost() end,tp,LOCATION_MZONE,0,nil) end,function(g) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION) end)
end
function s.initial_effect(c) c:EnableReviveLimit() local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(EFFECT_INDESTRUCTABLE_EFFECT) e:SetValue(1) c:RegisterEffect(packProtectionHint(e)) s.ign(c,s.cost,false) end
function s.normal(c) return c:IsMonster() and c:IsType(TYPE_NORMAL) and c:IsAbleToDeckAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.normal,tp,LOCATION_GRAVE,0,1,nil) end Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.normal,tp,LOCATION_GRAVE,0,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_COST) end
function s.pf(c) return c:IsFaceup() and c:IsCanTurnSet() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.pf,tp,0,LOCATION_MZONE,1,nil) end end
function s.op(e,tp) local g=Duel.GetMatchingGroup(s.pf,tp,0,LOCATION_MZONE,nil) if Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)>0 then local c=e:GetHandler() if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end local q=Effect.CreateEffect(c) q:SetType(EFFECT_TYPE_SINGLE) q:SetCode(EFFECT_EXTRA_ATTACK_MONSTER) q:SetValue(2) q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(q) end end
