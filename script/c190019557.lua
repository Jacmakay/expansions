local s,id=GetID()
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
s.n=2
function s.initial_effect(c)
 s.name(c,190019367,LOCATION_MZONE|LOCATION_GRAVE)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(EFFECT_SUMMON_PROC) e:SetProperty(EFFECT_FLAG_UNCOPYABLE) e:SetCondition(function(e,c) if c==nil then return true end return Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0 end) c:RegisterEffect(e)
 local f=Fusion.CreateSummonEff({handler=c,fusfilter=function(x) return x:IsRace(RACE_DIVINE) end,matfilter=Fusion.OnFieldMat,extrafil=function(e,tp,mg) return Duel.GetMatchingGroup(Card.IsMonster,tp,LOCATION_HAND,0,nil) end})
 f:SetType(EFFECT_TYPE_IGNITION) f:SetRange(LOCATION_MZONE) f:SetCountLimit(1,id,EFFECT_COUNT_CODE_SINGLE) f:SetCost(s.mill) c:RegisterEffect(f)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_IGNITION) a:SetRange(LOCATION_MZONE) a:SetCountLimit(1,id,EFFECT_COUNT_CODE_SINGLE) a:SetCost(s.mill) a:SetTarget(s.tg) a:SetOperation(s.op) c:RegisterEffect(a)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end end
function s.op(e,tp)
 local c=e:GetHandler() if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 local reset=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_UPDATE_ATTACK) a:SetValue(function() return Duel.GetFieldGroupCount(tp,LOCATION_HAND|LOCATION_ONFIELD,0)*1000 end) a:SetReset(reset) c:RegisterEffect(a)
 local b=Effect.CreateEffect(c) b:SetType(EFFECT_TYPE_FIELD) b:SetCode(EFFECT_UPDATE_ATTACK) b:SetRange(LOCATION_MZONE) b:SetTargetRange(0,LOCATION_MZONE) b:SetTarget(function(e,x) return x:IsFaceup() end) b:SetValue(-1000) b:SetReset(reset) c:RegisterEffect(b)
 local d=Effect.CreateEffect(c) d:SetType(EFFECT_TYPE_FIELD) d:SetCode(EFFECT_CANNOT_ACTIVATE) d:SetRange(LOCATION_MZONE) d:SetProperty(EFFECT_FLAG_PLAYER_TARGET) d:SetTargetRange(0,1) d:SetValue(function(e,re) local x=re:GetHandler() return re:IsActiveType(TYPE_MONSTER) and x:IsLocation(LOCATION_MZONE) and x:IsFaceup() and x:GetAttack()==0 end) d:SetReset(reset) c:RegisterEffect(d)
 local z=Effect.CreateEffect(c) z:SetType(EFFECT_TYPE_SINGLE) z:SetCode(EFFECT_NO_BATTLE_DAMAGE) z:SetValue(1) z:SetReset(reset) c:RegisterEffect(z)
end
