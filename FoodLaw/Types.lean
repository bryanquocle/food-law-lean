/-
Core domain types. Lean 4 core only.

Scaled integers, never Float:
  pH100  : hundredths of a pH unit   (460 = pH 4.60)
  aw1000 : thousandths of water activity (850 = aw 0.850)
  USD    : whole US dollars
-/
namespace FoodLaw

inductive HazardClass where
  | microbiological
  | chemical
  | allergen
  | physical
  | radiological
  deriving Repr, DecidableEq, Inhabited

def HazardClass.isMicro : HazardClass → Bool
  | .microbiological => true
  | _ => false

def HazardClass.all : List HazardClass :=
  [.microbiological, .chemical, .allergen, .physical, .radiological]

def HazardClass.nonMicro : List HazardClass :=
  [.chemical, .allergen, .physical, .radiological]

structure Product where
  baseNaturalPH100             : Int   -- pH of the base food before acidification (x100)
  finishedEqPH100              : Int   -- finished equilibrium pH (x100)
  aw1000                       : Int   -- finished water activity (x1000)
  isAlcoholicBeverage          : Bool
  isTomatoProduct              : Bool
  isCarbonatedBeverage         : Bool
  isJamJellyPreserve           : Bool
  acidAdded                    : Bool  -- acid(s) or acid food(s) added; false for fermentation alone
  smallLowAcidWithNoSigPHShift : Bool  -- open-textured 114.3(b) acid-food exclusion (evidence flag)
  thermallyProcessed           : Bool
  hermeticallySealed           : Bool
  storedRefrigerated           : Bool
  distributedRefrigerated      : Bool
  retailedRefrigerated         : Bool
  deriving Repr, DecidableEq, Inhabited

structure Facility where
  requiredToRegisterSec415            : Bool  -- 21 U.S.C. 350d / 21 CFR part 1 subpart H
  isFarm                              : Bool  -- 1.227
  isFarmMixedType                     : Bool  -- 1.227
  activityWithinFarmDef               : Bool  -- activity falls inside the 1.227 farm definition
  fishingVesselNotRegistered          : Bool  -- 117.5(k)(1)(ii)
  solelyHoldingOrTransportingRAC      : Bool  -- 117.5(k)(1)(iii)
  solelyNutHullingShellingDrying      : Bool  -- 117.5(k)(1)(v)
  farmDryingProduce112                : Bool  -- 117.5(k)(2) exception to (k)(1)
  solelyRawAgNonProduceStorage        : Bool  -- 117.5(j)
  avg3YrFoodSalesAndValueUSD          : Nat   -- 117.3 very small business measure, incl. affiliates
  avg3YrTotalFoodSalesUSD             : Nat   -- 117.3 qualified facility (2) measure, incl. affiliates
  majoritySalesToQualifiedEndUsers    : Bool  -- 117.3 qualified facility (1)
  inComplianceWithPart113             : Bool  -- 117.5(d)(1)
  inComplianceWithPart114             : Bool  -- tracked only to prove it grants no 117.5 exemption
  inComplianceWithPart120             : Bool  -- 117.5(c) juice HACCP
  inComplianceWithPart123             : Bool  -- 117.5(b) seafood HACCP
  inComplianceWithPart111And761       : Bool  -- 117.5(e) dietary supplements
  subjectToProduceSafety419           : Bool  -- 117.5(f) produce safety
  alcoholFacilityTTBAnd415            : Bool  -- 117.5(i)(1)
  qualifiedExemptionWithdrawnSubpartE : Bool  -- 117.5(a) "Except as provided by subpart E"
  deriving Repr, DecidableEq, Inhabited

/-- Inflation-adjusted dollar cutoffs. Always supplied by the caller; never hardcoded in Part117. -/
structure CalendarThresholds where
  verySmallBusinessLimitUSD     : Nat  -- base $1,000,000 adjusted for inflation (117.3)
  qualifiedEndUserSalesLimitUSD : Nat  -- base $500,000 adjusted for inflation (117.3)
  deriving Repr, DecidableEq, Inhabited

end FoodLaw
