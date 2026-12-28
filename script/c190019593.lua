local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019593,slot))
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
function s.mat(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE|ATTRIBUTE_WIND) end
function s.initial_effect(c)
 c:EnableReviveLimit() Fusion.AddProcMix(c,true,true,190019235,190019246,s.mat,s.mat) s.alt(c,4000) s.ign(c,5,2)
end
function s.op(e,tp)
 local c=e:GetHandler() s.buff(c,EFFECT_UPDATE_ATTACK,Duel.GetFieldGroupCount(tp,LOCATION_GRAVE,0)*100,2) s.buff(c,EFFECT_INDESTRUCTABLE_EFFECT,function(e,re,rp) return rp==1-tp end,2)
 Duel.Destroy(Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD):Filter(function(x) return x~=c end,nil),REASON_EFFECT)
 local g=Duel.GetMatchingGroup(function(x) return x:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK,1-tp) end,tp,0,LOCATION_GRAVE,nil)
 local n=math.min(3,#g,Duel.GetLocationCount(1-tp,LOCATION_MZONE)) if n>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then for tc in aux.Next(g:Select(tp,1,n,nil)) do if Duel.SpecialSummonStep(tc,0,tp,1-tp,false,false,POS_FACEUP_ATTACK) then s.buff(tc,EFFECT_SET_ATTACK_FINAL,0) end end Duel.SpecialSummonComplete() end
 if c:GetMaterial():IsExists(function(x) return x.IsMaximumMode and x:IsMaximumMode() end,1,nil) then local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS) a:SetCode(EVENT_BATTLE_DESTROYING) a:SetOperation(function() Duel.Recover(tp,1000,REASON_EFFECT) end) a:SetReset(RESET_EVENT|RESETS_STANDARD) c:RegisterEffect(a) end s.nodamage(c,tp)
end
