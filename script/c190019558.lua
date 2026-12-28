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
 e:SetDescription(aux.Stringid(190019558,slot))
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
function s.initial_effect(c)
 c:EnableReviveLimit() Fusion.AddProcMix(c,true,true,190019450,190019367)
 s.protect(c,EFFECT_INDESTRUCTABLE_EFFECT,true) s.protect(c,EFFECT_CANNOT_TO_DECK,false)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_UPDATE_ATTACK) a:SetProperty(EFFECT_FLAG_SINGLE_RANGE) a:SetRange(LOCATION_MZONE) a:SetValue(function(e) return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),LOCATION_HAND,0)*500 end) c:RegisterEffect(a)
 local b=Effect.CreateEffect(c) b:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS) b:SetCode(EVENT_BATTLE_DESTROYING) b:SetOperation(s.battle) c:RegisterEffect(b)
 s.ign(c,s.cost,false)
end
function s.battle(e,tp)
 local x=e:GetHandler():GetBattleTarget() if not x or not x:IsControler(1-tp) then return end
 local code=x:GetOriginalCode()
 local a=Effect.CreateEffect(e:GetHandler()) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(EFFECT_UPDATE_ATTACK) a:SetTargetRange(0,LOCATION_MZONE) a:SetTarget(function(e,c) return c:IsFaceup() and c:GetOriginalCode()==code end) a:SetValue(-1000) Duel.RegisterEffect(a,tp)
end
function s.sp(c) return c:IsSpell() and c:IsAbleToDeckAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.sp,tp,LOCATION_GRAVE,0,1,nil) and Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE,0,2,nil) end
 local g=Duel.SelectMatchingCard(tp,s.sp,tp,LOCATION_GRAVE,0,1,1,nil) g:Merge(Duel.SelectMatchingCard(tp,s.rec,tp,LOCATION_GRAVE,0,1,1,g)) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end end
function s.op(e,tp)
 Duel.Draw(tp,2,REASON_EFFECT)
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil) for x in aux.Next(g) do s.atk(x,-2000,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN) end
 local c=e:GetHandler() if c:IsFaceup() then local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_EXTRA_ATTACK_MONSTER) a:SetValue(2) a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(a) end
end
