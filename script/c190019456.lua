-- The King's Flash Step / Normal Spell
-- Continuous in GY: name is 'Lena's Mushroom Soup'.
-- [REQUIREMENT] Control a face-up DARK Warrior Fusion monster.
-- [EFFECT] Destroy 1 Set card and 1 face-up monster opponent controls.
-- EDOPro Rush ID: 160027055 (RD/KP27-JP055; Project Ignis Rush numbering).
local s,id=GetID()
local LENAS_MUSHROOM_SOUP_ID=160027055 -- Lena's Mushroom Soup (RD/KP27-JP055)
function s.initial_effect(c)
 if LENAS_MUSHROOM_SOUP_ID>0 then
  local n=Effect.CreateEffect(c)
  n:SetType(EFFECT_TYPE_SINGLE)
  n:SetCode(EFFECT_CHANGE_CODE)
  n:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
  n:SetRange(LOCATION_GRAVE)
  n:SetValue(LENAS_MUSHROOM_SOUP_ID)
  c:RegisterEffect(n)
  s.listed_names={LENAS_MUSHROOM_SOUP_ID}
 end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetDescription(aux.Stringid(id,9))
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCategory(CATEGORY_DESTROY)
 e1:SetCondition(s.condition)
 e1:SetTarget(s.target)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
end
function s.darkfusion(c)
 return c:IsFaceup() and c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK)
   and c:IsRace(RACE_WARRIOR) and c:IsType(TYPE_FUSION)
end
function s.condition(e,tp)
 return Duel.IsExistingMatchingCard(s.darkfusion,tp,LOCATION_MZONE,0,1,nil)
end
function s.setfilter(c) return c:IsFacedown() and c:IsOnField() and c:IsDestructable() end
function s.monfilter(c) return c:IsFaceup() and c:IsMonster() and c:IsDestructable() end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  return Duel.IsExistingMatchingCard(s.setfilter,tp,0,LOCATION_ONFIELD,1,nil)
   and Duel.IsExistingMatchingCard(s.monfilter,tp,0,LOCATION_MZONE,1,nil)
 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,2,1-tp,LOCATION_ONFIELD)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 if not Duel.IsExistingMatchingCard(s.setfilter,tp,0,LOCATION_ONFIELD,1,nil)
  or not Duel.IsExistingMatchingCard(s.monfilter,tp,0,LOCATION_MZONE,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local a=Duel.SelectMatchingCard(tp,s.setfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local b=Duel.SelectMatchingCard(tp,s.monfilter,tp,0,LOCATION_MZONE,1,1,nil)
 a:Merge(b)
 Duel.Destroy(a,REASON_EFFECT)
end
