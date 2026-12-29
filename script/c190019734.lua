-- Six Samurai Soul-Blade Master
local s,id=GetID()
local B=0x3
local A,S=0x3d,0x16d
s.listed_series={A,S}
s.listed_names={20001444}
function s.initial_effect(c)
 c:EnableCounterPermit(B)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(LOCATION_HAND)
 e:SetCountLimit(1,{id,0})
 e:SetCondition(s.hcon)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_COUNTER)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetCountLimit(1,{id,1})
 e1:SetTarget(s.dtg)
 e1:SetOperation(s.dop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOKEN)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,2})
 e2:SetCost(s.tcost)
 e2:SetTarget(s.ttg)
 e2:SetOperation(s.top)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetCategory(CATEGORY_DRAW)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetCode(EVENT_BE_MATERIAL)
 e3:SetCountLimit(1,{id,3})
 e3:SetCondition(s.matcon)
 e3:SetTarget(s.drawtg)
 e3:SetOperation(s.drawop)
 c:RegisterEffect(e3)
end
function s.archetype(c) return c:IsSetCard(A) or c:IsSetCard(S) end
function s.onfield(c) return c:IsFaceup() and s.archetype(c) end
function s.hcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and (Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0 or Duel.IsExistingMatchingCard(s.onfield,tp,LOCATION_MZONE,0,1,nil))
end
function s.df(c,e,tp) return c:IsMonster() and s.archetype(c) and not c:IsCode(id) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.dtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsCanAddCounter(B,2) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.df,tp,LOCATION_DECK,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.dop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not c:AddCounter(B,2) then return end
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.df,tp,LOCATION_DECK,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function s.tcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,B,2,REASON_COST) end
 Duel.RemoveCounter(tp,1,0,B,2,REASON_COST)
end
function s.ttg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,20001444,S,TYPE_TOKEN|TYPE_MONSTER|TYPE_NORMAL|TYPE_TUNER,0,0,4,RACE_WYRM,ATTRIBUTE_WATER) end
 Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,tp,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function s.top(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or not Duel.IsPlayerCanSpecialSummonMonster(tp,20001444,S,TYPE_TOKEN|TYPE_MONSTER|TYPE_NORMAL|TYPE_TUNER,0,0,4,RACE_WYRM,ATTRIBUTE_WATER) then return end
 local tok=Duel.CreateToken(tp,20001444)
 if Duel.SpecialSummon(tok,0,tp,tp,false,false,POS_FACEUP)>0 then
  local lock=Effect.CreateEffect(tok)
  lock:SetType(EFFECT_TYPE_FIELD)
  lock:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
  lock:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
  lock:SetRange(LOCATION_MZONE)
  lock:SetAbsoluteRange(tp,1,0)
  lock:SetTarget(function(e,c) return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_SYNCHRO) end)
  lock:SetReset(RESET_EVENT|RESETS_STANDARD)
  tok:RegisterEffect(lock)
 end
end
function s.matcon(e,tp,eg,ep,ev,re,r,rp) return r&REASON_SYNCHRO~=0 and e:GetHandler():IsLocation(LOCATION_GRAVE) end
function s.drawtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drawop(e,tp) Duel.Draw(tp,1,REASON_EFFECT) end
