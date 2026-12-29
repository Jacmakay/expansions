-- Six Samurai Soul- Shooting Crimson Genesis Dragon
local s,id=GetID()
local A,S,R,ST=0x3d,0x16d,0x57,0xa3
s.listed_series={A,S,R,ST}
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_SPSUMMON_PROC)
 e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e1:SetRange(LOCATION_HAND)
 e1:SetCountLimit(1,{id,0})
 e1:SetCondition(s.spcon)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_SUMMON_SUCCESS)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,1))
 e4:SetType(EFFECT_TYPE_IGNITION)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCountLimit(1,{id,2})
 e4:SetOperation(s.change)
 c:RegisterEffect(e4)
end
function s.onfield(c) return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) and c:IsRace(RACE_DRAGON|RACE_WARRIOR|RACE_WYRM) end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and (Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0 or Duel.IsExistingMatchingCard(s.onfield,tp,LOCATION_MZONE,0,1,nil))
end
function s.spfilter(c,e,tp)
 return c:IsMonster() and (c:IsSetCard(A) or c:IsSetCard(S) or c:IsSetCard(R) or c:IsSetCard(ST)) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND|LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_GRAVE)
end
function s.spop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND|LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function s.change(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local lv=Duel.AnnounceNumber(tp,1,2,3,4)
 local race=Duel.AnnounceRace(tp,1,RACE_ALL or 0x3ffffff)
 local lev=Effect.CreateEffect(c)
 lev:SetType(EFFECT_TYPE_SINGLE)
 lev:SetCode(EFFECT_CHANGE_LEVEL_FINAL)
 lev:SetValue(lv)
 lev:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(lev)
 local typ=lev:Clone()
 typ:SetCode(EFFECT_CHANGE_RACE)
 typ:SetValue(race)
 c:RegisterEffect(typ)
end
