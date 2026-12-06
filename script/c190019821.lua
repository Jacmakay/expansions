-- Paranormal Zero
local s,id=GetID()

local H={}
local DAWN=190019199
function H.zero(c) return c:IsMonster() and not c:IsType(TYPE_XYZ|TYPE_LINK) and c:GetLevel()==0 end
function H.named(...)
 local codes={...}; return function(c) return c:IsCode(table.unpack(codes)) end
end
function H.andf(a,b) return function(c) return a(c) and b(c) end end
function H.exists(tp,f,loc,opp,n) return Duel.IsExistingMatchingCard(f,tp,loc,opp or 0,n or 1,nil) end
function H.select(tp,f,loc,opp,min,max,hint)
 Duel.Hint(HINT_SELECTMSG,tp,hint); return Duel.SelectMatchingCard(tp,f,tp,loc,opp,min,max,nil)
end
function H.handfilter(f) return function(c) return f(c) and c:IsAbleToHand() end end
function H.add(tp,f,opt)
 f=aux.NecroValleyFilter(H.handfilter(f)); if not H.exists(tp,f,LOCATION_GRAVE) then return false end
 if opt and not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return false end
 local g=H.select(tp,f,LOCATION_GRAVE,0,1,1,HINTMSG_ATOHAND)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g); return true end
 return false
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
function H.draw(tp,n) if Duel.IsPlayerCanDraw(tp,n) then return Duel.Draw(tp,n,REASON_EFFECT) end; return 0 end
function H.dawn(tp) return H.exists(tp,H.named(DAWN),LOCATION_GRAVE) end

function s.initial_effect(c)
 H.act(c,CATEGORY_DRAW|CATEGORY_TOHAND,function(e,tp,chk) return H.discard(tp,chk,Card.IsMonster) end,function(e,tp) return Duel.IsPlayerCanDraw(tp,2) end,function(e,tp)
  if H.draw(tp,2)==2 and H.dawn(tp) then H.add(tp,H.zero,true) end
 end,true)
end
