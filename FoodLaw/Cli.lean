/- JSON CLI. The only module (with Main.lean) that imports `Lean.*` or performs IO. -/
import Lean.Data.Json
import FoodLaw.Classifier
import FoodLaw.Cases

namespace FoodLaw.Cli

open Lean (Json ToJson toJson)

def disclaimer : String :=
  "Computational regulatory model for engineering/research evaluation only; not legal advice. Verify current FDA inflation-adjusted cutoffs and guidance."

/-! ### Parsing -/

def field (obj : Json) (grp : String) (key : String) (α : Type) [Lean.FromJson α] : Except String α :=
  match obj.getObjValAs? α key with
  | .ok v => .ok v
  | .error _ => .error s!"missing or invalid field \"{grp}.{key}\" (run `lake exe foodlaw schema` for the input template)"

def sectionOf (j : Json) (name : String) : Except String Json :=
  match j.getObjVal? name with
  | .ok v => .ok v
  | .error _ => .error s!"missing object \"{name}\" (run `lake exe foodlaw schema` for the input template)"

def parseThresholds (j : Json) : Except String CalendarThresholds := do
  let o ← sectionOf j "thresholds"
  return { verySmallBusinessLimitUSD     := ← field o "thresholds" "verySmallBusinessLimitUSD" Nat
           qualifiedEndUserSalesLimitUSD := ← field o "thresholds" "qualifiedEndUserSalesLimitUSD" Nat }

def parseProduct (j : Json) : Except String Product := do
  let o ← sectionOf j "product"
  let b (k : String) := field o "product" k Bool
  let i (k : String) := field o "product" k Int
  let basePH ← i "baseNaturalPH100"
  if basePH < 0 || basePH > 1400 then
    throw "invalid field \"product.baseNaturalPH100\": must be between 0 and 1400 (pH 0.00 to 14.00)"
  let finPH ← i "finishedEqPH100"
  if finPH < 0 || finPH > 1400 then
    throw "invalid field \"product.finishedEqPH100\": must be between 0 and 1400 (pH 0.00 to 14.00)"
  let aw ← i "aw1000"
  if aw < 0 || aw > 1000 then
    throw "invalid field \"product.aw1000\": must be between 0 and 1000 (aw 0.000 to 1.000)"
  return { baseNaturalPH100             := basePH
           finishedEqPH100              := finPH
           aw1000                       := aw
           isAlcoholicBeverage          := ← b "isAlcoholicBeverage"
           isTomatoProduct              := ← b "isTomatoProduct"
           isCarbonatedBeverage         := ← b "isCarbonatedBeverage"
           isJamJellyPreserve           := ← b "isJamJellyPreserve"
           acidAdded                    := ← b "acidAdded"
           smallLowAcidWithNoSigPHShift := ← b "smallLowAcidWithNoSigPHShift"
           thermallyProcessed           := ← b "thermallyProcessed"
           hermeticallySealed           := ← b "hermeticallySealed"
           storedRefrigerated           := ← b "storedRefrigerated"
           distributedRefrigerated      := ← b "distributedRefrigerated"
           retailedRefrigerated         := ← b "retailedRefrigerated" }

def parseFacility (j : Json) : Except String Facility := do
  let o ← sectionOf j "facility"
  let b (k : String) := field o "facility" k Bool
  let n (k : String) := field o "facility" k Nat
  return { requiredToRegisterSec415            := ← b "requiredToRegisterSec415"
           isFarm                              := ← b "isFarm"
           isFarmMixedType                     := ← b "isFarmMixedType"
           activityWithinFarmDef               := ← b "activityWithinFarmDef"
           fishingVesselNotRegistered          := ← b "fishingVesselNotRegistered"
           solelyHoldingOrTransportingRAC      := ← b "solelyHoldingOrTransportingRAC"
           solelyNutHullingShellingDrying      := ← b "solelyNutHullingShellingDrying"
           farmDryingProduce112                := ← b "farmDryingProduce112"
           solelyRawAgNonProduceStorage        := ← b "solelyRawAgNonProduceStorage"
           avg3YrFoodSalesAndValueUSD          := ← n "avg3YrFoodSalesAndValueUSD"
           avg3YrTotalFoodSalesUSD             := ← n "avg3YrTotalFoodSalesUSD"
           majoritySalesToQualifiedEndUsers    := ← b "majoritySalesToQualifiedEndUsers"
           inComplianceWithPart113             := ← b "inComplianceWithPart113"
           inComplianceWithPart114             := ← b "inComplianceWithPart114"
           inComplianceWithPart120             := ← b "inComplianceWithPart120"
           inComplianceWithPart123             := ← b "inComplianceWithPart123"
           inComplianceWithPart111And761       := ← b "inComplianceWithPart111And761"
           subjectToProduceSafety419           := ← b "subjectToProduceSafety419"
           alcoholFacilityTTBAnd415            := ← b "alcoholFacilityTTBAnd415"
           qualifiedExemptionWithdrawnSubpartE := ← b "qualifiedExemptionWithdrawnSubpartE" }

/-! ### Serialization -/

def citationJson (c : Citation) : Json :=
  Json.mkObj [("cfrTitle", toJson c.cfrTitle), ("part", toJson c.part), ("sec", toJson c.sec),
              ("sub", toJson c.sub), ("ecfrDate", toJson c.ecfrDate),
              ("ecfrSha256", toJson c.ecfrSha256), ("quote", toJson c.quote)]

