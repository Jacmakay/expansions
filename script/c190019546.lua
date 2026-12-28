local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_CANNOT_TO_DECK then slot=7
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019546,slot))
 return e
end
function s.ship(c) return c:IsCode(160007052,160448006) end
function s.fairy(c) return c:IsRace(RACE_FAIRY) and c:IsMonster() end
function s.union(c) return s.fairy(c) and c:IsType(TYPE_UNION) end
function s.recover(c) return (s.ship(c) or c:IsCode(190019544)) and c:IsAbleToHand() end
function s.seven(c) return s.fairy(c) and c:IsLevel(7) end
function s.mill(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,s.n) end
 Duel.DiscardDeck(tp,s.n,REASON_COST)
end
function s.discard(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end
function s.recycle(c) return s.fairy(c) and c:IsAbleToDeckAsCost() end
function s.shuffle(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.recycle,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.recycle,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.add(tp,f)
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) return true end
 return false
end
function s.atk(c,v)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetValue(v) e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(e)
end
function s.revivefilter(c,e,tp) return s.pick(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
function s.revive(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return nil end
 local g=Duel.SelectMatchingCard(tp,s.revivefilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 local tc=g:GetFirst() if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then return tc end
end
function s.handproc(c)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_SPSUMMON_PROC) e:SetProperty(EFFECT_FLAG_UNCOPYABLE) e:SetRange(LOCATION_HAND) e:SetCondition(s.handcon) c:RegisterEffect(e)
end
function s.handcon(e,c)
 if c==nil then return true end local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.handfilter,tp,LOCATION_GRAVE,0,1,nil)
end
function s.ign(c,cost,hard)
 local e=Effect.CreateEffect(c) e:SetDescription(aux.Stringid(id,0)) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end e:SetCost(cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e) return e
end
function s.initial_effect(c)
 c:EnableReviveLimit() s.ign(c,s.discard,false)
 for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE,EFFECT_INDESTRUCTABLE_EFFECT,EFFECT_CANNOT_TO_DECK}) do
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(code) e:SetCondition(s.con)
 if code==EFFECT_UPDATE_ATTACK or code==EFFECT_UPDATE_DEFENSE then e:SetValue(1000) else e:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end) end c:RegisterEffect(packProtectionHint(e)) end
end
function s.con(e) return Duel.IsExistingMatchingCard(s.ship,e:GetHandlerPlayer(),LOCATION_GRAVE,0,1,nil) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsCanTurnSet,tp,0,LOCATION_MZONE,1,nil) end end
function s.op(e,tp) local g=Duel.SelectMatchingCard(tp,Card.IsCanTurnSet,tp,0,LOCATION_MZONE,1,2,nil) if Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)>0 and e:GetHandler():IsRelateToEffect(e) then s.atk(e:GetHandler(),1000) end end
