-- Overlimit Nova Dragon
local s,id=GetID()
local GENESIS=190019742
s.listed_names={GENESIS}
s.listed_series={0x3d,0x16d}
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,s.tunermat,1,1,Synchro.NonTuner(nil),2,99,nil,nil,nil,s.ntcheck)
 local proc=Effect.CreateEffect(c)
 proc:SetDescription(aux.Stringid(id,0))
 proc:SetType(EFFECT_TYPE_FIELD)
 proc:SetCode(EFFECT_SPSUMMON_PROC)
 proc:SetProperty(EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_IGNORE_IMMUNE)
 proc:SetRange(LOCATION_EXTRA)
 proc:SetCondition(s.altcon)
 proc:SetTarget(s.alttg)
 proc:SetOperation(s.altop)
 proc:SetValue(SUMMON_TYPE_SYNCHRO)
 c:RegisterEffect(proc)
 local im=Effect.CreateEffect(c)
 im:SetType(EFFECT_TYPE_SINGLE)
 im:SetCode(EFFECT_IMMUNE_EFFECT)
 im:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 im:SetRange(LOCATION_MZONE)
 im:SetValue(function(e,te) return te:GetOwnerPlayer()~=e:GetHandlerPlayer() and te:IsActivated() end)
 c:RegisterEffect(im)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,1))
 e1:SetCategory(CATEGORY_REMOVE)
 e1:SetType(EFFECT_TYPE_QUICK_O)
 e1:SetCode(EVENT_CHAINING)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1,id)
 e1:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp end)
 e1:SetTarget(s.bantg)
 e1:SetOperation(s.banop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) end)
 e2:SetOperation(s.attacks)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EVENT_ATTACK_ANNOUNCE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCondition(function(e) return Duel.GetAttacker()==e:GetHandler() end)
 e3:SetOperation(function(e) local p=e:GetHandlerPlayer() Duel.SetLP(p,math.max(0,Duel.GetLP(p)-1000)) end)
 c:RegisterEffect(e3)
end
function s.tunermat(c) return c:IsCode(GENESIS) end
-- Check the non-Tuner group, not the named Tuner.
function s.ntcheck(g,sc,tp) return g:IsExists(Card.IsType,1,nil,TYPE_SYNCHRO) end
function s.base(c,sc) return c:IsFaceup() and c:IsCanBeSynchroMaterial(sc) and c:IsAbleToGraveAsCost() end
function s.gfilter(c,sc) return s.base(c,sc) and c:IsCode(GENESIS) end
function s.synfilter(c,sc) return s.base(c,sc) and c:IsType(TYPE_SYNCHRO) and c:IsLevel(10,12) end
function s.pool(tp,sc,mg)
 local g=Duel.GetMatchingGroup(s.base,tp,LOCATION_MZONE,0,nil,sc)
 if mg then
  if type(mg)=="Card" then g=g:Filter(function(c) return c==mg end,nil)
  else g=g:Filter(function(c) return mg:IsContains(c) end,nil) end
 end
 return g
end
function s.pair(sc,gen,other,tp,must)
 if not s.synfilter(other,sc) or gen==other then return false end
 local g=Group.FromCards(gen,other)
 if must then
  if type(must)=="Card" then if not g:IsContains(must) then return false end
  elseif not g:Includes(must) then return false end
 end
 return Duel.GetLocationCountFromEx(tp,tp,g,sc)>0
end
function s.pickgen(gen,g,sc,tp,must)
 return s.gfilter(gen,sc) and g:IsExists(function(other) return s.pair(sc,gen,other,tp,must) end,1,gen)
end
function s.altcon(e,c,must,mg,min,max)
 if c==nil then return true end
 if (min and min>2) or (max and max>0 and max<2) then return false end
 local tp=c:GetControler()
 local g=s.pool(tp,c,mg)
 return g:IsExists(s.pickgen,1,nil,g,c,tp,must)
end
function s.alttg(e,tp,eg,ep,ev,re,r,rp,chk,c,must,mg,min,max)
 local g=s.pool(tp,c,mg)
 if chk==0 then return g:IsExists(s.pickgen,1,nil,g,c,tp,must) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)
 local sg=g:FilterSelect(tp,s.pickgen,1,1,nil,g,c,tp,must)
 local gen=sg:GetFirst()
 if not gen then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)
 local og=g:FilterSelect(tp,function(other) return s.pair(c,gen,other,tp,must) end,1,1,gen)
 if #og==0 then return false end
 sg:Merge(og)
 sg:KeepAlive()
 e:SetLabelObject(sg)
 return true
end
function s.altop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=e:GetLabelObject()
 if not g then return end
 c:SetMaterial(g)
 Duel.SendtoGrave(g,REASON_MATERIAL|REASON_SYNCHRO)
 g:DeleteGroup()
end
function s.bantg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.banop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,3,nil)
 if #g>0 then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
end
function s.attacks(e,tp)
 local c=e:GetHandler()
 local n=c:GetMaterial():FilterCount(Card.IsType,nil,TYPE_SYNCHRO)
 if n<2 then return end
 local extra=Effect.CreateEffect(c)
 extra:SetType(EFFECT_TYPE_SINGLE)
 extra:SetCode(EFFECT_EXTRA_ATTACK)
 extra:SetValue(n-1)
 extra:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(extra)
end
