-- Paranormal Activity
local s,id=GetID()

local H={}
local DAWN=190019199
function H.deck(c) return c:IsAbleToDeck() or c:IsAbleToExtra() end
function H.andf(a,b) return function(c) return a(c) and b(c) end end
function H.exists(tp,f,loc,opp,n) return Duel.IsExistingMatchingCard(f,tp,loc,opp or 0,n or 1,nil) end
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
function H.fusionpool(tp,gy)
 if gy then return Duel.GetMatchingGroup(aux.NecroValleyFilter(H.andf(Card.IsMonster,H.deck)),tp,LOCATION_GRAVE,0,nil) end
 return Duel.GetMatchingGroup(function(c) return c:IsMonster() and c:IsAbleToGrave() and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup()) end,tp,LOCATION_HAND|LOCATION_MZONE,0,nil)
end
function H.dawnfusion(c)
 if not c:IsType(TYPE_FUSION) then return false end
 if c:IsCode(190019818,190019819,190019825) then return true end
 if c.ListsMaterial and c:ListsMaterial(DAWN) then return true end
 local mt=c.__index
 if mt and type(mt.material)=="table" then for _,code in ipairs(mt.material) do if code==DAWN then return true end end end
 return false
end
function H.fuscheck(c,e,tp,mg)
 return H.dawnfusion(c) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false,POS_FACEUP) and c:CheckFusionMaterial(mg,nil,tp)
end
function H.canfuse(e,tp,gy)
 return H.exists(tp,function(c) return H.fuscheck(c,e,tp,H.fusionpool(tp,gy)) end,LOCATION_EXTRA)
end
function H.fuse(e,tp,gy)
 local mg=H.fusionpool(tp,gy)
 local fg=Duel.GetMatchingGroup(H.fuscheck,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
 if #fg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON); local fc=fg:Select(tp,1,1,nil):GetFirst()
 local mat=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 if not mat or #mat==0 or Duel.GetLocationCountFromEx(tp,tp,mat,fc)<=0 then return end
 fc:SetMaterial(mat); local n=#mat; local moved
 if gy then moved=Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
 else moved=Duel.SendtoGrave(mat,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION) end
 if moved==n and Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then fc:CompleteProcedure() end
end
-- Ritual selection uses a custom exact location/material pool. All materials are sent, not tributed.

function s.initial_effect(c)
 local function cond(e,tp,eg) return eg:IsExists(Card.IsControler,1,nil,1-tp) end
 local e=H.act(c,CATEGORY_SPECIAL_SUMMON,nil,function(e,tp) return H.canfuse(e,tp,true) end,function(e,tp) H.fuse(e,tp,true) end,false,cond,EVENT_SUMMON_SUCCESS)
 local e2=e:Clone(); e2:SetCode(EVENT_SPSUMMON_SUCCESS); c:RegisterEffect(e2)
end
