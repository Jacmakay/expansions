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
 e:SetDescription(aux.Stringid(190019560,slot))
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
s.n=3
function s.initial_effect(c)
 c:EnableReviveLimit() s.name(c,160024037,LOCATION_ALL) s.protect(c,EFFECT_INDESTRUCTABLE_EFFECT,false)
 for _,ev in ipairs({EVENT_SUMMON_SUCCESS,EVENT_SPSUMMON_SUCCESS}) do
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) a:SetCode(ev) a:SetRange(LOCATION_MZONE) a:SetOperation(s.lock) c:RegisterEffect(packProtectionHint(a)) end
 s.ign(c,s.mill,false)
end
function s.lock(e,tp,eg)
 if not eg:IsExists(function(c) return c:IsControler(tp) and c:IsFaceup() and c:IsRace(RACE_BEASTWARRIOR) end,1,nil) then return end
 local a=Effect.CreateEffect(e:GetHandler()) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(EFFECT_CANNOT_ACTIVATE) a:SetProperty(EFFECT_FLAG_PLAYER_TARGET) a:SetTargetRange(0,1) a:SetValue(function(e,re) return re:IsActiveType(TYPE_TRAP) end) a:SetReset(RESET_CHAIN) Duel.RegisterEffect(a,tp)
end
function s.pick(c) return c:IsCode(190019379,160024008,160024108) end
function s.df(c,def) return c:IsFaceup() and c:GetAttack()<def end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.df,tp,0,LOCATION_MZONE,1,nil,e:GetHandler():GetDefense()) end end
function s.op(e,tp)
 local c=e:GetHandler() if not c:IsFaceup() then return end
 Duel.Destroy(Duel.GetMatchingGroup(s.df,tp,0,LOCATION_MZONE,nil,c:GetDefense()),REASON_EFFECT)
 if s.canrev(e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then local x=s.rev(e,tp) if not x then return end
 s.atk(x,4000,RESET_EVENT|RESETS_STANDARD)
 for _,code in ipairs({EFFECT_INDESTRUCTABLE_EFFECT,EFFECT_CANNOT_TO_HAND,EFFECT_CANNOT_TO_DECK}) do local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(code) a:SetValue(1) a:SetReset(RESET_EVENT|RESETS_STANDARD) x:RegisterEffect(packProtectionHint(a)) end end
end
