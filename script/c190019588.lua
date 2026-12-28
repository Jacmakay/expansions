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
 e:SetDescription(aux.Stringid(190019588,slot))
 return e
end
function s.buff(c,code,v,turns)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(code) e:SetValue(v)
 e:SetReset(RESET_EVENT|RESETS_STANDARD|(turns and (RESET_PHASE|PHASE_END) or 0),turns or 1) c:RegisterEffect(packProtectionHint(e))
end
function s.protect(c,opp)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetProperty(EFFECT_FLAG_SINGLE_RANGE) e:SetRange(LOCATION_MZONE) e:SetCode(EFFECT_INDESTRUCTABLE_EFFECT) e:SetValue(function(e,re,rp) return not opp or rp~=e:GetHandlerPlayer() end) c:RegisterEffect(packProtectionHint(e))
end
function s.ign(c,n,ss)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1)
 e:SetCondition(function(e) return not ss or e:GetHandler():GetFlagEffect(id+1)>0 end)
 e:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,n) end Duel.DiscardDeck(tp,n,REASON_COST) end)
 e:SetOperation(s.op) c:RegisterEffect(packProtectionHint(e))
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
function s.mat(c) return c:IsLevel(7) end
function s.initial_effect(c) c:EnableReviveLimit() Fusion.AddProcMix(c,true,true,190019217,s.mat,s.mat) Fusion.AddContactProc(c,function(tp) return Duel.GetMatchingGroup(function(x) return x:IsFaceup() and x:IsAbleToDeckAsCost() end,tp,LOCATION_MZONE,0,nil) end,function(g) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION) end) s.protect(c,false) local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_CANNOT_TO_DECK) a:SetValue(function(e,tc,rp,r) return (r&REASON_EFFECT)~=0 end) c:RegisterEffect(packProtectionHint(a)) local b=Effect.CreateEffect(c) b:SetType(EFFECT_TYPE_FIELD) b:SetCode(EFFECT_PATRICIAN_OF_DARKNESS) b:SetRange(LOCATION_MZONE) b:SetProperty(EFFECT_FLAG_PLAYER_TARGET) b:SetTargetRange(0,1) c:RegisterEffect(b) s.ign(c,2,false) end
function s.op(e,tp) local c=e:GetHandler() local g=Duel.GetMatchingGroup(function(x) return x:IsMonster() and x:IsLevel(7) and x:IsAbleToDeck() end,tp,LOCATION_GRAVE,0,nil) local all=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_GRAVE,0,nil) local same=all:Filter(function(x) return all:FilterCount(Card.IsCode,nil,x:GetCode())>=3 end,nil) local o=Duel.SelectEffect(tp,{#g>=2,aux.Stringid(id,0)},{#same>=3,aux.Stringid(id,1)},{#g>=5,aux.Stringid(id,2)}) if o==1 then if Duel.SendtoDeck(g:Select(tp,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==2 then s.buff(c,EFFECT_SET_ATTACK_FINAL,c:GetAttack()*2,1) end elseif o==2 then local x=same:Select(tp,1,1,nil):GetFirst() local a=all:Filter(Card.IsCode,nil,x:GetCode()) if Duel.SendtoDeck(a:Select(tp,3,3,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==3 then Duel.Damage(1-tp,3000,REASON_EFFECT) end elseif o==3 then if Duel.SendtoDeck(g:Select(tp,5,5,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==5 then s.buff(c,EFFECT_SET_ATTACK_FINAL,5000,1) s.buff(c,EFFECT_EXTRA_ATTACK_MONSTER,4,1) end end end