def profileJson (r : RegulatoryProfile) : Json :=
  Json.mkObj
    [ ("disclaimer", toJson disclaimer),
      ("classification", Json.mkObj
        [ ("isLowAcidFood", toJson r.isLowAcidFood),
          ("isAcidFood", toJson r.isAcidFood),
          ("isAcidifiedFoodOperational", toJson r.isAcidifiedFoodOperational),
          ("isAcidifiedFoodLiteral", toJson r.isAcidifiedFoodLiteral),
          ("inTomatoClassificationGap", toJson r.inTomatoClassificationGap) ]),
      ("obligations", Json.mkObj
        [ ("part113", toJson r.subjectToPart113),
          ("part114", toJson r.subjectToPart114),
          ("part117SubpartB", toJson r.part117SubpartBApplies),
          ("part117SubpartCMicro", toJson r.part117SubpartCMicroApplies),
          ("part117SubpartCNonMicro", toJson r.part117SubpartCNonMicroApplies),
          ("part117SubpartGMicro", toJson r.part117SubpartGMicroApplies),
          ("part117SubpartGNonMicro", toJson r.part117SubpartGNonMicroApplies),
          ("part117Sec117201", toJson r.part117Sec117201Applies),
          ("part117Sec117201Attestation", toJson r.part117Sec117201AttestationApplies) ]),
      ("activeExemptions", toJson r.activeExemptions),
      ("advisoryFlags", toJson r.advisoryFlags),
      ("citations", Json.arr (r.citations.map citationJson).toArray) ]

/-! ### Subcommands -/

def schemaText : String := "{
  \"_units\": \"pH100 = pH x 100 (460 = pH 4.60); aw1000 = water activity x 1000 (850 = 0.850); USD = whole dollars\",
  \"_thresholds_note\": \"Supply FDA's current inflation-adjusted cutoffs (21 CFR 117.3; baseline year 2011). Values below: FDA 2023-2025 three-year averages from the FSMA Inflation Adjusted Cut Offs page (content current as of 05/13/2026). Check that page for newer values.\",
  \"thresholds\": {
    \"verySmallBusinessLimitUSD\": 1372952,
    \"qualifiedEndUserSalesLimitUSD\": 686476
  },
  \"product\": {
    \"baseNaturalPH100\": 560,
    \"finishedEqPH100\": 410,
    \"aw1000\": 960,
    \"isAlcoholicBeverage\": false,
    \"isTomatoProduct\": false,
    \"isCarbonatedBeverage\": false,
    \"isJamJellyPreserve\": false,
    \"acidAdded\": true,
    \"smallLowAcidWithNoSigPHShift\": false,
    \"thermallyProcessed\": true,
    \"hermeticallySealed\": true,
    \"storedRefrigerated\": false,
    \"distributedRefrigerated\": false,
    \"retailedRefrigerated\": false
  },
  \"facility\": {
    \"requiredToRegisterSec415\": true,
    \"isFarm\": false,
    \"isFarmMixedType\": false,
    \"activityWithinFarmDef\": false,
    \"fishingVesselNotRegistered\": false,
    \"solelyHoldingOrTransportingRAC\": false,
    \"solelyNutHullingShellingDrying\": false,
    \"farmDryingProduce112\": false,
    \"solelyRawAgNonProduceStorage\": false,
    \"avg3YrFoodSalesAndValueUSD\": 4500000,
    \"avg3YrTotalFoodSalesUSD\": 4500000,
    \"majoritySalesToQualifiedEndUsers\": false,
    \"inComplianceWithPart113\": false,
    \"inComplianceWithPart114\": true,
    \"inComplianceWithPart120\": false,
    \"inComplianceWithPart123\": false,
    \"inComplianceWithPart111And761\": false,
    \"subjectToProduceSafety419\": false,
    \"alcoholFacilityTTBAnd415\": false,
    \"qualifiedExemptionWithdrawnSubpartE\": false
  }
}"

def classifyJson (input : String) : Except String Json := do
  let j ← Json.parse input
  let t ← parseThresholds j
  let p ← parseProduct j
  let f ← parseFacility j
  return profileJson (classify p f t)

def runClassify (path : String) : IO UInt32 := do
  let input ←
    try
      if path == "-" then (do let s ← IO.getStdin; s.readToEnd) else IO.FS.readFile path
    catch e =>
      IO.eprintln s!"error: failed to read \"{path}\": {e}"
      return 1
  match classifyJson input with
  | .ok j => IO.println j.pretty; return 0
  | .error e => IO.eprintln s!"error: {e}"; return 1

def runSelftest : IO UInt32 := do
  let mut failures := 0
  for c in Cases.all do
    let viaSummary := Cases.check c
    let viaClassify :=
      (classify c.product c.facility Cases.thresholds).summary == c.expected
    let ok := viaSummary && viaClassify
    IO.println s!"{if ok then "PASS" else "FAIL"}  {c.name}  [{c.cite}]"
    unless ok do failures := failures + 1
  IO.println s!"{Cases.all.length - failures}/{Cases.all.length} cases passed"
  return if failures == 0 then 0 else 1

def usage : String :=
  "usage: foodlaw classify <path.json | ->\n       foodlaw selftest\n       foodlaw schema"

def main (args : List String) : IO UInt32 := do
  match args with
  | ["classify", path] => runClassify path
  | ["selftest"] => runSelftest
  | ["schema"] => IO.println schemaText; return 0
  | _ => IO.eprintln usage; return 2

end FoodLaw.Cli
