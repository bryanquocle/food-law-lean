/- Thirteen food-science boundary cases. Each expected summary is checked by the kernel (`by decide`)
   and again at runtime by `lake exe foodlaw selftest`. -/
import FoodLaw.Classifier

namespace FoodLaw.Cases

open FoodLaw

/-- FDA "FSMA Inflation Adjusted Cut Offs" page (content current as of 05/13/2026):
    "Average 3 Year Value for 2023 - 2025", Preventive Controls for Human Food,
    qualified facility definitions 1 ($1M base) and 2 ($500K base). -/
def thresholds : CalendarThresholds :=
  { verySmallBusinessLimitUSD := 1372952, qualifiedEndUserSalesLimitUSD := 686476 }

/-- Shelf-stable, non-tomato, nothing added; cases override what they need. -/
def baseProduct : Product :=
  { baseNaturalPH100 := 600, finishedEqPH100 := 600, aw1000 := 980,
    isAlcoholicBeverage := false, isTomatoProduct := false, isCarbonatedBeverage := false,
    isJamJellyPreserve := false, acidAdded := false, smallLowAcidWithNoSigPHShift := false,
    thermallyProcessed := false, hermeticallySealed := false, storedRefrigerated := false,
    distributedRefrigerated := false, retailedRefrigerated := false }

/-- Registered, non-farm, $4.5M facility with no exemptions. -/
def standardFacility : Facility :=
  { requiredToRegisterSec415 := true, isFarm := false, isFarmMixedType := false,
    activityWithinFarmDef := false, fishingVesselNotRegistered := false,
    solelyHoldingOrTransportingRAC := false, solelyNutHullingShellingDrying := false,
    farmDryingProduce112 := false, solelyRawAgNonProduceStorage := false,
    avg3YrFoodSalesAndValueUSD := 4500000, avg3YrTotalFoodSalesUSD := 4500000,
    majoritySalesToQualifiedEndUsers := false, inComplianceWithPart113 := false,
    inComplianceWithPart114 := false, inComplianceWithPart120 := false,
    inComplianceWithPart123 := false, inComplianceWithPart111And761 := false,
    subjectToProduceSafety419 := false, alcoholFacilityTTBAnd415 := false,
    qualifiedExemptionWithdrawnSubpartE := false }

/-- Expected summary: classification flags, then Part 113/114, then Part 117. -/
def expect (lowAcid acid acidOp gap p113 p114 b cMicro cNon s201 openTex : Bool) : ProfileSummary :=
  { isLowAcidFood := lowAcid, isAcidFood := acid, acidifiedOp := acidOp, acidifiedLiteral := false,
    tomatoGap := gap, part113 := p113, part114 := p114, subpartB := b,
    subpartCMicro := cMicro, subpartCNonMicro := cNon, subpartGMicro := cMicro, subpartGNonMicro := cNon,
    sec117201 := s201, sec117201Attest := s201, openTexturedFlag := openTex }

structure TestCase where
  name     : String
  cite     : String
  product  : Product
  facility : Facility
  expected : ProfileSummary

/-! ### Products and facilities -/

def greenBeans : Product :=
  { baseProduct with
    baseNaturalPH100 := 550, finishedEqPH100 := 550, aw1000 := 990,
    thermallyProcessed := true, hermeticallySealed := true }
def cannerIn113 : Facility := { standardFacility with inComplianceWithPart113 := true }

def tomato465 : Product :=
  { baseProduct with
    isTomatoProduct := true, baseNaturalPH100 := 465, finishedEqPH100 := 465,
    aw1000 := 980, thermallyProcessed := true, hermeticallySealed := true }
def tomato470 : Product :=
  { tomato465 with baseNaturalPH100 := 470, finishedEqPH100 := 470 }

def pickledJalapenos : Product :=
  { baseProduct with
    baseNaturalPH100 := 560, finishedEqPH100 := 410, aw1000 := 960,
    acidAdded := true, thermallyProcessed := true, hermeticallySealed := true }
def acidifiedPlant : Facility := { standardFacility with inComplianceWithPart114 := true }

def lactoHotSauce : Product :=
  { baseProduct with
    baseNaturalPH100 := 520, finishedEqPH100 := 380, aw1000 := 970,
    acidAdded := false, hermeticallySealed := true }
def vinegarAdjustedHotSauce : Product :=
  { lactoHotSauce with acidAdded := true, finishedEqPH100 := 420 }

def fridgeSalsa : Product :=
  { baseProduct with
    baseNaturalPH100 := 520, finishedEqPH100 := 440, aw1000 := 980,
    acidAdded := true, hermeticallySealed := true, storedRefrigerated := true,
    distributedRefrigerated := true, retailedRefrigerated := true }
def brokenChainSalsa : Product := { fridgeSalsa with storedRefrigerated := false }

def nutButter : Product :=
  { baseProduct with
    baseNaturalPH100 := 620, finishedEqPH100 := 620, aw1000 := 820,
    thermallyProcessed := true, hermeticallySealed := true }

def artisanPickles : Product :=
  { baseProduct with
    baseNaturalPH100 := 600, finishedEqPH100 := 400, aw1000 := 970,
    acidAdded := true, thermallyProcessed := true, hermeticallySealed := true }
def smallPickler : Facility :=
  { acidifiedPlant with avg3YrFoodSalesAndValueUSD := 400000, avg3YrTotalFoodSalesUSD := 400000 }
