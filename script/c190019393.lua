-- Perfect Dragonic Technique: Final Void Phoenix Strike
-- Creation Pack 3 Over Tempest; draft, not gameplay tested
local s,id=GetID()
local M,G,H=LOCATION_MZONE,LOCATION_GRAVE,LOCATION_HAND
local function exists(tp,f,loc,opp,n,exc,...)
 return Duel.IsExistingMatchingCard(f,tp,loc,opp,n or 1,exc,...)
end
local function choose(tp,f,loc,opp,lo,hi,hint,exc,...)
 Duel.Hint(HINT_SELECTMSG,tp,hint)
 return Duel.SelectMatchingCard(tp,f,tp,loc,opp,lo,hi,exc,...)
end
local function recycle_filter(c,race)
 return c:IsMonster() and (not race or c:IsRace(race)) and c:IsAbleToDeckOrExtraAsCost()
end
local function recycle(e,tp,n,race,chk)
 if chk==0 then return exists(tp,recycle_filter,G,0,n,nil,race) end
 Duel.SendtoDeck(choose(tp,recycle_filter,G,0,n,n,HINTMSG_TODECK,nil,race),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
local function spfilter(c,e,tp,filter)
 return filter(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
local function canrevive(e,tp,filter,loc)
 return Duel.GetLocationCount(tp,M)>0 and exists(tp,spfilter,loc or G,0,1,nil,e,tp,filter)
end
local function revive(e,tp,filter,loc,optional)
 if not canrevive(e,tp,filter,loc) then return false end
 if optional and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
 local tc=choose(tp,spfilter,loc or G,0,1,1,HINTMSG_SPSUMMON,nil,e,tp,filter):GetFirst()
 return tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0
end
local function register(c,monster,cost,tg,op,category,hard)
 local e=Effect.CreateEffect(c)
 e:SetType(monster and EFFECT_TYPE_IGNITION or EFFECT_TYPE_ACTIVATE)
 if monster then e:SetRange(M); e:SetCountLimit(1) else e:SetCode(EVENT_FREE_CHAIN) end
 if hard then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) end
 e:SetCategory(category)
 if cost then e:SetCost(cost) end
 e:SetTarget(tg); e:SetOperation(op); c:RegisterEffect(e)
end
local function ein(c) return c:IsCode(190019039) end
local function darkmachine(c) return c:IsMonster() and c:IsLevel(8) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_MACHINE) end
local function harbinger(c) return c:IsFaceup() and c:IsCode(190019477) end
local function monster_discard(c) return c:IsMonster() and c:IsAbleToGraveAsCost() end

local REQUIEM,REQUIEM_ALT=160010025,160453005
s.listed_names={REQUIEM,REQUIEM_ALT}
function s.initial_effect(c)
 register(c,false,s.cost,s.target,s.operation,CATEGORY_ATKCHANGE|CATEGORY_RECOVER,false)
end
function s.requiem(c) return c:IsFaceup() and c:IsCode(REQUIEM,REQUIEM_ALT) end
function s.galaxy(c) return c:IsMonster() and c:IsRace(RACE_GALAXY) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.galaxy,tp,G,0,nil)
 if chk==0 then return Duel.GetLP(tp)>1 and #g>0 and
  g:FilterCount(Card.IsAbleToDeckOrExtraAsCost,nil)==#g and exists(tp,s.requiem,M,0,1,nil) end
 local atk=0
 for tc in aux.Next(g) do atk=atk+math.max(0,tc:GetBaseAttack()) end
 Duel.SetLP(tp,1)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
 e:SetLabel(atk)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return exists(tp,s.requiem,M,0,1,nil) end
end
function s.operation(e,tp)
 if not exists(tp,s.requiem,M,0,1,nil) then return end
 local tc=choose(tp,s.requiem,M,0,1,1,HINTMSG_FACEUP,nil):GetFirst()
 if not tc then return end
 local c=e:GetHandler()
 local reset=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
 local e1=Effect.CreateEffect(c); e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK); e1:SetValue(e:GetLabel()); e1:SetReset(reset)
 tc:RegisterEffect(e1)
 -- Each opponent monster destroyed by this specific monster in battle grants LP.
 local e2=Effect.CreateEffect(c); e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_BATTLE_DESTROYING); e2:SetOperation(s.recoverop); e2:SetLabel(tp); e2:SetReset(reset)
 tc:RegisterEffect(e2)
 -- Clamp lethal battle damage before it is applied, including direct attacks.
 local e3=Effect.CreateEffect(c); e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EVENT_PRE_BATTLE_DAMAGE); e3:SetRange(M)
 e3:SetCondition(s.damagecon); e3:SetOperation(s.damageop); e3:SetLabel(tp); e3:SetReset(reset)
 tc:RegisterEffect(e3)
end
function s.recoverop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler(); local bc=c:GetBattleTarget(); local p=e:GetLabel()
 if not bc then return end
 if bc:IsReason(REASON_BATTLE) and bc:GetPreviousControler()==1-p then
  Duel.Recover(p,math.max(0,bc:GetBaseAttack()),REASON_EFFECT)
 end
end
function s.damagecon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler(); local p=e:GetLabel()
 return ep==1-p and (Duel.GetAttacker()==c or Duel.GetAttackTarget()==c)
  and Duel.GetBattleDamage(ep)>=Duel.GetLP(ep) and Duel.GetLP(ep)>0
end
function s.damageop(e,tp,eg,ep,ev,re,r,rp)
 Duel.ChangeBattleDamage(ep,math.max(0,Duel.GetLP(ep)-1))
end
