local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_CANNOT_TO_HAND then slot=7
 elseif code==EFFECT_CANNOT_TO_DECK then slot=15
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019559,slot))
 return e
end
function s.ign(c,cost,hard)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE)
 if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end
 e:SetCost(cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
end
function s.mill(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,s.n) end
 Duel.DiscardDeck(tp,s.n,REASON_COST)
end
function s.rec(c) return c:IsAbleToDeckAsCost() end
function s.recycle(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE,0,s.n,nil) end
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.rec,tp,LOCATION_GRAVE,0,s.n,s.n,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.name(c,code,range)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(EFFECT_CHANGE_CODE) e:SetProperty(EFFECT_FLAG_SINGLE_RANGE) e:SetRange(range) e:SetValue(code) c:RegisterEffect(e)
end
function s.atk(c,v,reset)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetValue(v) e:SetReset(reset or (RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)) c:RegisterEffect(e)
end
function s.rf(c,e,tp) return s.pick(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
function s.canrev(e,tp,opp) return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.rf,tp,LOCATION_GRAVE,opp or 0,1,nil,e,tp) end
function s.rev(e,tp,opp)
 if not s.canrev(e,tp,opp) then return nil end
 local c=Duel.SelectMatchingCard(tp,s.rf,tp,LOCATION_GRAVE,opp or 0,1,1,nil,e,tp):GetFirst()
 if c and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then return c end
end
function s.add(tp,f)
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) return true end
end
function s.protect(c,code,opponent)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetProperty(EFFECT_FLAG_SINGLE_RANGE) e:SetRange(LOCATION_MZONE) e:SetCode(code) e:SetValue(function(e,re,r,rp) return not opponent or rp~=e:GetHandlerPlayer() end) c:RegisterEffect(packProtectionHint(e))
end
s.n=2
function s.initial_effect(c)
 s.name(c,190019450,LOCATION_MZONE|LOCATION_GRAVE) s.protect(c,EFFECT_INDESTRUCTABLE_EFFECT,true) s.protect(c,EFFECT_CANNOT_TO_HAND,false) s.protect(c,EFFECT_CANNOT_TO_DECK,false)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(EFFECT_SPSUMMON_PROC) a:SetProperty(EFFECT_FLAG_UNCOPYABLE) a:SetRange(LOCATION_HAND) a:SetCondition(s.sc) a:SetOperation(s.so) c:RegisterEffect(a)
 s.ign(c,s.mill,true)
end
function s.dis(c) return c:IsRace(RACE_SPELLCASTER|RACE_PYRO|RACE_AQUA|RACE_THUNDER) and c:IsAbleToGraveAsCost() end
function s.sc(e,c) if c==nil then return true end local tp=c:GetControler() return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.dis,tp,LOCATION_HAND,0,1,c) end
function s.so(e,tp) Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.dis,tp,LOCATION_HAND,0,1,1,e:GetHandler()),REASON_COST) end
function s.pick(c) return c:IsRace(RACE_DIVINE) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return s.canrev(e,tp) and Duel.IsPlayerCanDraw(tp,1) end end
function s.op(e,tp) if s.rev(e,tp) then Duel.Draw(tp,1,REASON_EFFECT) if e:GetHandler():IsFaceup() then s.atk(e:GetHandler(),Duel.GetMatchingGroupCount(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)*200) end end end
