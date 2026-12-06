-- Cero Oscuras
local s,id=GetID()

local H={}
function H.darkfiend(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_FIEND) end
function H.andf(a,b) return function(c) return a(c) and b(c) end end
function H.exists(tp,f,loc,opp,n) return Duel.IsExistingMatchingCard(f,tp,loc,opp or 0,n or 1,nil) end
function H.select(tp,f,loc,opp,min,max,hint)
 Duel.Hint(HINT_SELECTMSG,tp,hint); return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,nil)
end
function H.discard(tp,chk,f)
 f=H.andf(f or aux.TRUE,Card.IsAbleToGraveAsCost)
 if chk==0 then return H.exists(tp,f,LOCATION_HAND) end
 local g=H.select(tp,f,LOCATION_HAND,0,1,1,HINTMSG_TOGRAVE); return Duel.SendtoGrave(g,REASON_COST)==1
end
function H.register(c,typ,code,category,cost,check,op,cond,hard)
 local e=Effect.CreateEffect(c); e:SetType(typ); e:SetCode(code); e:SetCategory(category)
 if typ==EFFECT_TYPE_IGNITION then e:SetRange(LOCATION_MZONE); e:SetCountLimit(1) end
 if hard then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) end
 if cond then e:SetCondition(cond) end
 if cost then e:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return cost(e,tp,0) end; cost(e,tp,1) end) end
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return not check or check(e,tp) end end)
 e:SetOperation(op); c:RegisterEffect(e); return e
end
function H.act(c,cat,cost,check,op,hard,cond,code) return H.register(c,EFFECT_TYPE_ACTIVATE,code or EVENT_FREE_CHAIN,cat,cost,check,op,cond,hard) end
function H.destroyable(c) return c:IsDestructable() end
function H.dest(tp,max) if not H.exists(tp,H.destroyable,0,LOCATION_ONFIELD) then return 0 end; return Duel.Destroy(H.select(tp,H.destroyable,0,LOCATION_ONFIELD,1,max,HINTMSG_DESTROY),REASON_EFFECT) end
function H.canopp(tp) return H.exists(tp,H.destroyable,0,LOCATION_ONFIELD) end

function s.initial_effect(c)
 local function cond(e,tp) return H.exists(tp,function(c) return c:IsFaceup() and H.darkfiend(c) and c:GetLevel()>=8 end,LOCATION_MZONE) end
 H.act(c,CATEGORY_DESTROY|CATEGORY_DAMAGE,function(e,tp,chk) return H.discard(tp,chk) end,function(e,tp) return H.canopp(tp) end,function(e,tp)
  if H.dest(tp,2)>0 and H.exists(tp,function(c) return c:IsFaceup() and H.darkfiend(c) and c:IsType(TYPE_RITUAL) and c:IsLevel(12) end,LOCATION_MZONE) then Duel.Damage(1-tp,1500,REASON_EFFECT) end
 end,false,cond)
end