def smallPicklerWithdrawn : Facility :=
  { smallPickler with qualifiedExemptionWithdrawnSubpartE := true }

/-- `baseNaturalPH100 := 550` represents the added garlic/herb low-acid component,
    which makes the open-textured `smallLowAcidWithNoSigPHShift` flag decide Part 114 coverage. -/
def herbVinaigrette : Product :=
  { baseProduct with
    baseNaturalPH100 := 550, finishedEqPH100 := 390, aw1000 := 950,
    acidAdded := true, smallLowAcidWithNoSigPHShift := true, hermeticallySealed := true }

def carbonatedAcidifiedDrink : Product :=
  { baseProduct with
    baseNaturalPH100 := 600, finishedEqPH100 := 390, aw1000 := 990,
    acidAdded := true, isCarbonatedBeverage := true, hermeticallySealed := true }

/-! ### The suite
`expect lowAcid acid acidOp gap p113 p114 B C/G-micro C/G-nonmicro 117.201 openTextured` -/

def all : List TestCase :=
  [ ⟨"01 canned green beans, Part 113 compliant", "113.3(n); 117.5(d)(1)-(2)",
      greenBeans, cannerIn113,
      expect true false false false true false true false true false false⟩,
    ⟨"02 canned tomatoes pH 4.65", "113.3(n); 114.3(a)",
      tomato465, standardFacility,
      expect false false false true false false true true true false false⟩,
    ⟨"03 canned tomatoes pH 4.70", "113.3(n)",
      tomato470, standardFacility,
      expect true false false false true false true true true false false⟩,
    ⟨"04 shelf-stable pickled jalapenos, $4.5M plant", "114.3(b); 117.5",
      pickledJalapenos, acidifiedPlant,
      expect false false true false false true true true true false false⟩,
    ⟨"05 lacto-fermented hot sauce, no acid added", "114.3(b)",
      lactoHotSauce, standardFacility,
      expect false false false false false false true true true false false⟩,
    ⟨"06 fermented hot sauce adjusted with vinegar", "114.3(b)",
      vinegarAdjustedHotSauce, acidifiedPlant,
      expect false false true false false true true true true false false⟩,
    ⟨"07 refrigerated fresh salsa", "114.3(b) refrigeration exclusion",
      fridgeSalsa, standardFacility,
      expect false false false false false false true true true false false⟩,
    ⟨"08 salsa with ambient warehouse storage", "114.3(b) refrigeration exclusion",
      brokenChainSalsa, acidifiedPlant,
      expect false false true false false true true true true false false⟩,
    ⟨"09 low-aw nut butter", "113.3(n); 114.3(b)",
      nutButter, standardFacility,
      expect false false false false false false true true true false false⟩,
    ⟨"10 artisan pickles, qualified facility", "117.3; 117.5(a); 117.201",
      artisanPickles, smallPickler,
      expect false false true false false true true false false true false⟩,
    ⟨"11 artisan pickles, qualified exemption withdrawn", "117.5(a); subpart E",
      artisanPickles, smallPicklerWithdrawn,
      expect false false true false false true true true true false false⟩,
    ⟨"12 vinaigrette with small amount of garlic/herbs", "114.3(b) acid-food exclusion",
      herbVinaigrette, standardFacility,
      expect false false false false false false true true true false true⟩,
    ⟨"13 carbonated acidified beverage", "114.3(b) carbonated exclusion",
      carbonatedAcidifiedDrink, standardFacility,
      expect false false false false false false true true true false false⟩ ]

def check (c : TestCase) : Bool :=
  summarize c.product c.facility thresholds == c.expected

/-! ### Kernel-checked -/

theorem case01 : summarize greenBeans cannerIn113 thresholds =
    expect true false false false true false true false true false false := by decide
theorem case02 : summarize tomato465 standardFacility thresholds =
    expect false false false true false false true true true false false := by decide
theorem case03 : summarize tomato470 standardFacility thresholds =
    expect true false false false true false true true true false false := by decide
theorem case04 : summarize pickledJalapenos acidifiedPlant thresholds =
    expect false false true false false true true true true false false := by decide
theorem case05 : summarize lactoHotSauce standardFacility thresholds =
    expect false false false false false false true true true false false := by decide
theorem case06 : summarize vinegarAdjustedHotSauce acidifiedPlant thresholds =
    expect false false true false false true true true true false false := by decide
theorem case07 : summarize fridgeSalsa standardFacility thresholds =
    expect false false false false false false true true true false false := by decide
theorem case08 : summarize brokenChainSalsa acidifiedPlant thresholds =
    expect false false true false false true true true true false false := by decide
theorem case09 : summarize nutButter standardFacility thresholds =
    expect false false false false false false true true true false false := by decide
theorem case10 : summarize artisanPickles smallPickler thresholds =
    expect false false true false false true true false false true false := by decide
theorem case11 : summarize artisanPickles smallPicklerWithdrawn thresholds =
    expect false false true false false true true true true false false := by decide
theorem case12 : summarize herbVinaigrette standardFacility thresholds =
    expect false false false false false false true true true false true := by decide
theorem case13 : summarize carbonatedAcidifiedDrink standardFacility thresholds =
    expect false false false false false false true true true false false := by decide

/-- The whole list passes, checked by the kernel. -/
theorem all_pass : all.all check = true := by decide

end FoodLaw.Cases
