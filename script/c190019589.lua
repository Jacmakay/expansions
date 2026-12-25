local s,id=GetID()
function s.buff(c,code,v,turns)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(code) e:SetValue(v)
 e:SetReset(RESET_EVENT|RESETS_STANDARD|(turns and (RESET_PHASE|PHASE_END) or 0),turns or 1) c:RegisterEffect(e)
end
function s.protect(c,opp)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetProperty(EFFECT_FLAG_SINGLE_RANGE) e:SetRange(LOCATION_MZONE) e:SetCode(EFFECT_INDESTRUCTABLE_EFFECT) e:SetValue(function(e,re,rp) return not opp or rp~=e:GetHandlerPlayer() end) c:RegisterEffect(e)
end
function s.ign(c,n,ss)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1)
 e:SetCondition(function(e) return not ss or e:GetHandler():GetFlagEffect(id+1)>0 end)
 e:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,n) end Duel.DiscardDeck(tp,n,REASON_COST) end)
 e:SetOperation(s.op) c:RegisterEffect(e)
 if ss then local t=Effect.CreateEffect(c) t:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS) t:SetCode(EVENT_SPSUMMON_SUCCESS) t:SetOperation(function(e) local c=e:GetHandler() if ss~=2 or c:IsSummonType(SUMMON_TYPE_FUSION) then c:RegisterFlagEffect(id+1,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1) end end) c:RegisterEffect(t) end
end
function s.alt(c,limit)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE) e:SetCode(EFFECT_SPSUMMON_CONDITION) e:SetValue(function(e,se,sp,st) return (st&SUMMON_TYPE_FUSION)~=SUMMON_TYPE_FUSION or Duel.GetLP(sp)<=limit end) c:RegisterEffect(e)
 Fusion.AddContactProc(c,function(tp) if Duel.GetLP(tp)>limit or Duel.GetFlagEffect(tp,id)>0 then return Group.CreateGroup() end return Duel.GetMatchingGroup(function(x) return x:IsMonster() and x:IsAbleToDeckAsCost() end,tp,LOCATION_GRAVE,0,nil) end,function(g) local tp=c:GetControler() Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION) Duel.RegisterFlagEffect(tp,id,0,0,1) c:RegisterFlagEffect(id+2,RESET_EVENT|RESETS_STANDARD&~RESET_TOFIELD,0,1) end)
end
function s.nodamage(c,tp)
 if c:GetFlagEffect(id+2)==0 then return end
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_CHANGE_DAMAGE) e:SetProperty(EFFECT_FLAG_PLAYER_TARGET) e:SetTargetRange(0,1) e:SetValue(0) e:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(e,tp)
 local f=e:Clone() f:SetCode(EFFECT_NO_EFFECT_DAMAGE) Duel.RegisterEffect(f,tp)
end
function s.initial_effect(c) local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(EFFECT_SPSUMMON_PROC) a:SetProperty(EFFECT_FLAG_UNCOPYABLE) a:SetRange(LOCATION_HAND) a:SetCondition(function(e,c) if c==nil then return true end local tp=c:GetControler() return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(function(x) return x:IsFaceup() and (x:IsCode(160458001,190019471) or (x:IsRace(RACE_GALAXY) and x:IsAttribute(ATTRIBUTE_DARK))) end,tp,LOCATION_MZONE,0,1,nil) end) c:RegisterEffect(a) local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1) e:SetCost(s.cost) e:SetOperation(s.op) c:RegisterEffect(e) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) local g=Duel.GetMatchingGroup(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,e:GetHandler()) if chk==0 then return #g>0 end Duel.SendtoGrave(g:Select(tp,1,1,nil),REASON_COST) end
function s.op(e,tp) local c=e:GetHandler() local g=Duel.GetMatchingGroup(function(x) return x:IsMonster() and ((x:IsRace(RACE_GALAXY) and x:IsAttribute(ATTRIBUTE_DARK)) or (x:IsRace(RACE_CYBERSE) and x:IsAttribute(ATTRIBUTE_LIGHT))) end,tp,LOCATION_GRAVE,0,nil) if #g==0 then return end local tc=g:Select(tp,1,1,nil):GetFirst() s.buff(c,EFFECT_CHANGE_CODE,tc:GetCode(),1) local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil) local fg=Duel.GetMatchingGroup(function(x) return x:IsType(TYPE_FUSION) and x:IsRace(RACE_GALAXY) and x:IsAttribute(ATTRIBUTE_DARK) and x:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and x:CheckFusionMaterial(mg,nil,tp) end,tp,LOCATION_EXTRA,0,nil) if #fg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then local f=fg:Select(tp,1,1,nil):GetFirst() local mat=Duel.SelectFusionMaterial(tp,f,mg,nil,tp) f:SetMaterial(mat) Duel.SendtoGrave(mat,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION) if Duel.SpecialSummon(f,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then f:CompleteProcedure() end end end
