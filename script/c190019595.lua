local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019595,slot))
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
 e:SetTarget(s.actcheck) e:SetOperation(s.op) c:RegisterEffect(packProtectionHint(e))
 if ss then local t=Effect.CreateEffect(c) t:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS) t:SetCode(EVENT_SPSUMMON_SUCCESS) t:SetOperation(function(e) local c=e:GetHandler() if ss~=2 or c:IsSummonType(SUMMON_TYPE_FUSION) or c:GetFlagEffect(id+2)>0 then c:RegisterFlagEffect(id+1,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1) end end) c:RegisterEffect(t) end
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
function s.initial_effect(c)
 c:EnableReviveLimit() Fusion.AddProcMix(c,true,true,160425001,190019478) s.alt(c,4000) s.protect(c,false) s.ign(c,3,2)
end
function s.op(e,tp)
 local c=e:GetHandler() local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 if #g>0 then local sg=g:Select(tp,1,math.min(3,#g),nil) local names={} for tc in aux.Next(sg) do names[tc:GetOriginalCode()]=true end
 for _,code in ipairs({EFFECT_SET_ATTACK_FINAL,EFFECT_SET_DEFENSE_FINAL,EFFECT_CANNOT_TRIGGER}) do
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(code) a:SetTargetRange(0,LOCATION_MZONE) a:SetTarget(function(e,x) return x:IsFaceup() and names[x:GetOriginalCode()] end) a:SetValue(code==EFFECT_CANNOT_TRIGGER and 1 or 0) a:SetReset(RESET_PHASE|PHASE_END,2) Duel.RegisterEffect(packProtectionHint(a),tp) end end
 s.nodamage(c,tp)
end

function s.actcheck(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
